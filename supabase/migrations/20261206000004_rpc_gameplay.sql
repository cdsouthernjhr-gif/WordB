-- Word Battle v1.1 — multiplayer game engine (server-authoritative).
--
-- OFFICIAL SCORING (see docs/game_rules.md):
--   eligible  = number of eligible players frozen when the round starts
--   unique valid answer        -> eligible points
--   valid answer in a group>1  -> 1 point for each player in the group
--   invalid / empty / late     -> 0 (late answers are rejected, never stored)

-- ---------------------------------------------------------------------------
-- JSON snapshots
-- ---------------------------------------------------------------------------
create or replace function public.wb_game_leaderboard_json(p_game_id uuid)
returns jsonb language sql stable security definer set search_path = public, pg_temp as $$
  with totals as (
    select rs.user_id, sum(rs.points)::int as total,
           count(*) filter (where rs.is_unique)::int as uniques,
           count(*) filter (where rs.group_size > 1)::int as duplicates
    from public.round_scores rs where rs.game_id = p_game_id group by rs.user_id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'user_id', t.user_id,
      'display_name', coalesce(rp.display_name, p.display_name),
      'avatar', coalesce(rp.avatar, p.avatar),
      'total', t.total, 'unique_answers', t.uniques, 'duplicate_answers', t.duplicates,
      'rank', t.rnk) order by t.rnk, coalesce(rp.display_name, p.display_name)), '[]'::jsonb)
  from (select *, rank() over (order by total desc) as rnk from totals) t
  join public.games g on g.id = p_game_id
  left join public.room_players rp on rp.room_id = g.room_id and rp.user_id = t.user_id
  left join public.profiles p on p.id = t.user_id
$$;

create or replace function public.wb_round_results_json(p_round_id uuid)
returns jsonb language sql stable security definer set search_path = public, pg_temp as $$
  select jsonb_build_object(
    'round_id', r.id, 'game_id', r.game_id, 'round_number', r.round_number,
    'letter', r.letter, 'category_id', r.category_id, 'status', r.status,
    'eligible_player_count', r.eligible_player_count,
    'dispute_deadline', r.dispute_deadline, 'scoring_version', r.scoring_version,
    'answers', coalesce((
      select jsonb_agg(jsonb_build_object(
        'answer_id', a.id, 'user_id', a.user_id,
        'display_name', coalesce(rp.display_name, 'Player'),
        'raw_answer', a.raw_answer, 'normalized', a.normalized,
        'validation_status', a.validation_status, 'review_override', a.review_override,
        'is_valid', a.is_valid, 'group_size', a.group_size, 'points', a.points)
        order by a.points desc, rp.display_name)
      from public.round_answers a
      left join public.room_players rp on rp.room_id = a.room_id and rp.user_id = a.user_id
      where a.round_id = r.id), '[]'::jsonb))
  from public.game_rounds r where r.id = p_round_id
$$;

-- ---------------------------------------------------------------------------
-- Internal: start a round. Freezes eligibility and the scoring base.
-- ---------------------------------------------------------------------------
create or replace function public.wb_start_round(p_game_id uuid, p_round_number integer)
returns public.game_rounds language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_game public.games;
  v_prev public.game_rounds;
  v_round public.game_rounds;
  v_category uuid;
  v_letter text;
  v_eligible uuid[];
  v_presence integer := public.wb_setting_int('presence_timeout_seconds', 45);
  v_lead integer := public.wb_setting_int('round_lead_in_seconds', 3);
  v_cat_names jsonb;
