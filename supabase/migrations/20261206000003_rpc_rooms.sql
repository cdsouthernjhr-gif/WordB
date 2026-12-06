-- Word Battle v1.1 — room system RPCs.
-- Every function verifies authentication, membership, permissions and state.

-- ---------------------------------------------------------------------------
-- Internal: snapshot helpers
-- ---------------------------------------------------------------------------
create or replace function public.wb_room_players_json(p_room_id uuid)
returns jsonb language sql stable security definer set search_path = public, pg_temp as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'user_id', rp.user_id, 'display_name', rp.display_name, 'avatar', rp.avatar,
      'status', rp.status, 'is_ready', rp.is_ready, 'joined_at', rp.joined_at,
      'last_seen_at', rp.last_seen_at,
      'is_host', rp.user_id = r.host_id) order by rp.joined_at), '[]'::jsonb)
  from public.room_players rp join public.game_rooms r on r.id = rp.room_id
  where rp.room_id = p_room_id and rp.status = 'active'
$$;

create or replace function public.wb_validate_category_ids(p_user uuid, p_ids uuid[])
returns uuid[] language plpgsql stable set search_path = public, pg_temp as $$
declare v_ids uuid[];
begin
  if p_ids is null or cardinality(p_ids) = 0 then
    select array_agg(id order by name_en) into v_ids from public.categories
    where is_default and is_active and deleted_at is null and archived_at is null;
    return v_ids;
  end if;
  if cardinality(p_ids) > 30 then perform public.wb_fail('TOO_MANY_CATEGORIES'); end if;
  select array_agg(distinct id) into v_ids from public.categories
  where id = any(p_ids) and is_active and deleted_at is null and archived_at is null
    and (is_default or visibility = 'public' or owner_id = p_user);
  if v_ids is null or cardinality(v_ids) <> (select count(distinct x) from unnest(p_ids) x) then
    perform public.wb_fail('INVALID_CATEGORY_SELECTION');
  end if;
  return v_ids;
end $$;

create or replace function public.wb_clean_name(p_name text)
returns text language plpgsql immutable set search_path = public, pg_temp as $$
declare v text := btrim(regexp_replace(coalesce(p_name, ''), '\s+', ' ', 'g'));
begin
  if char_length(v) < 1 or char_length(v) > 24 then perform public.wb_fail('INVALID_DISPLAY_NAME'); end if;
  return v;
end $$;

-- Pick the next host: earliest-joined active, recently seen player.
create or replace function public.wb_next_host(p_room_id uuid, p_exclude uuid)
returns uuid language sql stable set search_path = public, pg_temp as $$
  select user_id from public.room_players
  where room_id = p_room_id and status = 'active' and user_id is distinct from p_exclude
  order by (last_seen_at > clock_timestamp() - make_interval(secs => public.wb_setting_int('presence_timeout_seconds', 45))) desc,
           joined_at asc
  limit 1
$$;

create or replace function public.wb_set_host(p_room_id uuid, p_new_host uuid, p_reason text)
returns void language plpgsql set search_path = public, pg_temp as $$
declare v_old uuid;
begin
  select host_id into v_old from public.game_rooms where id = p_room_id;
  if v_old is not distinct from p_new_host then return; end if;
  update public.game_rooms set host_id = p_new_host, last_activity_at = now() where id = p_room_id;
  perform public.wb_audit('host_transferred', p_room_id, null, p_new_host,
    jsonb_build_object('from', v_old, 'reason', p_reason));
  perform public.wb_emit(p_room_id, 'host_changed',
    jsonb_build_object('old_host_id', v_old, 'new_host_id', p_new_host, 'reason', p_reason));
end $$;

-- ---------------------------------------------------------------------------
-- get_server_time: clients compute their clock offset from this.
-- ---------------------------------------------------------------------------
create or replace function public.get_server_time()
returns timestamptz language sql volatile set search_path = public, pg_temp as $$
  select clock_timestamp()
$$;

