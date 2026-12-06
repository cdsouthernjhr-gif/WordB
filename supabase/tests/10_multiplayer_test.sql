-- Multiplayer engine, scoring, disputes, host failover, reconnection.
\set ON_ERROR_STOP 1
\set QUIET 1
set client_min_messages = notice;

-- Users u1..u11 ---------------------------------------------------------------
select tests.set('u' || i, tests.create_user('Player' || i)::text) from generate_series(1, 11) i;
select tests.set('countries', (select id::text from categories where slug = 'countries'));
select tests.set('fruits', (select id::text from categories where slug = 'fruits'));

\set as_u1 'reset role; select tests.login(tests.uid(''u1'')); set role authenticated;'
\set as_u2 'reset role; select tests.login(tests.uid(''u2'')); set role authenticated;'
\set as_u3 'reset role; select tests.login(tests.uid(''u3'')); set role authenticated;'
\set as_u7 'reset role; select tests.login(tests.uid(''u7'')); set role authenticated;'
\set as_u10 'reset role; select tests.login(tests.uid(''u10'')); set role authenticated;'
\set as_u11 'reset role; select tests.login(tests.uid(''u11'')); set role authenticated;'
\set as_admin 'reset role; select tests.login(null);'

-- Room creation ---------------------------------------------------------------
:as_u1
select tests.set('room', (create_room('Host', 'fox', 'mixed', null, 3, 30, 10) ->> 'room_id'));
:as_admin
select tests.set('code', (select code from game_rooms where id = tests.uid('room')));
select tests.assert_true(tests.get('code') ~ '^[A-Z2-9]{6}$', 'room code has 6 unambiguous characters');
select tests.assert_eq((select cardinality(category_ids) from game_rooms where id = tests.uid('room')), 18,
                       'default room uses all 18 default categories');

-- Ten players, eleventh rejected ------------------------------------------------
do $$ begin
  for i in 2..10 loop
    perform tests.login(tests.uid('u' || i));
    perform join_room(lower(tests.get('code')), 'Player' || i, 'owl');
  end loop;
end $$;
select tests.assert_eq((select count(*)::int from room_players where room_id = tests.uid('room') and status = 'active'),
                       10, '10 players in room (host included)');
:as_u11
select tests.expect_error(format('select join_room(%L, %L)', tests.get('code'), 'Eleven'), 'WB_ROOM_FULL',
                          '11th player is rejected');
select tests.expect_error(format('select get_room_state(%L)', tests.get('room')), 'WB_NOT_ROOM_MEMBER',
                          'non-member cannot read room state');
select tests.assert_eq((select count(*)::int from game_rooms), 0, 'RLS hides rooms from non-members');

-- Re-join by an existing member is a reconnect, not a capacity violation.
:as_u3
select tests.assert_eq((join_room(tests.get('code'), 'Player3') ->> 'reconnected')::boolean, true,
                       'member re-join is a reconnect even when room is full');

-- Start game: permissions and readiness ----------------------------------------
select tests.expect_error(format('select start_game(%L)', tests.get('room')), 'WB_NOT_HOST', 'only host can start');
:as_u1
select tests.expect_error(format('select start_game(%L)', tests.get('room')), 'WB_PLAYERS_NOT_READY',
                          'cannot start until everyone is ready');
:as_admin
do $$ begin
  for i in 2..10 loop
    perform tests.login(tests.uid('u' || i));
    perform update_player_ready(tests.uid('room'), true);
  end loop;
end $$;
:as_u1
select tests.set('game', (start_game(tests.uid('room')) ->> 'game_id'));
select tests.assert_eq((start_game(tests.uid('room')) ->> 'already_started')::boolean, true,
                       'duplicate start_game is idempotent');

:as_admin
select tests.set('r1', (select id::text from game_rounds where game_id = tests.uid('game') and round_number = 1));
select tests.assert_eq((select eligible_player_count from game_rounds where id = tests.uid('r1')), 10,
                       'eligible player count frozen at 10');
-- Make round 1 deterministic: letter B, category Countries.
update game_rounds set letter = 'B', category_id = tests.uid('countries'), starts_at = now() - interval '1 second'
 where id = tests.uid('r1');