begin
  select * into v_game from public.games where id = p_game_id for update;

  select * into v_prev from public.game_rounds
   where game_id = p_game_id and round_number = p_round_number - 1;

  -- Category: random from the selection, avoiding an immediate repeat.
  select c into v_category from unnest(v_game.category_ids) c
   where cardinality(v_game.category_ids) = 1 or c is distinct from v_prev.category_id
   order by random() limit 1;

  v_letter := public.wb_pick_letter(v_game.language, 'normal', v_category, v_prev.letter);

  select array_agg(user_id order by joined_at) into v_eligible from public.room_players
   where room_id = v_game.room_id and status = 'active'
     and last_seen_at > clock_timestamp() - make_interval(secs => v_presence);
  if v_eligible is null then
    select array_agg(user_id order by joined_at) into v_eligible from public.room_players
     where room_id = v_game.room_id and status = 'active';
  end if;
  if v_eligible is null then perform public.wb_fail('NO_ACTIVE_PLAYERS'); end if;

  insert into public.game_rounds(game_id, room_id, round_number, letter, category_id,
                                 starts_at, ends_at, eligible_player_ids, eligible_player_count)
  values (p_game_id, v_game.room_id, p_round_number, v_letter, v_category,
          clock_timestamp() + make_interval(secs => v_lead),
          clock_timestamp() + make_interval(secs => v_lead + v_game.round_duration_seconds),
          v_eligible, cardinality(v_eligible))
  returning * into v_round;

  update public.games set current_round_number = p_round_number where id = p_game_id;
  update public.game_rooms set last_activity_at = now() where id = v_game.room_id;

  select jsonb_build_object('en', name_en, 'ms', name_ms) into v_cat_names
    from public.categories where id = v_category;

  perform public.wb_emit(v_game.room_id, 'round_started', jsonb_build_object(
    'game_id', p_game_id, 'round_id', v_round.id, 'round_number', p_round_number,
    'total_rounds', v_game.total_rounds, 'letter', v_letter, 'category_id', v_category,
    'category_name', v_cat_names, 'starts_at', v_round.starts_at, 'ends_at', v_round.ends_at,
    'eligible_player_count', v_round.eligible_player_count));
  return v_round;
end $$;

-- ---------------------------------------------------------------------------
-- Internal: (re)calculate scores for a round. Fully idempotent: it derives
-- everything from round_answers + review overrides, so it can be re-run after
-- dispute decisions without double counting.
-- ---------------------------------------------------------------------------
create or replace function public.wb_calculate_scores(p_round_id uuid)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
declare v_round public.game_rounds;
begin
  select * into v_round from public.game_rounds where id = p_round_id for update;

  update public.round_answers
     set is_valid = coalesce(review_override, validation_status = 'valid')
   where round_id = p_round_id;

  with groups as (
    select canonical, count(*)::int as n from public.round_answers
    where round_id = p_round_id and is_valid group by canonical
  )
  update public.round_answers a
     set group_size = case when a.is_valid then g.n else 0 end,
         points = case when not a.is_valid then 0
                       when g.n = 1 then v_round.eligible_player_count
                       else 1 end
    from (select a2.id, coalesce(gr.n, 0) as n from public.round_answers a2
          left join groups gr on gr.canonical = a2.canonical
          where a2.round_id = p_round_id) g
   where a.id = g.id;

  insert into public.round_scores(round_id, game_id, user_id, points, answer_status, group_size, is_unique)
  select a.round_id, a.game_id, a.user_id, a.points,
         case when a.is_valid then 'valid' else a.validation_status end,
         a.group_size, a.is_valid and a.group_size = 1
  from public.round_answers a where a.round_id = p_round_id
  on conflict (round_id, user_id) do update
     set points = excluded.points, answer_status = excluded.answer_status,
         group_size = excluded.group_size, is_unique = excluded.is_unique;

  update public.game_rounds set scoring_version = scoring_version + 1 where id = p_round_id;
end $$;

-- ---------------------------------------------------------------------------
-- Internal: close a round (idempotent).
-- ---------------------------------------------------------------------------
create or replace function public.wb_close_round(p_round_id uuid)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_round public.game_rounds;
  v_window integer := public.wb_setting_int('dispute_window_seconds', 60);
