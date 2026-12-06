-- Word Battle v1.1 — disputes, answer review, leaderboards, single-player sync,
-- maintenance.

-- ---------------------------------------------------------------------------
-- raise_dispute: any active member, after results, within the dispute window,
-- only for the current round of an in-progress game.
-- Disputing a valid answer requests "reject"; disputing an invalid/unknown
-- answer requests "accept".
-- ---------------------------------------------------------------------------
create or replace function public.raise_dispute(p_answer_id uuid, p_reason text)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_answer public.round_answers;
  v_round public.game_rounds;
  v_game public.games;
  v_reason text := btrim(coalesce(p_reason, ''));
  v_outcome text;
  v_dispute public.answer_disputes;
  v_max integer := public.wb_setting_int('max_disputes_per_round', 3);
begin
  select * into v_answer from public.round_answers where id = p_answer_id;
  if not found then perform public.wb_fail('ANSWER_NOT_FOUND'); end if;
  perform public.wb_require_member(v_answer.room_id);
  perform public.wb_rate_limit(v_user, 'raise_dispute', 10, interval '1 minute');

  select * into v_round from public.game_rounds where id = v_answer.round_id for update;
  select * into v_game from public.games where id = v_round.game_id;

  if v_round.status <> 'closed' then perform public.wb_fail('ROUND_STILL_ACTIVE'); end if;
  if v_game.status <> 'in_progress' or v_game.current_round_number <> v_round.round_number then
    perform public.wb_fail('DISPUTE_WINDOW_CLOSED');
  end if;
  if clock_timestamp() > v_round.dispute_deadline then perform public.wb_fail('DISPUTE_WINDOW_CLOSED'); end if;
  if v_answer.validation_status = 'empty' then perform public.wb_fail('CANNOT_DISPUTE_EMPTY'); end if;
  if char_length(v_reason) not between 3 and 280 then perform public.wb_fail('INVALID_DISPUTE_REASON'); end if;
  if (select count(*) from public.answer_disputes where round_id = v_round.id and raised_by = v_user) >= v_max then
    perform public.wb_fail('TOO_MANY_DISPUTES');
  end if;

  v_outcome := case when v_answer.is_valid then 'reject' else 'accept' end;

  begin
    insert into public.answer_disputes(round_id, answer_id, room_id, raised_by, reason, requested_outcome)
    values (v_round.id, p_answer_id, v_answer.room_id, v_user, v_reason, v_outcome)
    returning * into v_dispute;
  exception when unique_violation then
    perform public.wb_fail('ALREADY_DISPUTED');
  end;

  perform public.wb_audit('dispute_created', v_answer.room_id, v_round.game_id, v_dispute.id,
    jsonb_build_object('answer_id', p_answer_id, 'requested_outcome', v_outcome));
  perform public.wb_emit(v_answer.room_id, 'dispute_created', jsonb_build_object(
    'dispute_id', v_dispute.id, 'answer_id', p_answer_id, 'round_id', v_round.id,
    'raised_by', v_user, 'requested_outcome', v_outcome, 'reason', v_reason));
  return jsonb_build_object('dispute_id', v_dispute.id, 'requested_outcome', v_outcome);
end $$;

-- ---------------------------------------------------------------------------
-- Internal: apply a validity decision to an answer and every identical answer
-- in the same round, then transactionally recalculate the round.
-- ---------------------------------------------------------------------------
create or replace function public.wb_apply_review(p_answer_id uuid, p_valid boolean)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
declare v_answer public.round_answers;
begin
  select * into v_answer from public.round_answers where id = p_answer_id for update;
  update public.round_answers set review_override = p_valid
   where round_id = v_answer.round_id and canonical = v_answer.canonical
     and validation_status <> 'empty';
  perform public.wb_calculate_scores(v_answer.round_id);
end $$;

-- ---------------------------------------------------------------------------
-- resolve_dispute (host only). Accepting a dispute applies the requested
-- outcome; rejecting leaves the answer as is. Every decision is audited.
-- ---------------------------------------------------------------------------
create or replace function public.resolve_dispute(p_dispute_id uuid, p_accept boolean, p_note text default null)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_dispute public.answer_disputes;
  v_round public.game_rounds;
  v_game public.games;
