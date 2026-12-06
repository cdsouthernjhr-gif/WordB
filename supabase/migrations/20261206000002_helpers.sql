-- Word Battle v1.1 — internal helper functions.
-- Internal helpers are prefixed wb_ and are NOT executable by clients (see RLS migration).

-- ---------------------------------------------------------------------------
-- Errors: every rejection is raised as a stable machine code ("WB_<CODE>")
-- that clients map to localized messages.
-- ---------------------------------------------------------------------------
create or replace function public.wb_fail(p_code text, p_detail text default null)
returns void language plpgsql set search_path = public, pg_temp as $$
begin
  raise exception using message = 'WB_' || p_code, detail = coalesce(p_detail, ''), errcode = 'P0001';
end $$;

create or replace function public.wb_require_user()
returns uuid language plpgsql stable set search_path = public, pg_temp as $$
declare v uuid := auth.uid();
begin
  if v is null then perform public.wb_fail('NOT_AUTHENTICATED'); end if;
  return v;
end $$;

-- ---------------------------------------------------------------------------
-- Settings
-- ---------------------------------------------------------------------------
create or replace function public.wb_setting_int(p_key text, p_default integer)
returns integer language sql stable set search_path = public, pg_temp as $$
  select coalesce((select (value #>> '{}')::integer from public.game_settings where key = p_key), p_default)
$$;

-- ---------------------------------------------------------------------------
-- Text normalization. MUST stay identical to lib/core/text/word_normalizer.dart.
--   wb_normalize: display form (NFC, case folded, whitespace collapsed)
--   wb_match_key: comparison key (diacritics folded, punctuation - . ' removed)
-- ---------------------------------------------------------------------------
create or replace function public.wb_normalize(p_text text)
returns text language plpgsql immutable parallel safe set search_path = public, pg_temp as $$
declare v text := coalesce(p_text, '');
begin
  -- No NFC here: the display form keeps the input composition so it is
  -- byte-identical to the Dart client. Comparisons use wb_match_key, which is
  -- insensitive to composed vs decomposed input (marks are stripped/folded).
  v := regexp_replace(v, '[\u200B\u200C\u200D\u2060\uFEFF]', '', 'g');
  v := regexp_replace(v, '[\u00A0\u2000-\u200A\u202F\u205F\u3000]', ' ', 'g');
  v := translate(v, U&'\2018\2019\02BC`\00B4\2013\2014\2010\2011', '''''''''''-----');
  v := translate(v, 'ÀÁÂÃÄÅĀĂĄÇĆĈĊČĎĐÈÉÊËĒĔĖĘĚĜĞĠĢĤĦÌÍÎÏĨĪĬĮİĴĶĹĻĽĿŁÑŃŅŇÒÓÔÕÖØŌŎŐŔŖŘŚŜŞŠŢŤŦÙÚÛÜŨŪŬŮŰŲŴÝŸŶŹŻŽ',
                    'àáâãäåāăąçćĉċčďđèéêëēĕėęěĝğġģĥħìíîïĩīĭįiĵķĺļľŀłñńņňòóôõöøōŏőŕŗřśŝşšţťŧùúûüũūŭůűųŵýÿŷźżž');
  v := lower(v);
  v := regexp_replace(v, '\s+', ' ', 'g');
  return btrim(v);
end $$;

create or replace function public.wb_match_key(p_text text)
returns text language plpgsql immutable parallel safe set search_path = public, pg_temp as $$
declare v text := public.wb_normalize(p_text);
begin
  v := regexp_replace(v, '[\u0300-\u036F]', '', 'g');
  v := translate(v, 'àáâãäåāăąçćĉċčďđèéêëēĕėęěĝğġģĥħìíîïĩīĭįıĵķĺļľŀłñńņňòóôõöøōŏőŕŗřśŝşšţťŧùúûüũūŭůűųŵýÿŷźżž',
                    'aaaaaaaaacccccddeeeeeeeeegggghhiiiiiiiiijklllllnnnnooooooooorrrsssstttuuuuuuuuuuwyyyzzz');
  v := replace(replace(replace(v, 'ß', 'ss'), 'æ', 'ae'), 'œ', 'oe');
  v := replace(v, '-', ' ');
  v := regexp_replace(v, '[.'']', '', 'g');
  v := regexp_replace(v, '\s+', ' ', 'g');
  return btrim(v);
end $$;

-- Keep category_words.normalized/canonical server-computed, never client-trusted.
create or replace function public.wb_category_words_normalize()
returns trigger language plpgsql set search_path = public, pg_temp as $$
begin
  new.word := btrim(regexp_replace(new.word, '\s+', ' ', 'g'));
  new.normalized := public.wb_match_key(new.word);
  if new.canonical is null or new.canonical = '' or not new.is_alias then
    new.canonical := new.normalized;
  else
    new.canonical := public.wb_match_key(new.canonical);
  end if;
  if new.normalized = '' then perform public.wb_fail('MALFORMED_WORD'); end if;
  return new;
end $$;

create trigger category_words_normalize before insert or update on public.category_words
  for each row execute function public.wb_category_words_normalize();

-- ---------------------------------------------------------------------------
-- Answer validation (shared by multiplayer and single-player re-checks)
-- p_language: 'ms' | 'en' | 'mixed'
-- Returns status, the display-normalized text and the canonical match key.
-- ---------------------------------------------------------------------------
create or replace function public.wb_validate_answer(
  p_category_id uuid, p_language text, p_letter text, p_raw text,
  out status text, out normalized text, out canonical text)
language plpgsql stable set search_path = public, pg_temp as $$
declare
  v_key text;
  v_canonical text;
begin
  normalized := public.wb_normalize(p_raw);
  v_key := public.wb_match_key(p_raw);
  canonical := v_key;

  if v_key = '' then status := 'empty'; return; end if;
  if char_length(v_key) > 40 or v_key !~ '^[a-z][a-z0-9 &]*$' then
    status := 'malformed'; return;
  end if;
  if left(v_key, 1) <> lower(p_letter) then status := 'invalid_letter'; return; end if;

  select w.canonical into v_canonical
  from public.category_words w
  where w.category_id = p_category_id
    and w.normalized = v_key
    and w.deleted_at is null
    and (p_language = 'mixed' or w.language = p_language)
  order by w.is_alias asc
  limit 1;

  if v_canonical is not null then
    status := 'valid';
    canonical := v_canonical;
    return;
  end if;

  -- Known word from some other default category: definitely the wrong category.
  if exists (
    select 1 from public.category_words w
    join public.categories c on c.id = w.category_id
    where w.normalized = v_key and w.deleted_at is null and c.is_default
      and w.category_id <> p_category_id
  ) then
    status := 'invalid_category';
  else
    status := 'unknown_pending_review';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- Weighted letter selection.
-- Uses letter_profiles weights, skips disabled letters, prefers letters that
-- the category vocabulary can actually answer, and avoids immediate repeats
-- when alternatives exist.
-- ---------------------------------------------------------------------------
create or replace function public.wb_pick_letter(
  p_language text, p_difficulty text, p_category_id uuid, p_avoid text default null)
returns text language plpgsql volatile set search_path = public, pg_temp as $$
declare
  v_lang text := case when p_language = 'mixed' then 'en' else p_language end;
  v_profile public.letter_profiles;
  v_min integer := public.wb_setting_int('min_words_per_letter', 3);
  v_total numeric;
  v_pick numeric;
  v_acc numeric := 0;
  r record;
begin
  select * into v_profile from public.letter_profiles
  where language = v_lang and difficulty = coalesce(p_difficulty, 'normal');

  create temporary table if not exists wb_tmp_letters(letter text, weight numeric) on commit drop;
  truncate wb_tmp_letters;

  insert into wb_tmp_letters(letter, weight)
  select l.letter,
         coalesce((v_profile.weights ->> l.letter)::numeric, 1)
  from (select chr(c) as letter from generate_series(65, 90) c) l
  where not (l.letter = any(coalesce(v_profile.disabled_letters, '{}')))
    and coalesce((v_profile.weights ->> l.letter)::numeric, 1) > 0;

  -- Prefer letters with at least v_min answers in this category, then >= 1.
  if p_category_id is not null and exists (
       select 1 from public.category_words w where w.category_id = p_category_id and w.deleted_at is null) then
    for v_min in select unnest(array[v_min, 1]) loop
      if exists (
        select 1 from wb_tmp_letters t
        where (select count(*) from public.category_words w
               where w.category_id = p_category_id and w.deleted_at is null and not w.is_alias
                 and (p_language = 'mixed' or w.language = p_language)
                 and left(w.normalized, 1) = lower(t.letter)) >= v_min
          and (p_avoid is null or t.letter <> p_avoid)) then
        delete from wb_tmp_letters t
        where (select count(*) from public.category_words w
               where w.category_id = p_category_id and w.deleted_at is null and not w.is_alias
                 and (p_language = 'mixed' or w.language = p_language)
                 and left(w.normalized, 1) = lower(t.letter)) < v_min;
        exit;
      end if;
    end loop;
  end if;

  if p_avoid is not null and exists (select 1 from wb_tmp_letters where letter <> p_avoid) then
    delete from wb_tmp_letters where letter = p_avoid;
  end if;

  select sum(weight) into v_total from wb_tmp_letters;
  if v_total is null or v_total <= 0 then
    return chr(65 + floor(random() * 26)::int);
  end if;

  v_pick := random() * v_total;
  for r in select letter, weight from wb_tmp_letters order by letter loop
    v_acc := v_acc + r.weight;
    if v_pick < v_acc then return r.letter; end if;
  end loop;
  return (select letter from wb_tmp_letters order by letter desc limit 1);
end $$;

-- ---------------------------------------------------------------------------
-- Rate limiting: sliding window per user and action.
-- ---------------------------------------------------------------------------
create or replace function public.wb_rate_limit(p_user uuid, p_action text, p_max integer, p_window interval)
returns void language plpgsql set search_path = public, pg_temp as $$
declare v_count integer;
begin
  select count(*) into v_count from public.rate_limit_events
  where user_id = p_user and action = p_action and created_at > clock_timestamp() - p_window;
  if v_count >= p_max then perform public.wb_fail('RATE_LIMITED', p_action); end if;
  insert into public.rate_limit_events(user_id, action) values (p_user, p_action);
end $$;

-- ---------------------------------------------------------------------------
-- Membership helpers (used by RLS policies too)
-- ---------------------------------------------------------------------------
create or replace function public.wb_is_room_member(p_room_id uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $$
  select exists (
    select 1 from public.room_players
    where room_id = p_room_id and user_id = auth.uid() and status = 'active')
$$;

create or replace function public.wb_was_room_member(p_room_id uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $$
  select exists (
    select 1 from public.room_players
    where room_id = p_room_id and user_id = auth.uid() and status in ('active', 'left'))
$$;

create or replace function public.wb_require_member(p_room_id uuid)
returns public.room_players language plpgsql set search_path = public, pg_temp as $$
declare v public.room_players;
begin
  select * into v from public.room_players
  where room_id = p_room_id and user_id = auth.uid() and status = 'active';
  if not found then perform public.wb_fail('NOT_ROOM_MEMBER'); end if;
  return v;
end $$;

create or replace function public.wb_require_host(p_room_id uuid)
returns public.game_rooms language plpgsql set search_path = public, pg_temp as $$
declare v public.game_rooms;
begin
  select * into v from public.game_rooms where id = p_room_id for update;
  if not found then perform public.wb_fail('ROOM_NOT_FOUND'); end if;
  if v.host_id is distinct from auth.uid() then perform public.wb_fail('NOT_HOST'); end if;
  return v;
end $$;

-- ---------------------------------------------------------------------------
-- Realtime: persist first, then notify. A failed broadcast never rolls back
-- the game action; clients re-read state via get_room_state().
-- ---------------------------------------------------------------------------
create or replace function public.wb_emit(p_room_id uuid, p_event text, p_payload jsonb default '{}')
returns void language plpgsql security definer set search_path = public, pg_temp as $$
begin
  begin
    perform realtime.send(
      coalesce(p_payload, '{}'::jsonb) || jsonb_build_object(
        'room_id', p_room_id, 'event', p_event, 'server_time', clock_timestamp()),
      p_event, 'room:' || p_room_id::text, true);
  exception when others then
    raise warning 'wb_emit failed for room % event %: %', p_room_id, p_event, sqlerrm;
  end;
end $$;

create or replace function public.wb_audit(
  p_action text, p_room_id uuid, p_game_id uuid, p_target_id uuid, p_details jsonb default '{}')
returns void language sql security definer set search_path = public, pg_temp as $$
  insert into public.audit_log(actor_id, action, room_id, game_id, target_id, details)
  values (auth.uid(), p_action, p_room_id, p_game_id, p_target_id, coalesce(p_details, '{}'));
$$;

-- Random 6-char room code without ambiguous characters (no 0/O/1/I).
create or replace function public.wb_random_room_code()
returns text language plpgsql volatile set search_path = public, pg_temp as $$
declare
  v_alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_bytes bytea := extensions.gen_random_bytes(6);
  v_code text := '';
begin
  for i in 0..5 loop
    v_code := v_code || substr(v_alphabet, (get_byte(v_bytes, i) % 32) + 1, 1);
  end loop;
  return v_code;
end $$;