begin
  select * into v_round from public.game_rounds where id = p_round_id for update;
  if not found or v_round.status = 'closed' then return; end if;

  -- Eligible players who did not answer get an explicit empty answer (0 points).
  insert into public.round_answers(round_id, game_id, room_id, user_id, validation_status)
  select v_round.id, v_round.game_id, v_round.room_id, u, 'empty'
  from unnest(v_round.eligible_player_ids) u
  on conflict (round_id, user_id) do nothing;

  update public.game_rounds
     set status = 'closed', closed_at = clock_timestamp(), results_published_at = clock_timestamp(),
         dispute_deadline = clock_timestamp() + make_interval(secs => v_window)
   where id = p_round_id;

  perform public.wb_calculate_scores(p_round_id);

  perform public.wb_emit(v_round.room_id, 'round_finished', jsonb_build_object(
    'results', public.wb_round_results_json(p_round_id),
    'leaderboard', public.wb_game_leaderboard_json(v_round.game_id)));
  perform public.wb_emit(v_round.room_id, 'leaderboard_updated', jsonb_build_object(
    'game_id', v_round.game_id, 'leaderboard', public.wb_game_leaderboard_json(v_round.game_id)));
end $$;

-- ---------------------------------------------------------------------------
-- Internal: recompute statistics for one user (idempotent, derived data).
-- ---------------------------------------------------------------------------
create or replace function public.wb_refresh_statistics(p_user uuid)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
begin
  insert into public.player_statistics as s (
    user_id, mp_games, mp_wins, mp_total_points, mp_rounds_played, mp_unique_answers,
    mp_duplicate_answers, mp_highest_score, sp_sessions, sp_best_score, sp_best_verified_score,
    sp_total_accepted, sp_total_attempts, sp_total_play_seconds, updated_at)
  select p_user,
    coalesce(mp.games, 0), coalesce(mp.wins, 0), coalesce(mp.points, 0), coalesce(mp.rounds, 0),
    coalesce(mp.uniques, 0), coalesce(mp.dups, 0), coalesce(mp.best, 0),
    coalesce(sp.sessions, 0), coalesce(sp.best, 0), coalesce(sp.best_verified, 0),
    coalesce(sp.accepted, 0), coalesce(sp.attempts, 0), coalesce(sp.seconds, 0), now()
  from (select count(*)::int games, count(*) filter (where is_winner)::int wins,
               sum(final_score)::int points, sum(rounds_played)::int rounds,
               sum(unique_answers)::int uniques, sum(duplicate_answers)::int dups,
               max(final_score)::int best
        from public.game_history where user_id = p_user) mp,
       (select count(*)::int sessions, max(final_score)::int best,
               max(server_final_score) filter (where verification = 'server_rechecked')::int best_verified,
               sum(accepted_count)::int accepted,
               sum(accepted_count + provisional_count + invalid_count + duplicate_count)::int attempts,
               sum(duration_seconds)::int seconds
        from public.single_player_sessions where user_id = p_user) sp
  on conflict (user_id) do update set
    mp_games = excluded.mp_games, mp_wins = excluded.mp_wins, mp_total_points = excluded.mp_total_points,
    mp_rounds_played = excluded.mp_rounds_played, mp_unique_answers = excluded.mp_unique_answers,
    mp_duplicate_answers = excluded.mp_duplicate_answers, mp_highest_score = excluded.mp_highest_score,
    sp_sessions = excluded.sp_sessions, sp_best_score = excluded.sp_best_score,
    sp_best_verified_score = excluded.sp_best_verified_score, sp_total_accepted = excluded.sp_total_accepted,
    sp_total_attempts = excluded.sp_total_attempts, sp_total_play_seconds = excluded.sp_total_play_seconds,
    updated_at = now();
end $$;

-- ---------------------------------------------------------------------------
-- Internal: finish a game (idempotent).
-- ---------------------------------------------------------------------------
create or replace function public.wb_finish_game(p_game_id uuid, p_status text default 'finished')
returns void language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_game public.games;
  v_winners uuid[];
  v_players integer;
  r record;