begin
  select * into v_dispute from public.answer_disputes where id = p_dispute_id;
  if not found then perform public.wb_fail('DISPUTE_NOT_FOUND'); end if;
  perform public.wb_require_host(v_dispute.room_id);
  select * into v_dispute from public.answer_disputes where id = p_dispute_id for update;
  if v_dispute.status <> 'open' then
    return jsonb_build_object('dispute_id', p_dispute_id, 'status', v_dispute.status, 'already_resolved', true);
  end if;
  select * into v_round from public.game_rounds where id = v_dispute.round_id for update;
  select * into v_game from public.games where id = v_round.game_id;
  if v_game.status <> 'in_progress' then perform public.wb_fail('GAME_NOT_IN_PROGRESS'); end if;

  if p_accept then
    perform public.wb_apply_review(v_dispute.answer_id, v_dispute.requested_outcome = 'accept');
  end if;

  -- Resolve every open dispute about the same answer with the same decision.
  update public.answer_disputes
     set status = case when p_accept then 'accepted' else 'rejected' end,
         resolved_by = v_user, resolved_at = now(), resolution_note = left(p_note, 280)
   where answer_id = v_dispute.answer_id and status = 'open' and requested_outcome = v_dispute.requested_outcome;

  perform public.wb_audit('dispute_resolved', v_dispute.room_id, v_round.game_id, p_dispute_id,
    jsonb_build_object('accepted', p_accept, 'answer_id', v_dispute.answer_id, 'note', p_note));
  perform public.wb_emit(v_dispute.room_id, 'answer_review', jsonb_build_object(
    'dispute_id', p_dispute_id, 'answer_id', v_dispute.answer_id, 'accepted', p_accept));
  perform public.wb_emit(v_dispute.room_id, 'score_updated', jsonb_build_object(
    'round_id', v_round.id, 'results', public.wb_round_results_json(v_round.id),
    'leaderboard', public.wb_game_leaderboard_json(v_round.game_id)));
  return jsonb_build_object('dispute_id', p_dispute_id,
                            'status', case when p_accept then 'accepted' else 'rejected' end);
end $$;

-- ---------------------------------------------------------------------------
-- review_answer (host only): manual review of answers the dictionary could not
-- confirm (unknown_pending_review), within the dispute window.
-- ---------------------------------------------------------------------------
create or replace function public.review_answer(p_answer_id uuid, p_accept boolean)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_answer public.round_answers;
  v_round public.game_rounds;
  v_game public.games;
begin
  perform public.wb_require_user();
  select * into v_answer from public.round_answers where id = p_answer_id;
  if not found then perform public.wb_fail('ANSWER_NOT_FOUND'); end if;
  perform public.wb_require_host(v_answer.room_id);
  select * into v_round from public.game_rounds where id = v_answer.round_id for update;
  select * into v_game from public.games where id = v_round.game_id;
  if v_round.status <> 'closed' then perform public.wb_fail('ROUND_STILL_ACTIVE'); end if;
  if v_game.status <> 'in_progress' or clock_timestamp() > v_round.dispute_deadline then
    perform public.wb_fail('DISPUTE_WINDOW_CLOSED');
  end if;
  if v_answer.validation_status <> 'unknown_pending_review' then perform public.wb_fail('ANSWER_NOT_REVIEWABLE'); end if;

  perform public.wb_apply_review(p_answer_id, p_accept);
  perform public.wb_audit('answer_reviewed', v_answer.room_id, v_round.game_id, p_answer_id,
    jsonb_build_object('accepted', p_accept));
  perform public.wb_emit(v_answer.room_id, 'answer_review', jsonb_build_object(
    'answer_id', p_answer_id, 'accepted', p_accept));
  perform public.wb_emit(v_answer.room_id, 'score_updated', jsonb_build_object(
    'round_id', v_round.id, 'results', public.wb_round_results_json(v_round.id),
    'leaderboard', public.wb_game_leaderboard_json(v_round.game_id)));
  return public.wb_round_results_json(v_round.id);
end $$;

-- ---------------------------------------------------------------------------
-- get_leaderboard
--   scope 'game'      : totals for one game (member only)
--   scope 'room'      : totals across all finished games of a room (member only)
--   scope 'global_mp' : all-time multiplayer points
--   scope 'global_sp' : best server-rechecked single-player score
-- ---------------------------------------------------------------------------
create or replace function public.get_leaderboard(p_scope text, p_id uuid default null, p_limit integer default 50)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_limit integer := least(greatest(coalesce(p_limit, 50), 1), 100);
  v_room uuid;