-- Submissions -------------------------------------------------------------------
do $$
declare answers text[] := array['Brazil', 'brazil ', 'BRAZIL', 'Belgium', 'belgium', 'Brunei', 'Banana', 'Xylophone', 'Bzzzt'];
begin
  for i in 2..10 loop
    perform tests.login(tests.uid('u' || i));
    perform tests.set('req' || i, gen_random_uuid()::text);
    perform submit_answer(tests.uid('r1'), answers[i - 1], tests.uid('req' || i));
  end loop;
end $$;

:as_u2
select tests.assert_eq((submit_answer(tests.uid('r1'), 'Brazil', tests.uid('req2')) ->> 'duplicate_request')::boolean,
                       true, 'same client_request_id is idempotent');
select tests.expect_error(format('select submit_answer(%L, %L, %L)', tests.get('r1'), 'Bhutan', gen_random_uuid()),
                          'WB_ALREADY_ANSWERED', 'one answer per player per round');
select tests.assert_eq((select count(*)::int from round_answers where round_id = tests.uid('r1')), 1,
                       'RLS: answers of others hidden while round is active');
select tests.expect_error(format('select close_round(%L)', tests.get('r1')), 'WB_ROUND_NOT_OVER',
                          'cannot close before deadline');

:as_admin
select tests.assert_eq((select validation_status from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u8')),
                       'invalid_category', 'Banana is a known word from another category');
select tests.assert_eq((select validation_status from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u9')),
                       'invalid_letter', 'Xylophone does not start with B');
select tests.assert_eq((select validation_status from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u10')),
                       'unknown_pending_review', 'unknown word goes to review');

-- Deadline passes: late answer rejected
update game_rounds set ends_at = now() - interval '2 seconds', starts_at = now() - interval '40 seconds'
 where id = tests.uid('r1');
:as_u1
select tests.expect_error(format('select submit_answer(%L, %L, %L)', tests.get('r1'), 'Bahrain', gen_random_uuid()),
                          'WB_LATE_SUBMISSION', 'late answer is rejected');
select tests.assert_eq(close_round(tests.uid('r1')) ->> 'status', 'closed', 'round closes after deadline');
select tests.assert_eq(close_round(tests.uid('r1')) ->> 'status', 'closed', 'close_round is idempotent');

:as_admin
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r1') and user_id = tests.uid('u2')), 1,
                       'Brazil x3: 1 point each');
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r1') and user_id = tests.uid('u4')), 1,
                       'Brazil (third player): 1 point');
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r1') and user_id = tests.uid('u5')), 1,
                       'Belgium x2: 1 point each');
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r1') and user_id = tests.uid('u7')), 10,
                       'Brunei unique: 10 points (eligible count)');
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r1') and user_id = tests.uid('u1')), 0,
                       'no answer: 0 points');
select tests.assert_eq((select answer_status from round_scores where round_id = tests.uid('r1') and user_id = tests.uid('u1')), 'empty',
                       'no answer recorded as empty');
select tests.assert_eq((select sum(points)::int from round_scores where round_id = tests.uid('r1')), 15,
                       'round 1 total = 3 + 2 + 10');
select tests.assert_eq((select count(*)::int from round_scores where round_id = tests.uid('r1')), 10,
                       'one score row per eligible player');

:as_u3
select tests.assert_eq((select count(*)::int from round_answers where round_id = tests.uid('r1')), 10,
                       'RLS: all answers visible after round closes');
select tests.expect_error(format('select calculate_scores(%L)', tests.get('r1')), 'WB_NOT_HOST',
                          'only host can trigger recalculation');