begin
  select * into v_game from public.games where id = p_game_id for update;
  if not found or v_game.status <> 'in_progress' then return; end if;

  update public.answer_disputes set status = 'expired', resolved_at = now()
   where room_id = v_game.room_id and status = 'open'
     and round_id in (select id from public.game_rounds where game_id = p_game_id);

  select count(distinct user_id) into v_players from public.round_scores where game_id = p_game_id;

  insert into public.game_history(game_id, room_id, user_id, display_name, final_score, rank,
    rounds_played, valid_answers, unique_answers, duplicate_answers, is_winner, language, player_count)
  select p_game_id, v_game.room_id, t.user_id, coalesce(rp.display_name, 'Player'), t.total, t.rnk,
         t.rounds, t.valid, t.uniques, t.dups, t.rnk = 1 and t.total > 0, v_game.language, coalesce(v_players, 0)
  from (select user_id, sum(points)::int total, count(*)::int rounds,
               count(*) filter (where answer_status = 'valid')::int valid,
               count(*) filter (where is_unique)::int uniques,
               count(*) filter (where group_size > 1)::int dups,
               rank() over (order by sum(points) desc) rnk
        from public.round_scores where game_id = p_game_id group by user_id) t
  left join public.room_players rp on rp.room_id = v_game.room_id and rp.user_id = t.user_id
  on conflict (game_id, user_id) do nothing;

  select coalesce(array_agg(user_id), '{}') into v_winners from public.game_history
   where game_id = p_game_id and is_winner;

  update public.games set status = p_status, finished_at = now(), winner_ids = v_winners
   where id = p_game_id;
  update public.game_rooms set status = 'lobby', last_activity_at = now() where id = v_game.room_id;
  update public.room_players rp set is_ready = (rp.user_id = g.host_id)
    from public.game_rooms g where g.id = rp.room_id and rp.room_id = v_game.room_id;

  for r in select user_id from public.game_history where game_id = p_game_id loop
    perform public.wb_refresh_statistics(r.user_id);
  end loop;

  perform public.wb_audit('game_finished', v_game.room_id, p_game_id, null,
    jsonb_build_object('status', p_status, 'winners', v_winners));
  perform public.wb_emit(v_game.room_id, 'game_finished', jsonb_build_object(
    'game_id', p_game_id, 'status', p_status, 'winner_ids', v_winners,
    'leaderboard', public.wb_game_leaderboard_json(p_game_id)));
end $$;

