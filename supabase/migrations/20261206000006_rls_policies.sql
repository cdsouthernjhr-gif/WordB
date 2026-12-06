-- Word Battle v1.1 — Row Level Security, privileges and Realtime authorization.
-- Principle: clients READ through RLS and WRITE game state only through RPCs.

-- ---------------------------------------------------------------------------
-- Membership helpers used by policies
-- ---------------------------------------------------------------------------
create or replace function public.wb_is_game_member(p_game_id uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $$
  select exists (select 1 from public.games g
                 join public.room_players rp on rp.room_id = g.room_id
                 where g.id = p_game_id and rp.user_id = auth.uid() and rp.status in ('active', 'left'))
$$;

create or replace function public.wb_round_is_closed(p_round_id uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $$
  select exists (select 1 from public.game_rounds where id = p_round_id and status = 'closed')
$$;

create or replace function public.wb_can_see_category(p_category_id uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $$
  select exists (select 1 from public.categories c where c.id = p_category_id and c.deleted_at is null
                 and (c.is_default or c.visibility = 'public' or c.owner_id = auth.uid()))
$$;

create or replace function public.wb_owns_custom_category(p_category_id uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $$
  select exists (select 1 from public.categories c where c.id = p_category_id
                 and c.owner_id = auth.uid() and not c.is_default and c.deleted_at is null)
$$;

-- Topic format: room:<uuid>. Only active members of that room may join it.
create or replace function public.wb_realtime_topic_member(p_topic text)
returns boolean language plpgsql stable security definer set search_path = public, pg_temp as $$
declare v_room uuid;
begin
  if p_topic is null or p_topic !~ '^room:[0-9a-f-]{36}$' then return false; end if;
  v_room := substr(p_topic, 6)::uuid;
  return public.wb_is_room_member(v_room);
exception when others then
  return false;
end $$;

-- Cap custom vocabulary size per category.
create or replace function public.wb_category_words_limit()
returns trigger language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if (select count(*) from public.category_words where category_id = new.category_id and deleted_at is null) >= 2000 then
    perform public.wb_fail('CATEGORY_WORD_LIMIT');
  end if;
  return new;
end $$;
create trigger category_words_limit before insert on public.category_words
  for each row execute function public.wb_category_words_limit();

-- Limit custom categories per user.
create or replace function public.wb_categories_limit()
returns trigger language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if new.owner_id is not null and
     (select count(*) from public.categories where owner_id = new.owner_id and deleted_at is null) >= 100 then
    perform public.wb_fail('CATEGORY_LIMIT');
  end if;
  return new;
end $$;
create trigger categories_limit before insert on public.categories
  for each row execute function public.wb_categories_limit();

-- ---------------------------------------------------------------------------
-- Enable RLS everywhere
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.game_rooms enable row level security;
alter table public.room_players enable row level security;
alter table public.games enable row level security;
alter table public.game_rounds enable row level security;
alter table public.categories enable row level security;
alter table public.category_words enable row level security;
alter table public.round_answers enable row level security;
alter table public.answer_disputes enable row level security;
alter table public.round_scores enable row level security;
alter table public.player_statistics enable row level security;
alter table public.game_history enable row level security;
alter table public.single_player_sessions enable row level security;
alter table public.single_player_answers enable row level security;
alter table public.game_settings enable row level security;
alter table public.dictionary_versions enable row level security;
alter table public.letter_profiles enable row level security;
alter table public.audit_log enable row level security;
alter table public.rate_limit_events enable row level security;

-- ---------------------------------------------------------------------------
-- Table privileges: start from nothing, then grant the minimum.
-- ---------------------------------------------------------------------------
revoke all on all tables in schema public from anon, authenticated;

grant select on public.profiles, public.game_rooms, public.room_players, public.games, public.game_rounds,
  public.categories, public.category_words, public.round_answers, public.answer_disputes, public.round_scores,
  public.player_statistics, public.game_history, public.single_player_sessions, public.single_player_answers,
  public.game_settings, public.dictionary_versions, public.letter_profiles
  to authenticated;
grant select on public.game_settings, public.dictionary_versions, public.letter_profiles,
  public.categories, public.category_words to anon;

grant update (username, display_name, avatar, preferred_language) on public.profiles to authenticated;
grant insert (owner_id, visibility, name_en, name_ms, description_en, description_ms, aliases, languages, icon)
  on public.categories to authenticated;
grant update (visibility, name_en, name_ms, description_en, description_ms, aliases, languages, icon,
  is_active, archived_at) on public.categories to authenticated;
grant insert (category_id, language, word, canonical, is_alias) on public.category_words to authenticated;
grant update (word, canonical, is_alias, deleted_at) on public.category_words to authenticated;
grant delete on public.category_words to authenticated;

-- ---------------------------------------------------------------------------
-- Policies
-- ---------------------------------------------------------------------------
create policy profiles_read on public.profiles for select to authenticated
  using (deleted_at is null or id = auth.uid());
create policy profiles_update_own on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

create policy rooms_read_members on public.game_rooms for select to authenticated
  using (public.wb_was_room_member(id));
create policy room_players_read_members on public.room_players for select to authenticated
  using (public.wb_was_room_member(room_id));
create policy games_read_members on public.games for select to authenticated
  using (public.wb_was_room_member(room_id));
create policy rounds_read_members on public.game_rounds for select to authenticated
  using (public.wb_was_room_member(room_id));

-- Answers stay private until the round is closed.
create policy answers_read on public.round_answers for select to authenticated
  using (user_id = auth.uid()
         or (public.wb_was_room_member(room_id) and public.wb_round_is_closed(round_id)));

create policy disputes_read_members on public.answer_disputes for select to authenticated
  using (public.wb_was_room_member(room_id));
create policy scores_read_members on public.round_scores for select to authenticated
  using (public.wb_is_game_member(game_id));
create policy history_read on public.game_history for select to authenticated
  using (user_id = auth.uid() or public.wb_was_room_member(room_id));
create policy statistics_read on public.player_statistics for select to authenticated using (true);

create policy sp_sessions_read_own on public.single_player_sessions for select to authenticated
  using (user_id = auth.uid());
create policy sp_answers_read_own on public.single_player_answers for select to authenticated
  using (user_id = auth.uid());

create policy categories_read on public.categories for select to anon, authenticated
  using (deleted_at is null and (is_default or visibility = 'public' or owner_id = auth.uid()));
create policy categories_insert_own on public.categories for insert to authenticated
  with check (owner_id = auth.uid() and not is_default);
create policy categories_update_own on public.categories for update to authenticated
  using (owner_id = auth.uid() and not is_default)
  with check (owner_id = auth.uid() and not is_default);

create policy category_words_read on public.category_words for select to anon, authenticated
  using (deleted_at is null and public.wb_can_see_category(category_id));
create policy category_words_insert_own on public.category_words for insert to authenticated
  with check (public.wb_owns_custom_category(category_id));
create policy category_words_update_own on public.category_words for update to authenticated
  using (public.wb_owns_custom_category(category_id))
  with check (public.wb_owns_custom_category(category_id));
create policy category_words_delete_own on public.category_words for delete to authenticated
  using (public.wb_owns_custom_category(category_id));

create policy settings_read on public.game_settings for select to anon, authenticated using (true);
create policy dictionary_versions_read on public.dictionary_versions for select to anon, authenticated using (true);
create policy letter_profiles_read on public.letter_profiles for select to anon, authenticated using (true);
-- audit_log and rate_limit_events: RLS enabled, no policies => no client access.

-- ---------------------------------------------------------------------------
-- Function privileges. Supabase grants EXECUTE to PUBLIC by default, so revoke
-- everything and re-grant only the client-facing RPCs.
-- ---------------------------------------------------------------------------
revoke execute on all functions in schema public from public, anon, authenticated;

grant execute on function
  public.get_server_time(),
  public.create_room(text, text, text, uuid[], integer, integer, integer),
  public.join_room(text, text, text),
  public.leave_room(uuid),
  public.heartbeat(uuid),
  public.transfer_host(uuid, uuid),
  public.kick_player(uuid, uuid),
  public.update_player_ready(uuid, boolean),
  public.update_room_settings(uuid, text, uuid[], integer, integer),
  public.start_game(uuid),
  public.start_round(uuid, integer),
  public.submit_answer(uuid, text, uuid),
  public.validate_answer(uuid, text),
  public.close_round(uuid),
  public.calculate_scores(uuid),
  public.next_round(uuid, integer),
  public.finish_game(uuid),
  public.sync_player_statistics(),
  public.get_room_state(uuid),
  public.raise_dispute(uuid, text),
  public.resolve_dispute(uuid, boolean, text),
  public.review_answer(uuid, boolean),
  public.get_leaderboard(text, uuid, integer),
  public.sync_single_player_session(jsonb)
to authenticated;

-- Helpers evaluated inside RLS policies / client-fired triggers run with the
-- caller's privileges. They only reveal facts about the caller or pure text.
grant execute on function
  public.wb_is_room_member(uuid), public.wb_was_room_member(uuid), public.wb_is_game_member(uuid),
  public.wb_round_is_closed(uuid), public.wb_can_see_category(uuid), public.wb_owns_custom_category(uuid),
  public.wb_realtime_topic_member(text), public.wb_normalize(text), public.wb_match_key(text),
  public.wb_fail(text, text), public.wb_touch_updated_at()
to authenticated;
grant execute on function public.wb_can_see_category(uuid) to anon;

grant execute on function public.maintain_rooms() to service_role;

-- ---------------------------------------------------------------------------
-- Realtime authorization (private channels). Clients may RECEIVE broadcasts
-- and presence for rooms they belong to, and may only WRITE presence.
-- Game events are broadcast exclusively by the server (realtime.send).
-- ---------------------------------------------------------------------------
create policy wb_room_members_receive on realtime.messages for select to authenticated
  using (extension in ('broadcast', 'presence') and public.wb_realtime_topic_member(realtime.topic()));
create policy wb_room_members_presence on realtime.messages for insert to authenticated
  with check (extension = 'presence' and public.wb_realtime_topic_member(realtime.topic()));