begin
  perform public.wb_require_user();
  if p_scope = 'game' then
    select room_id into v_room from public.games where id = p_id;
    if v_room is null or not public.wb_was_room_member(v_room) then perform public.wb_fail('NOT_ROOM_MEMBER'); end if;
    return public.wb_game_leaderboard_json(p_id);
  elsif p_scope = 'room' then
    if not public.wb_was_room_member(p_id) then perform public.wb_fail('NOT_ROOM_MEMBER'); end if;
    return coalesce((
      select jsonb_agg(x order by (x ->> 'rank')::int) from (
        select jsonb_build_object('user_id', user_id, 'display_name', max(display_name),
               'total', sum(final_score), 'games', count(*), 'wins', count(*) filter (where is_winner),
               'rank', rank() over (order by sum(final_score) desc)) x
        from public.game_history where room_id = p_id group by user_id limit v_limit) s), '[]'::jsonb);
  elsif p_scope = 'global_mp' then
    return coalesce((
      select jsonb_agg(x order by (x ->> 'rank')::int) from (
        select jsonb_build_object('user_id', s.user_id, 'display_name', p.display_name, 'avatar', p.avatar,
               'total', s.mp_total_points, 'games', s.mp_games, 'wins', s.mp_wins,
               'rank', rank() over (order by s.mp_total_points desc)) x
        from public.player_statistics s join public.profiles p on p.id = s.user_id
        where s.mp_games > 0 and p.deleted_at is null
        order by s.mp_total_points desc limit v_limit) s), '[]'::jsonb);
  elsif p_scope = 'global_sp' then
    return coalesce((
      select jsonb_agg(x order by (x ->> 'rank')::int) from (
        select jsonb_build_object('user_id', s.user_id, 'display_name', p.display_name, 'avatar', p.avatar,
               'total', s.sp_best_verified_score, 'games', s.sp_sessions,
               'rank', rank() over (order by s.sp_best_verified_score desc)) x
        from public.player_statistics s join public.profiles p on p.id = s.user_id
        where s.sp_best_verified_score > 0 and p.deleted_at is null
        order by s.sp_best_verified_score desc limit v_limit) s), '[]'::jsonb);
  end if;
  perform public.wb_fail('INVALID_SCOPE');
  return null;
end $$;