-- ---------------------------------------------------------------------------
-- start_game (host only)
-- ---------------------------------------------------------------------------
create or replace function public.start_game(p_room_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_room public.game_rooms := public.wb_require_host(p_room_id);
  v_game public.games;
  v_round public.game_rounds;
  v_active integer;
  v_min integer := public.wb_setting_int('min_players', 2);
begin
  if v_room.status = 'playing' then
    -- Duplicate request: return the game that is already running.
    select * into v_game from public.games where room_id = p_room_id and status = 'in_progress';
    return jsonb_build_object('game_id', v_game.id, 'already_started', true);
  end if;
  if v_room.status <> 'lobby' then perform public.wb_fail('ROOM_NOT_IN_LOBBY'); end if;

  select count(*) into v_active from public.room_players where room_id = p_room_id and status = 'active';
  if v_active < v_min then perform public.wb_fail('NOT_ENOUGH_PLAYERS'); end if;
  if exists (select 1 from public.room_players
             where room_id = p_room_id and status = 'active' and not is_ready and user_id <> v_room.host_id) then
    perform public.wb_fail('PLAYERS_NOT_READY');
  end if;

  update public.room_players set last_seen_at = now() where room_id = p_room_id and user_id = v_user;

  insert into public.games(room_id, total_rounds, language, category_ids, round_duration_seconds, started_by)
  values (p_room_id, v_room.total_rounds, v_room.language, v_room.category_ids,
          v_room.round_duration_seconds, v_user)
  returning * into v_game;

  update public.game_rooms set status = 'playing', current_game_id = v_game.id, last_activity_at = now()
   where id = p_room_id;

  perform public.wb_audit('game_started', p_room_id, v_game.id, null, jsonb_build_object('players', v_active));
  perform public.wb_emit(p_room_id, 'game_started', jsonb_build_object(
    'game_id', v_game.id, 'total_rounds', v_game.total_rounds,
    'round_duration_seconds', v_game.round_duration_seconds));

  v_round := public.wb_start_round(v_game.id, 1);
  return jsonb_build_object('game_id', v_game.id, 'round_id', v_round.id, 'already_started', false);
end $$;

-- start_round: explicit alias used by maintenance/hosts; normally next_round is used.
create or replace function public.start_round(p_game_id uuid, p_round_number integer)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_game public.games;
  v_round public.game_rounds;
begin
  perform public.wb_require_user();
  select * into v_game from public.games where id = p_game_id;
  if not found then perform public.wb_fail('GAME_NOT_FOUND'); end if;
  perform public.wb_require_host(v_game.room_id);
  select * into v_game from public.games where id = p_game_id for update;
  if v_game.status <> 'in_progress' then perform public.wb_fail('GAME_NOT_IN_PROGRESS'); end if;
  select * into v_round from public.game_rounds where game_id = p_game_id and round_number = p_round_number;
  if found then return jsonb_build_object('round_id', v_round.id, 'already_started', true); end if;
  if p_round_number <> v_game.current_round_number + 1 or p_round_number > v_game.total_rounds then
    perform public.wb_fail('INVALID_ROUND_NUMBER');
  end if;
  if exists (select 1 from public.game_rounds where game_id = p_game_id and status = 'active') then
    perform public.wb_fail('ROUND_STILL_ACTIVE');
  end if;
  v_round := public.wb_start_round(p_game_id, p_round_number);
  return jsonb_build_object('round_id', v_round.id, 'already_started', false);
end $$;

-- ---------------------------------------------------------------------------
-- submit_answer: one answer per eligible player per round; idempotent per
-- client_request_id; deadlines enforced with the server clock.
-- ---------------------------------------------------------------------------
create or replace function public.submit_answer(p_round_id uuid, p_answer text, p_client_request_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_round public.game_rounds;
  v_game public.games;
  v_existing public.round_answers;
  v_now timestamptz;
  v_grace integer := public.wb_setting_int('submission_grace_ms', 500);
  v_check record;
  v_raw text := left(coalesce(p_answer, ''), 80);
  v_answer public.round_answers;
  v_count integer;
begin
  if p_client_request_id is null then perform public.wb_fail('MISSING_REQUEST_ID'); end if;
  perform public.wb_rate_limit(v_user, 'submit_answer', 30, interval '1 minute');

  select * into v_round from public.game_rounds where id = p_round_id for update;
  v_now := clock_timestamp();
  if not found then perform public.wb_fail('ROUND_NOT_FOUND'); end if;
  perform public.wb_require_member(v_round.room_id);
  if not (v_user = any(v_round.eligible_player_ids)) then perform public.wb_fail('NOT_ELIGIBLE'); end if;

  select * into v_existing from public.round_answers where round_id = p_round_id and user_id = v_user;
  if found then
    if v_existing.client_request_id = p_client_request_id then
      return jsonb_build_object('answer_id', v_existing.id, 'validation_status', v_existing.validation_status,
                                'normalized', v_existing.normalized, 'duplicate_request', true);
    end if;
    perform public.wb_fail('ALREADY_ANSWERED');
  end if;

  if v_round.status <> 'active' then perform public.wb_fail('ROUND_CLOSED'); end if;
  if v_now < v_round.starts_at then perform public.wb_fail('ROUND_NOT_STARTED'); end if;
  if v_now > v_round.ends_at + make_interval(secs => v_grace / 1000.0) then
    perform public.wb_fail('LATE_SUBMISSION');
  end if;

  select * into v_game from public.games where id = v_round.game_id;
  select * into v_check from public.wb_validate_answer(v_round.category_id, v_game.language, v_round.letter, v_raw);

  insert into public.round_answers(round_id, game_id, room_id, user_id, raw_answer, normalized,
                                   canonical, validation_status, client_request_id, submitted_at)
  values (p_round_id, v_round.game_id, v_round.room_id, v_user, v_raw, v_check.normalized,
          v_check.canonical, v_check.status, p_client_request_id, v_now)
  returning * into v_answer;

  update public.room_players set last_seen_at = now() where room_id = v_round.room_id and user_id = v_user;

  select count(*) into v_count from public.round_answers where round_id = p_round_id;
  perform public.wb_emit(v_round.room_id, 'answer_submitted', jsonb_build_object(
    'round_id', p_round_id, 'user_id', v_user, 'submitted_count', v_count,
    'eligible_player_count', v_round.eligible_player_count));

  if v_count >= v_round.eligible_player_count then
    perform public.wb_close_round(p_round_id);
  end if;

  return jsonb_build_object('answer_id', v_answer.id, 'validation_status', v_answer.validation_status,
                            'normalized', v_answer.normalized, 'duplicate_request', false,
                            'round_closed', v_count >= v_round.eligible_player_count);
end $$;

-- validate_answer: preview validation for a room's round without submitting
-- (e.g. host review tooling). Never reveals other players' answers.
create or replace function public.validate_answer(p_round_id uuid, p_answer text)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_round public.game_rounds;
  v_game public.games;
  v_check record;
begin
  perform public.wb_require_user();
  select * into v_round from public.game_rounds where id = p_round_id;
  if not found then perform public.wb_fail('ROUND_NOT_FOUND'); end if;
  perform public.wb_require_member(v_round.room_id);
  if v_round.status = 'active' then perform public.wb_fail('ROUND_STILL_ACTIVE'); end if;
  select * into v_game from public.games where id = v_round.game_id;
  select * into v_check from public.wb_validate_answer(v_round.category_id, v_game.language, v_round.letter, p_answer);
  return jsonb_build_object('validation_status', v_check.status, 'normalized', v_check.normalized,
                            'canonical', v_check.canonical);
end $$;

-- ---------------------------------------------------------------------------
-- close_round: any member, only after the deadline (or once everyone answered).
-- ---------------------------------------------------------------------------
create or replace function public.close_round(p_round_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_round public.game_rounds;
  v_grace integer := public.wb_setting_int('submission_grace_ms', 500);
  v_count integer;
begin
  perform public.wb_require_user();
  select * into v_round from public.game_rounds where id = p_round_id for update;
  if not found then perform public.wb_fail('ROUND_NOT_FOUND'); end if;
  perform public.wb_require_member(v_round.room_id);

  if v_round.status = 'active' then
    select count(*) into v_count from public.round_answers where round_id = p_round_id;
    if clock_timestamp() <= v_round.ends_at + make_interval(secs => v_grace / 1000.0)
       and v_count < v_round.eligible_player_count then
      perform public.wb_fail('ROUND_NOT_OVER');
    end if;
    perform public.wb_close_round(p_round_id);
  end if;
  return public.wb_round_results_json(p_round_id);
end $$;

-- calculate_scores: idempotent recalculation of a closed round (host only).
create or replace function public.calculate_scores(p_round_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_round public.game_rounds;
begin
  perform public.wb_require_user();
  select * into v_round from public.game_rounds where id = p_round_id;
  if not found then perform public.wb_fail('ROUND_NOT_FOUND'); end if;
  perform public.wb_require_host(v_round.room_id);
  if v_round.status <> 'closed' then perform public.wb_fail('ROUND_STILL_ACTIVE'); end if;
  perform public.wb_calculate_scores(p_round_id);
  perform public.wb_emit(v_round.room_id, 'score_updated', jsonb_build_object(
    'round_id', p_round_id, 'results', public.wb_round_results_json(p_round_id),
    'leaderboard', public.wb_game_leaderboard_json(v_round.game_id)));
  return public.wb_round_results_json(p_round_id);
end $$;

-- ---------------------------------------------------------------------------
-- next_round: host at any time after the round closed; any member once the
-- auto-advance delay has passed (keeps the game moving if the host vanishes).
-- p_expected_round makes duplicate requests harmless.
-- ---------------------------------------------------------------------------
create or replace function public.next_round(p_game_id uuid, p_expected_round integer)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_game public.games;
  v_room public.game_rooms;
  v_round public.game_rounds;
  v_new public.game_rounds;
  v_auto integer := public.wb_setting_int('auto_advance_seconds', 20);
begin
  select * into v_game from public.games where id = p_game_id;
  if not found then perform public.wb_fail('GAME_NOT_FOUND'); end if;
  perform public.wb_require_member(v_game.room_id);
  select * into v_room from public.game_rooms where id = v_game.room_id for update;
  select * into v_game from public.games where id = p_game_id for update;

  if v_game.status <> 'in_progress' then
    return jsonb_build_object('status', v_game.status, 'advanced', false);
  end if;
  if v_game.current_round_number <> p_expected_round then
    return jsonb_build_object('status', v_game.status, 'advanced', false,
                              'current_round_number', v_game.current_round_number);
  end if;

  select * into v_round from public.game_rounds where game_id = p_game_id and round_number = p_expected_round;
  if v_round.status <> 'closed' then perform public.wb_fail('ROUND_STILL_ACTIVE'); end if;
  if v_room.host_id <> v_user and clock_timestamp() < v_round.closed_at + make_interval(secs => v_auto) then
    perform public.wb_fail('NOT_HOST');
  end if;

  if exists (select 1 from public.answer_disputes where round_id = v_round.id and status = 'open') then
    if clock_timestamp() < v_round.dispute_deadline then perform public.wb_fail('DISPUTES_PENDING'); end if;
    update public.answer_disputes set status = 'expired', resolved_at = now()
     where round_id = v_round.id and status = 'open';
  end if;

  if v_game.current_round_number >= v_game.total_rounds then
    perform public.wb_finish_game(p_game_id, 'finished');
    return jsonb_build_object('status', 'finished', 'advanced', true);
  end if;

  v_new := public.wb_start_round(p_game_id, v_game.current_round_number + 1);
  return jsonb_build_object('status', 'in_progress', 'advanced', true, 'round_id', v_new.id,
                            'current_round_number', v_new.round_number);
end $$;

-- ---------------------------------------------------------------------------
-- finish_game: host may end the game early; the active round is scored first.
-- ---------------------------------------------------------------------------
create or replace function public.finish_game(p_game_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_game public.games;
  r record;
begin
  perform public.wb_require_user();
  select * into v_game from public.games where id = p_game_id;
  if not found then perform public.wb_fail('GAME_NOT_FOUND'); end if;
  perform public.wb_require_host(v_game.room_id);
  for r in select id from public.game_rounds where game_id = p_game_id and status = 'active' loop
    perform public.wb_close_round(r.id);
  end loop;
  perform public.wb_finish_game(p_game_id, 'finished');
  return jsonb_build_object('game_id', p_game_id,
                            'leaderboard', public.wb_game_leaderboard_json(p_game_id));
end $$;

-- sync_player_statistics: recompute the caller's statistics.
create or replace function public.sync_player_statistics()
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_stats public.player_statistics;
begin
  perform public.wb_rate_limit(v_user, 'sync_stats', 20, interval '1 minute');
  perform public.wb_refresh_statistics(v_user);
  select * into v_stats from public.player_statistics where user_id = v_user;
  return to_jsonb(v_stats);
end $$;

-- ---------------------------------------------------------------------------
-- get_room_state: the authoritative snapshot clients re-read after every
-- realtime event, reconnect or app resume. Other players' answers are only
-- included once the round is closed.
-- ---------------------------------------------------------------------------
create or replace function public.get_room_state(p_room_id uuid)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_user uuid := public.wb_require_user();
  v_room public.game_rooms;
  v_game public.games;
  v_round public.game_rounds;
  v_round_json jsonb;
  v_my_answer jsonb;
begin
  select * into v_room from public.game_rooms where id = p_room_id;
  if not found then perform public.wb_fail('ROOM_NOT_FOUND'); end if;
  if not public.wb_was_room_member(p_room_id) then perform public.wb_fail('NOT_ROOM_MEMBER'); end if;

  if v_room.current_game_id is not null then
    select * into v_game from public.games where id = v_room.current_game_id;
    select * into v_round from public.game_rounds
     where game_id = v_game.id order by round_number desc limit 1;
  end if;

  if v_round.id is not null then
    if v_round.status = 'closed' then
      v_round_json := public.wb_round_results_json(v_round.id);
    else
      v_round_json := jsonb_build_object(
        'round_id', v_round.id, 'game_id', v_round.game_id, 'round_number', v_round.round_number,
        'letter', v_round.letter, 'category_id', v_round.category_id, 'status', v_round.status,
        'eligible_player_count', v_round.eligible_player_count,
        'submitted_count', (select count(*) from public.round_answers where round_id = v_round.id),
        'answers', '[]'::jsonb);
    end if;
    v_round_json := v_round_json || jsonb_build_object(
      'starts_at', v_round.starts_at, 'ends_at', v_round.ends_at, 'closed_at', v_round.closed_at,
      'eligible_player_ids', to_jsonb(v_round.eligible_player_ids),
      'category_name', (select jsonb_build_object('en', name_en, 'ms', name_ms)
                        from public.categories where id = v_round.category_id));
    select jsonb_build_object('answer_id', id, 'raw_answer', raw_answer,
                              'validation_status', validation_status, 'points', points)
      into v_my_answer
      from public.round_answers where round_id = v_round.id and user_id = v_user;
  end if;

  return jsonb_build_object(
    'server_time', clock_timestamp(),
    'room', jsonb_build_object(
      'id', v_room.id, 'code', v_room.code, 'host_id', v_room.host_id, 'status', v_room.status,
      'max_players', v_room.max_players, 'language', v_room.language,
      'category_ids', to_jsonb(v_room.category_ids), 'total_rounds', v_room.total_rounds,
      'round_duration_seconds', v_room.round_duration_seconds, 'current_game_id', v_room.current_game_id),
    'players', public.wb_room_players_json(p_room_id),
    'game', case when v_game.id is null then null else jsonb_build_object(
      'id', v_game.id, 'status', v_game.status, 'total_rounds', v_game.total_rounds,
      'current_round_number', v_game.current_round_number, 'language', v_game.language,
      'winner_ids', to_jsonb(v_game.winner_ids), 'finished_at', v_game.finished_at) end,
    'round', v_round_json,
    'my_answer', v_my_answer,
    'leaderboard', case when v_game.id is null then '[]'::jsonb
                        else public.wb_game_leaderboard_json(v_game.id) end,
    'disputes', coalesce((
      select jsonb_agg(jsonb_build_object(
        'dispute_id', d.id, 'answer_id', d.answer_id, 'raised_by', d.raised_by,
        'reason', d.reason, 'requested_outcome', d.requested_outcome, 'status', d.status,
        'resolution_note', d.resolution_note, 'created_at', d.created_at) order by d.created_at)
      from public.answer_disputes d where d.round_id = v_round.id), '[]'::jsonb));
end $$;