-- ---------------------------------------------------------------------------
-- create_room
-- ---------------------------------------------------------------------------
create or replace function public.create_room(
  p_display_name text,
  p_avatar text default 'fox',
  p_language text default 'mixed',
  p_category_ids uuid[] default null,
  p_total_rounds integer default 5,
  p_round_duration_seconds integer default 30,
  p_max_players integer default 10)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_name text := public.wb_clean_name(p_display_name);
  v_room public.game_rooms;
  v_cats uuid[];
  v_attempt integer := 0;
begin
  perform public.wb_rate_limit(v_user, 'create_room', 5, interval '1 minute');
  if p_language not in ('ms', 'en', 'mixed') then perform public.wb_fail('INVALID_LANGUAGE'); end if;
  if p_total_rounds not between 1 and 20 then perform public.wb_fail('INVALID_ROUNDS'); end if;
  if p_round_duration_seconds not between 10 and 120 then perform public.wb_fail('INVALID_DURATION'); end if;
  if p_max_players not between 2 and 10 then perform public.wb_fail('INVALID_MAX_PLAYERS'); end if;
  v_cats := public.wb_validate_category_ids(v_user, p_category_ids);

  -- Ensure a profile exists (e.g. users created before the trigger existed).
  insert into public.profiles(id, display_name) values (v_user, v_name) on conflict (id) do nothing;

  loop
    v_attempt := v_attempt + 1;
    begin
      insert into public.game_rooms(code, host_id, language, category_ids, total_rounds,
                                    round_duration_seconds, max_players)
      values (public.wb_random_room_code(), v_user, p_language, v_cats, p_total_rounds,
              p_round_duration_seconds, p_max_players)
      returning * into v_room;
      exit;
    exception when unique_violation then
      if v_attempt >= 20 then perform public.wb_fail('ROOM_CODE_EXHAUSTED'); end if;
    end;
  end loop;

  insert into public.room_players(room_id, user_id, display_name, avatar, is_ready)
  values (v_room.id, v_user, v_name, coalesce(nullif(left(p_avatar, 32), ''), 'fox'), true);

  perform public.wb_audit('room_created', v_room.id, null, null, jsonb_build_object('code', v_room.code));
  return jsonb_build_object('room_id', v_room.id, 'code', v_room.code);
end $$;

-- ---------------------------------------------------------------------------
-- join_room: concurrency-safe capacity check (row lock on the room).
-- Re-joining an existing membership is a reconnect and never needs capacity.
-- ---------------------------------------------------------------------------
create or replace function public.join_room(p_code text, p_display_name text, p_avatar text default 'fox')
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_name text := public.wb_clean_name(p_display_name);
  v_code text := upper(btrim(coalesce(p_code, '')));
  v_room public.game_rooms;
  v_member public.room_players;
  v_active integer;
begin
  perform public.wb_rate_limit(v_user, 'join_room', 10, interval '1 minute');
  -- Not-found is RETURNED, not raised: raising would roll back the rate-limit
  -- record above and make room-code guessing unthrottled.
  if v_code !~ '^[A-Z2-9]{6}$' then return jsonb_build_object('error', 'ROOM_NOT_FOUND'); end if;

  select * into v_room from public.game_rooms
  where code = v_code and status <> 'expired' for update;
  if not found or v_room.expires_at < now() then return jsonb_build_object('error', 'ROOM_NOT_FOUND'); end if;

  insert into public.profiles(id, display_name) values (v_user, v_name) on conflict (id) do nothing;

  select * into v_member from public.room_players where room_id = v_room.id and user_id = v_user;
  if found then
    if v_member.status = 'kicked' then perform public.wb_fail('KICKED_FROM_ROOM'); end if;
    if v_member.status = 'left' then
      select count(*) into v_active from public.room_players where room_id = v_room.id and status = 'active';
      if v_active >= v_room.max_players then perform public.wb_fail('ROOM_FULL'); end if;
    end if;
    update public.room_players
       set status = 'active', left_at = null, last_seen_at = now(),
           display_name = v_name, avatar = coalesce(nullif(left(p_avatar, 32), ''), avatar)
     where id = v_member.id;
    update public.game_rooms set last_activity_at = now() where id = v_room.id;
    if v_member.status <> 'active' then
      perform public.wb_emit(v_room.id, 'player_joined',
        jsonb_build_object('user_id', v_user, 'display_name', v_name, 'reconnected', true));
    end if;
    return jsonb_build_object('room_id', v_room.id, 'code', v_room.code, 'reconnected', true);
  end if;

  select count(*) into v_active from public.room_players where room_id = v_room.id and status = 'active';
  if v_active >= v_room.max_players then perform public.wb_fail('ROOM_FULL'); end if;

  insert into public.room_players(room_id, user_id, display_name, avatar)
  values (v_room.id, v_user, v_name, coalesce(nullif(left(p_avatar, 32), ''), 'fox'));
  update public.game_rooms set last_activity_at = now() where id = v_room.id;

  perform public.wb_emit(v_room.id, 'player_joined',
    jsonb_build_object('user_id', v_user, 'display_name', v_name, 'reconnected', false));
  return jsonb_build_object('room_id', v_room.id, 'code', v_room.code, 'reconnected', false);