-- ---------------------------------------------------------------------------
-- sync_single_player_session: idempotent upload of a locally played session.
-- The server re-checks every accepted word against its own vocabulary and
-- recomputes the score. Timing cannot be verified and is never claimed to be:
--   server_rechecked : words and score re-validated by the server
--   server_mismatch  : server vocabulary disagrees with the local result
--   local_unverified : practice-mode provisional words could not be confirmed
-- ---------------------------------------------------------------------------
create or replace function public.sync_single_player_session(p_session jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_id uuid := (p_session ->> 'id')::uuid;
  v_existing public.single_player_sessions;
  v_session public.single_player_sessions;
  v_answers jsonb := coalesce(p_session -> 'answers', '[]'::jsonb);
  v_multiplier numeric;
  v_server_base integer := 0;
  v_verification text;
  a jsonb;
  v_check record;
  v_cat uuid;
  v_status text;
  v_server_status text;
  v_lang text := p_session ->> 'language';
begin
  if v_id is null then perform public.wb_fail('MISSING_SESSION_ID'); end if;
  perform public.wb_rate_limit(v_user, 'sync_session', 60, interval '1 minute');

  select * into v_existing from public.single_player_sessions where id = v_id;
  if found then
    if v_existing.user_id <> v_user then perform public.wb_fail('SESSION_CONFLICT'); end if;
    return jsonb_build_object('id', v_id, 'verification', v_existing.verification,
                              'server_final_score', v_existing.server_final_score, 'already_synced', true);
  end if;

  if jsonb_typeof(v_answers) <> 'array' or jsonb_array_length(v_answers) > 1000 then
    perform public.wb_fail('INVALID_SESSION_PAYLOAD');
  end if;

  insert into public.profiles(id) values (v_user) on conflict (id) do nothing;

  v_multiplier := (p_session ->> 'multiplier')::numeric;
  insert into public.single_player_sessions(
    id, user_id, local_guest_id, language, category_mode, category_ids, letter_mode, mini_round_seconds,
    duration_seconds, difficulty, validation_policy, starting_letters, accepted_count, provisional_count,
    invalid_count, duplicate_count, base_points, multiplier, final_score, started_at, completed_at,
    client_app_version)
  values (
    v_id, v_user, left(p_session ->> 'local_guest_id', 64), v_lang, p_session ->> 'category_mode',
    array(select jsonb_array_elements_text(p_session -> 'category_ids'))::uuid[],
    p_session ->> 'letter_mode', (p_session ->> 'mini_round_seconds')::int,
    (p_session ->> 'duration_seconds')::int, p_session ->> 'difficulty', p_session ->> 'validation_policy',
    array(select jsonb_array_elements_text(coalesce(p_session -> 'starting_letters', '[]'::jsonb))),
    (p_session ->> 'accepted_count')::int, coalesce((p_session ->> 'provisional_count')::int, 0),
    (p_session ->> 'invalid_count')::int, (p_session ->> 'duplicate_count')::int,
    (p_session ->> 'base_points')::int, v_multiplier, (p_session ->> 'final_score')::int,
    (p_session ->> 'started_at')::timestamptz, (p_session ->> 'completed_at')::timestamptz,
    left(p_session ->> 'client_app_version', 32))
  returning * into v_session;

  for a in select * from jsonb_array_elements(v_answers) loop
    v_status := a ->> 'status';
    v_cat := nullif(a ->> 'category_id', '')::uuid;
    v_server_status := null;
    if v_status in ('valid', 'provisional') and v_cat is not null then
      select * into v_check from public.wb_validate_answer(v_cat, v_lang, a ->> 'letter', a ->> 'raw_answer');
      v_server_status := v_check.status;
      if v_server_status = 'valid' then v_server_base := v_server_base + 10; end if;
    end if;
    insert into public.single_player_answers(id, session_id, user_id, raw_answer, normalized, letter,
      category_id, status, rejection_reason, points, server_status, submitted_offset_ms)
    values ((a ->> 'id')::uuid, v_id, v_user, left(a ->> 'raw_answer', 80), coalesce(a ->> 'normalized', ''),
      a ->> 'letter', v_cat, v_status, left(a ->> 'rejection_reason', 64),
      coalesce((a ->> 'points')::int, 0), v_server_status, coalesce((a ->> 'submitted_offset_ms')::int, 0))
    on conflict (id) do nothing;
  end loop;

  if v_session.validation_policy = 'practice' and v_session.provisional_count > 0 then
    v_verification := 'local_unverified';
  elsif round(v_server_base * v_multiplier) = v_session.final_score then
    v_verification := 'server_rechecked';
  else
    v_verification := 'server_mismatch';
  end if;

  update public.single_player_sessions
     set verification = v_verification, server_final_score = round(v_server_base * v_multiplier)::int
   where id = v_id;
  perform public.wb_refresh_statistics(v_user);

  return jsonb_build_object('id', v_id, 'verification', v_verification,
                            'server_final_score', round(v_server_base * v_multiplier)::int,
                            'already_synced', false);
end $$;

-- ---------------------------------------------------------------------------
-- maintain_rooms: service role only (Edge Function `room-maintenance` or
-- pg_cron). Closes overdue rounds, expires idle rooms, abandons dead games.
-- ---------------------------------------------------------------------------
create or replace function public.maintain_rooms()
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_closed integer := 0;
  v_expired integer := 0;
  v_abandoned integer := 0;
  v_idle integer := public.wb_setting_int('room_idle_expiry_minutes', 120);
  r record;
begin
  if auth.role() <> 'service_role' and current_user not in ('postgres', 'service_role') then
    perform public.wb_fail('FORBIDDEN');
  end if;

  for r in select id from public.game_rounds
           where status = 'active' and ends_at < clock_timestamp() - interval '10 seconds' loop
    perform public.wb_close_round(r.id);
    v_closed := v_closed + 1;
  end loop;

  for r in select g.id from public.games g join public.game_rooms rm on rm.id = g.room_id
           where g.status = 'in_progress'
             and not exists (select 1 from public.room_players p where p.room_id = g.room_id
                             and p.status = 'active' and p.last_seen_at > now() - interval '10 minutes') loop
    perform public.wb_finish_game(r.id, 'abandoned');
    v_abandoned := v_abandoned + 1;
  end loop;

  with x as (
    update public.game_rooms set status = 'expired'
     where status <> 'expired'
       and (expires_at < now() or last_activity_at < now() - make_interval(mins => v_idle))
       and not exists (select 1 from public.games g where g.room_id = game_rooms.id and g.status = 'in_progress')
    returning 1)
  select count(*) into v_expired from x;

  delete from public.rate_limit_events where created_at < now() - interval '1 day';

  return jsonb_build_object('closed_rounds', v_closed, 'abandoned_games', v_abandoned, 'expired_rooms', v_expired);
end $$;