-- Disputes -------------------------------------------------------------------------
:as_u7
select tests.set('a10', (select id::text from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u10')));
select tests.set('a8', (select id::text from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u8')));
select tests.set('a9', (select id::text from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u9')));
select tests.set('a2', (select id::text from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u2')));
select tests.set('a1', (select id::text from round_answers where round_id = tests.uid('r1') and user_id = tests.uid('u1')));
select tests.set('d1', (raise_dispute(tests.uid('a10'), 'Bzzzt is a real country in my atlas') ->> 'dispute_id'));
select tests.expect_error(format('select raise_dispute(%L, %L)', tests.get('a10'), 'again please'), 'WB_ALREADY_DISPUTED',
                          'cannot dispute the same answer twice');
select tests.expect_error(format('select raise_dispute(%L, %L)', tests.get('a1'), 'no answer'), 'WB_CANNOT_DISPUTE_EMPTY',
                          'empty answers cannot be disputed');
select tests.expect_error(format('select raise_dispute(%L, %L)', tests.get('a8'), 'x'), 'WB_INVALID_DISPUTE_REASON',
                          'dispute needs a reason');
select raise_dispute(tests.uid('a8'), 'banana republic?');
select raise_dispute(tests.uid('a9'), 'close enough');
select tests.expect_error(format('select raise_dispute(%L, %L)', tests.get('a2'), 'Brazil is fine'), 'WB_TOO_MANY_DISPUTES',
                          'anti-spam: max 3 disputes per player per round');
select tests.expect_error(format('select resolve_dispute(%L, true)', tests.get('d1')), 'WB_NOT_HOST',
                          'non-host cannot resolve disputes');
:as_u1
select tests.assert_eq(resolve_dispute(tests.uid('d1'), true, 'accepted by host') ->> 'status', 'accepted',
                       'host accepts dispute');
select tests.assert_eq((resolve_dispute(tests.uid('d1'), true) ->> 'already_resolved')::boolean, true,
                       'resolving twice is idempotent');
:as_admin
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r1') and user_id = tests.uid('u10')), 10,
                       'accepted unique answer now scores 10');
select tests.assert_eq((select sum(points)::int from round_scores where round_id = tests.uid('r1')), 25,
                       'round total recalculated transactionally');
:as_u1
select calculate_scores(tests.uid('r1'));
select calculate_scores(tests.uid('r1'));
:as_admin
select tests.assert_eq((select sum(points)::int from round_scores where round_id = tests.uid('r1')), 25,
                       'repeated recalculation is idempotent');
select tests.assert_true(exists (select 1 from audit_log where action = 'dispute_resolved' and target_id = tests.uid('d1')),
                         'dispute decision is audited');
:as_u1
select tests.expect_error(format('select review_answer(%L, true)', tests.get('a2')), 'WB_ANSWER_NOT_REVIEWABLE',
                          'only unknown answers can be manually reviewed');

-- Advancing -----------------------------------------------------------------------
:as_u3
select tests.expect_error(format('select next_round(%L, 1)', tests.get('game')), 'WB_NOT_HOST',
                          'non-host cannot advance before auto-advance delay');
:as_u1
select tests.expect_error(format('select next_round(%L, 1)', tests.get('game')), 'WB_DISPUTES_PENDING',
                          'cannot advance while disputes are open inside the window');
select resolve_dispute(id, false, 'no') from answer_disputes where round_id = tests.uid('r1') and status = 'open';

-- Players 9 and 10 leave before round 2: eligibility shrinks to 8.
:as_admin
do $$ begin
  perform tests.login(tests.uid('u9')); perform leave_room(tests.uid('room'));
  perform tests.login(tests.uid('u10')); perform leave_room(tests.uid('room'));
end $$;
:as_u1
select tests.assert_eq((next_round(tests.uid('game'), 1) ->> 'advanced')::boolean, true, 'host advances to round 2');
select tests.assert_eq((next_round(tests.uid('game'), 1) ->> 'advanced')::boolean, false,
                       'duplicate next_round request is harmless');
:as_admin
select tests.set('r2', (select id::text from game_rounds where game_id = tests.uid('game') and round_number = 2));
select tests.assert_eq((select eligible_player_count from game_rounds where id = tests.uid('r2')), 8,
                       'round 2 eligibility frozen at 8');
update game_rounds set letter = 'M', category_id = tests.uid('fruits'), starts_at = now() - interval '1 second'
 where id = tests.uid('r2');

-- Player 8 disconnects mid-round; scoring base stays 8.
do $$ begin
  perform tests.login(tests.uid('u8')); perform leave_room(tests.uid('room'));
end $$;
:as_u2
select submit_answer(tests.uid('r2'), 'Mango', gen_random_uuid());
:as_u3
select submit_answer(tests.uid('r2'), 'Melon', gen_random_uuid());
:as_u7
select submit_answer(tests.uid('r2'), 'mango', gen_random_uuid());
:as_u10
select tests.expect_error(format('select submit_answer(%L, %L, %L)', tests.get('r2'), 'Mangosteen', gen_random_uuid()),
                          'WB_NOT_ROOM_MEMBER', 'player who left cannot submit');
-- Reconnect: u10 rejoins but was not eligible for round 2.
select tests.assert_eq((join_room(tests.get('code'), 'Player10') ->> 'reconnected')::boolean, true, 'player reconnects');
select tests.expect_error(format('select submit_answer(%L, %L, %L)', tests.get('r2'), 'Mangosteen', gen_random_uuid()),
                          'WB_NOT_ELIGIBLE', 'reconnected player is not eligible mid-round');
:as_admin
update game_rounds set ends_at = now() - interval '2 seconds', starts_at = now() - interval '40 seconds'
 where id = tests.uid('r2');
:as_u3
select close_round(tests.uid('r2'));
:as_admin
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r2') and user_id = tests.uid('u3')), 8,
                       'unique answer worth frozen eligible count (8) despite disconnect');
select tests.assert_eq((select points from round_scores where round_id = tests.uid('r2') and user_id = tests.uid('u7')), 1,
                       'mango duplicate (case-insensitive): 1 point');

-- Host failover ---------------------------------------------------------------
update room_players set last_seen_at = now() - interval '5 minutes' where user_id = tests.uid('u1');
:as_u3
select heartbeat(tests.uid('room'));
:as_admin
select tests.assert_eq((select host_id from game_rooms where id = tests.uid('room')), tests.uid('u2'),
                       'stale host replaced by earliest-joined active player');
select tests.assert_true(exists (select 1 from realtime.messages where event = 'host_changed'), 'host_changed broadcast');
:as_u1
select tests.expect_error(format('select finish_game(%L)', tests.get('game')), 'WB_NOT_HOST', 'old host lost host rights');
select tests.expect_error(format('select transfer_host(%L, %L)', tests.get('room'), tests.get('u1')), 'WB_NOT_HOST',
                          'old host cannot transfer host');
:as_u2
select transfer_host(tests.uid('room'), tests.uid('u1'));
:as_admin
select tests.assert_eq((select host_id from game_rooms where id = tests.uid('room')), tests.uid('u1'), 'manual host transfer');

-- Finish game -----------------------------------------------------------------
:as_u1
select finish_game(tests.uid('game'));
:as_admin
select tests.assert_eq((select status from games where id = tests.uid('game')), 'finished', 'game finished');
select tests.assert_eq((select status from game_rooms where id = tests.uid('room')), 'lobby', 'room back in lobby');
select tests.assert_eq((select final_score from game_history where game_id = tests.uid('game') and user_id = tests.uid('u7')), 11,
                       'game history total for u7 (10 + 1)');
select tests.assert_eq((select rank from game_history where game_id = tests.uid('game') and user_id = tests.uid('u7')), 1,
                       'u7 ranked first');
select tests.assert_eq((select is_winner from game_history where game_id = tests.uid('game') and user_id = tests.uid('u7')), true,
                       'u7 is winner');
select tests.assert_eq((select mp_games from player_statistics where user_id = tests.uid('u7')), 1, 'statistics synced');
select tests.assert_eq((select mp_unique_answers from player_statistics where user_id = tests.uid('u7')), 1,
                       'unique answers counted');
:as_u1
select tests.assert_eq((finish_game(tests.uid('game')) ->> 'game_id')::uuid, tests.uid('game'),
                       'finish_game idempotent');
select tests.assert_true(jsonb_array_length(get_leaderboard('game', tests.uid('game'))) >= 8, 'game leaderboard');
select tests.assert_true(jsonb_array_length(get_leaderboard('global_mp')) >= 8, 'global leaderboard');

-- Realtime events emitted -----------------------------------------------------
:as_admin
select tests.assert_eq((select count(distinct event)::int from realtime.messages
                        where topic = 'room:' || tests.get('room')
                          and event in ('player_joined', 'player_left', 'player_ready', 'game_started', 'round_started',
                                        'answer_submitted', 'round_finished', 'answer_review', 'dispute_created',
                                        'score_updated', 'leaderboard_updated', 'game_finished')), 12,
                       'all 12 required realtime events were broadcast');
select tests.assert_true(not exists (select 1 from realtime.messages where event = 'answer_submitted'
                                     and payload ? 'raw_answer'), 'answer_submitted never leaks answer text');