end $$;

-- ---------------------------------------------------------------------------
-- leave_room
-- ---------------------------------------------------------------------------
create or replace function public.leave_room(p_room_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_room public.game_rooms;
  v_next uuid;
begin
  select * into v_room from public.game_rooms where id = p_room_id for update;
  if not found then perform public.wb_fail('ROOM_NOT_FOUND'); end if;

  update public.room_players set status = 'left', left_at = now(), is_ready = false
   where room_id = p_room_id and user_id = v_user and status = 'active';
  if not found then
    return jsonb_build_object('left', false);   -- idempotent: already left
  end if;

  perform public.wb_emit(p_room_id, 'player_left', jsonb_build_object('user_id', v_user));

  if v_room.host_id = v_user then
    v_next := public.wb_next_host(p_room_id, v_user);
    if v_next is not null then
      perform public.wb_set_host(p_room_id, v_next, 'host_left');
    end if;
  end if;

  if not exists (select 1 from public.room_players where room_id = p_room_id and status = 'active') then
    update public.games set status = 'abandoned', finished_at = now()
     where room_id = p_room_id and status = 'in_progress';
    update public.game_rounds set status = 'closed', closed_at = now()
     where room_id = p_room_id and status = 'active';
    update public.game_rooms set status = 'expired' where id = p_room_id;
  end if;

  return jsonb_build_object('left', true);
end $$;

-- ---------------------------------------------------------------------------
-- heartbeat: keeps last_seen_at fresh (server-side presence for host failover
-- and round eligibility). Client Presence is used for UI only.
-- ---------------------------------------------------------------------------
create or replace function public.heartbeat(p_room_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_room public.game_rooms;
  v_timeout integer := public.wb_setting_int('host_timeout_seconds', 30);
  v_host_seen timestamptz;
begin
  update public.room_players set last_seen_at = now()
   where room_id = p_room_id and user_id = v_user and status = 'active';
  if not found then perform public.wb_fail('NOT_ROOM_MEMBER'); end if;
  update public.game_rooms set last_activity_at = now() where id = p_room_id
  returning * into v_room;

  -- Automatic host failover when the host stops sending heartbeats.
  select last_seen_at into v_host_seen from public.room_players
   where room_id = p_room_id and user_id = v_room.host_id and status = 'active';
  if v_host_seen is null or v_host_seen < now() - make_interval(secs => v_timeout) then
    select * into v_room from public.game_rooms where id = p_room_id for update;
    -- Re-check under the lock: another heartbeat may have already failed over.
    select last_seen_at into v_host_seen from public.room_players
     where room_id = p_room_id and user_id = v_room.host_id and status = 'active';
    if (v_host_seen is null or v_host_seen < now() - make_interval(secs => v_timeout))
       and public.wb_next_host(p_room_id, v_room.host_id) is not null then
      perform public.wb_set_host(p_room_id, public.wb_next_host(p_room_id, v_room.host_id), 'host_timeout');
    end if;
  end if;

  return jsonb_build_object('server_time', clock_timestamp());
end $$;

-- ---------------------------------------------------------------------------
-- transfer_host (host only)
-- ---------------------------------------------------------------------------
create or replace function public.transfer_host(p_room_id uuid, p_new_host_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_room public.game_rooms;
begin
  perform public.wb_require_user();
  v_room := public.wb_require_host(p_room_id);
  if not exists (select 1 from public.room_players
                 where room_id = p_room_id and user_id = p_new_host_id and status = 'active') then
    perform public.wb_fail('TARGET_NOT_IN_ROOM');
  end if;
  perform public.wb_set_host(p_room_id, p_new_host_id, 'manual');
  return jsonb_build_object('host_id', p_new_host_id);
end $$;

-- ---------------------------------------------------------------------------
-- kick_player (host only, lobby only)
-- ---------------------------------------------------------------------------
create or replace function public.kick_player(p_room_id uuid, p_user_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_room public.game_rooms;
begin
  perform public.wb_require_user();
  v_room := public.wb_require_host(p_room_id);
  if p_user_id = v_room.host_id then perform public.wb_fail('CANNOT_KICK_HOST'); end if;
  update public.room_players set status = 'kicked', left_at = now(), is_ready = false
   where room_id = p_room_id and user_id = p_user_id and status = 'active';
  if not found then perform public.wb_fail('TARGET_NOT_IN_ROOM'); end if;
  perform public.wb_audit('player_kicked', p_room_id, null, p_user_id, '{}');
  perform public.wb_emit(p_room_id, 'player_left', jsonb_build_object('user_id', p_user_id, 'kicked', true));
  return jsonb_build_object('kicked', true);
end $$;

-- ---------------------------------------------------------------------------
-- update_player_ready
-- ---------------------------------------------------------------------------
create or replace function public.update_player_ready(p_room_id uuid, p_ready boolean)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_user uuid := public.wb_require_user();
begin
  perform public.wb_rate_limit(v_user, 'ready', 30, interval '1 minute');
  update public.room_players set is_ready = p_ready, last_seen_at = now()
   where room_id = p_room_id and user_id = v_user and status = 'active';
  if not found then perform public.wb_fail('NOT_ROOM_MEMBER'); end if;
  perform public.wb_emit(p_room_id, 'player_ready', jsonb_build_object('user_id', v_user, 'is_ready', p_ready));
  return jsonb_build_object('is_ready', p_ready);
end $$;

-- ---------------------------------------------------------------------------
-- update_room_settings (host only, lobby only)
-- ---------------------------------------------------------------------------
create or replace function public.update_room_settings(
  p_room_id uuid,
  p_language text default null,
  p_category_ids uuid[] default null,
  p_total_rounds integer default null,
  p_round_duration_seconds integer default null)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_room public.game_rooms := public.wb_require_host(p_room_id);
  v_cats uuid[];
begin
  if v_room.status <> 'lobby' then perform public.wb_fail('ROOM_NOT_IN_LOBBY'); end if;
  if p_language is not null and p_language not in ('ms', 'en', 'mixed') then perform public.wb_fail('INVALID_LANGUAGE'); end if;
  if p_total_rounds is not null and p_total_rounds not between 1 and 20 then perform public.wb_fail('INVALID_ROUNDS'); end if;
  if p_round_duration_seconds is not null and p_round_duration_seconds not between 10 and 120 then
    perform public.wb_fail('INVALID_DURATION');
  end if;
  if p_category_ids is not null then v_cats := public.wb_validate_category_ids(v_user, p_category_ids); end if;

  update public.game_rooms set
    language = coalesce(p_language, language),
    category_ids = coalesce(v_cats, category_ids),
    total_rounds = coalesce(p_total_rounds, total_rounds),
    round_duration_seconds = coalesce(p_round_duration_seconds, round_duration_seconds),
    last_activity_at = now()
  where id = p_room_id returning * into v_room;

  perform public.wb_emit(p_room_id, 'room_updated', jsonb_build_object(
    'language', v_room.language, 'category_ids', v_room.category_ids,
    'total_rounds', v_room.total_rounds, 'round_duration_seconds', v_room.round_duration_seconds));
  return jsonb_build_object('updated', true);
end $$;
