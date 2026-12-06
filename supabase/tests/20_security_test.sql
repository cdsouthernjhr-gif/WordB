-- RLS, privileges, realtime authorization, rate limiting, custom categories,
-- room code uniqueness and room isolation.
\set ON_ERROR_STOP 1
\set QUIET 1

select tests.set('s' || i, tests.create_user('Sec' || i)::text) from generate_series(1, 6) i;
\set as_s1 'reset role; select tests.login(tests.uid(''s1'')); set role authenticated;'
\set as_s2 'reset role; select tests.login(tests.uid(''s2'')); set role authenticated;'
\set as_s3 'reset role; select tests.login(tests.uid(''s3'')); set role authenticated;'
\set as_s4 'reset role; select tests.login(tests.uid(''s4'')); set role authenticated;'
\set as_anon 'reset role; select tests.login(null); set role anon;'
\set as_admin 'reset role; select tests.login(null);'

:as_s1
select tests.set('roomA', create_room('Alpha', 'fox', 'en', null, 2, 30, 4) ->> 'room_id');
:as_admin
select tests.set('codeA', (select code from game_rooms where id = tests.uid('roomA')));
:as_s2
select join_room(tests.get('codeA'), 'Beta');

-- Unauthenticated / anon ------------------------------------------------------
:as_anon
select tests.expect_error($$select create_room('x')$$, 'permission denied', 'anon cannot call create_room');
select tests.expect_error($$select * from game_rooms$$, 'permission denied', 'anon cannot read rooms');
select tests.assert_true((select count(*) from categories where is_default) = 18, 'anon can read default categories');
select tests.assert_true((select count(*) from letter_profiles) = 6, 'anon can read letter profiles');

-- Authenticated but no auth.uid() (e.g. forged role) -----------------------------
reset role; select tests.login(null); set role authenticated;
select tests.expect_error($$select create_room('x')$$, 'WB_NOT_AUTHENTICATED', 'RPC requires a user');

-- Direct writes are forbidden --------------------------------------------------
:as_s1
select tests.expect_error(format($$update game_rooms set host_id = %L where id = %L$$, tests.get('s1'), tests.get('roomA')),
                          'permission denied', 'host cannot update room row directly');
select tests.expect_error(format($$insert into round_scores(round_id, game_id, user_id, points, answer_status) values (gen_random_uuid(), gen_random_uuid(), %L, 10, 'valid')$$, tests.get('s1')),
                          'permission denied', 'client cannot insert scores');
select tests.expect_error($$update round_scores set points = 10$$, 'permission denied', 'client cannot modify scores');
select tests.expect_error($$update player_statistics set mp_total_points = 999999$$, 'permission denied',
                          'client cannot modify statistics');
select tests.expect_error($$delete from round_answers$$, 'permission denied', 'client cannot delete answers');
select tests.expect_error($$insert into single_player_sessions(id) values (gen_random_uuid())$$, 'permission denied',
                          'client cannot write sessions directly');
select tests.expect_error($$update game_rounds set ends_at = now() + interval '1 hour'$$, 'permission denied',
                          'client cannot change server timestamps');
select tests.expect_error($$select * from audit_log$$, 'permission denied', 'audit log is not readable');
select tests.expect_error($$select * from rate_limit_events$$, 'permission denied', 'rate limit table not readable');

-- Internal functions are not callable -------------------------------------------
select tests.expect_error(format($$select wb_calculate_scores(%L)$$, gen_random_uuid()), 'permission denied',
                          'internal scoring function not executable');
select tests.expect_error(format($$select wb_finish_game(%L)$$, gen_random_uuid()), 'permission denied',
                          'internal finish function not executable');
select tests.expect_error($$select maintain_rooms()$$, 'permission denied', 'maintenance is service-role only');
select tests.expect_error(format($$select wb_set_host(%L, %L, 'x')$$, tests.get('roomA'), tests.get('s1')),
                          'permission denied', 'internal host setter not executable');

-- Unauthorized host actions ------------------------------------------------------
:as_s2
select tests.expect_error(format($$select update_room_settings(%L, 'ms')$$, tests.get('roomA')), 'WB_NOT_HOST',
                          'non-host cannot change settings');
select tests.expect_error(format($$select kick_player(%L, %L)$$, tests.get('roomA'), tests.get('s1')), 'WB_NOT_HOST',
                          'non-host cannot kick');
select tests.expect_error(format($$select transfer_host(%L, %L)$$, tests.get('roomA'), tests.get('s2')), 'WB_NOT_HOST',
                          'non-host cannot take host');
:as_s1
select tests.expect_error(format($$select kick_player(%L, %L)$$, tests.get('roomA'), tests.get('s1')), 'WB_CANNOT_KICK_HOST',
                          'host cannot kick self');
select tests.expect_error(format($$select update_room_settings(%L, null, %L::uuid[])$$, tests.get('roomA'), array[gen_random_uuid()]::text),
                          'WB_INVALID_CATEGORY_SELECTION', 'unknown category rejected');
select tests.expect_error(format($$select update_room_settings(%L, null, null, 99)$$, tests.get('roomA')),
                          'WB_INVALID_ROUNDS', 'input validation on rounds');
select tests.expect_error($$select create_room('')$$, 'WB_INVALID_DISPLAY_NAME', 'empty display name rejected');
select tests.expect_error($$select create_room('x', 'fox', 'klingon')$$, 'WB_INVALID_LANGUAGE', 'invalid language rejected');

-- Unauthorized room access ----------------------------------------------------------
:as_s3
select tests.assert_eq((select count(*)::int from room_players), 0, 'non-member sees no room players');
select tests.assert_eq((select count(*)::int from games), 0, 'non-member sees no games');
select tests.expect_error(format($$select heartbeat(%L)$$, tests.get('roomA')), 'WB_NOT_ROOM_MEMBER',
                          'non-member heartbeat rejected');
select tests.expect_error(format($$select update_player_ready(%L, true)$$, tests.get('roomA')), 'WB_NOT_ROOM_MEMBER',
                          'non-member cannot ready');
select tests.assert_eq(join_room('ZZZZZZ', 'Guess') ->> 'error', 'ROOM_NOT_FOUND', 'unknown code rejected');
select tests.assert_eq(join_room('bad code!', 'Guess') ->> 'error', 'ROOM_NOT_FOUND', 'malformed code rejected');

-- Realtime private channel authorization -----------------------------------------
:as_s2
select tests.assert_true(wb_realtime_topic_member('room:' || tests.get('roomA')), 'member may join room topic');
select set_config('realtime.topic', 'room:' || tests.get('roomA'), false);
select tests.assert_true((select count(*) from realtime.messages) > 0, 'member receives room broadcasts');
select tests.expect_error(format($$insert into realtime.messages(topic, extension, event, payload) values (%L, 'broadcast', 'round_finished', '{}')$$,
                                 'room:' || tests.get('roomA')),
                          'row-level security', 'member cannot forge broadcast events');
insert into realtime.messages(topic, extension, event, payload) values ('room:' || tests.get('roomA'), 'presence', 'presence', '{}');
select tests.assert_true(true, 'member may publish presence');
:as_s3
select set_config('realtime.topic', 'room:' || tests.get('roomA'), false);
select tests.assert_eq((select count(*)::int from realtime.messages), 0, 'non-member receives nothing');
select tests.assert_true(not wb_realtime_topic_member('room:not-a-uuid'), 'malformed topic rejected');
select tests.expect_error(format($$insert into realtime.messages(topic, extension, event, payload) values (%L, 'presence', 'presence', '{}')$$,
                                 'room:' || tests.get('roomA')),
                          'row-level security', 'non-member cannot publish presence');

-- Custom categories -----------------------------------------------------------------
:as_s3
insert into categories(owner_id, name_en, name_ms, visibility) values (tests.uid('s3'), 'Superheroes', 'Adiwira', 'private');
select tests.set('catS3', (select id::text from categories where owner_id = tests.uid('s3')));
insert into category_words(category_id, language, word) values (tests.uid('catS3'), 'en', '  Spider-Man ');
select tests.assert_eq((select normalized from category_words where category_id = tests.uid('catS3')), 'spider man',
                       'custom word normalized server-side');
select tests.expect_error($$insert into categories(owner_id, name_en, name_ms, is_default) values (auth.uid(), 'X', 'X', true)$$,
                          'permission denied', 'cannot create default category');
select tests.expect_error(format($$insert into categories(owner_id, name_en, name_ms) values (%L, 'X', 'X')$$, tests.get('s4')),
                          'row-level security', 'cannot create category for someone else');
update categories set name_en = 'Hacked' where is_default;
select tests.assert_eq((select count(*)::int from categories where name_en = 'Hacked'), 0, 'default categories are immutable for users');
select tests.expect_error(format($$insert into category_words(category_id, language, word) values (%L, 'en', 'Hack')$$,
                                 (select id from categories where slug = 'countries')),
                          'row-level security', 'cannot add words to default category');
update categories set archived_at = now() where id = tests.uid('catS3');
select tests.assert_true((select archived_at is not null from categories where id = tests.uid('catS3')), 'owner can archive');
update categories set archived_at = null where id = tests.uid('catS3');
:as_s4
select tests.assert_eq((select count(*)::int from categories where id = tests.uid('catS3')), 0, 'private category hidden from others');
select tests.assert_eq((select count(*)::int from category_words where category_id = tests.uid('catS3')), 0,
                       'private words hidden from others');
select tests.expect_error(format($$select create_room('S4', 'fox', 'en', array[%L]::uuid[])$$, tests.get('catS3')),
                          'WB_INVALID_CATEGORY_SELECTION', 'cannot use another user''s private category');
:as_s3
select tests.set('roomC', create_room('S3', 'fox', 'en', array[tests.uid('catS3')]) ->> 'room_id');
select tests.assert_true(tests.get('roomC') is not null, 'owner can use private category in a room');

-- Rate limiting --------------------------------------------------------------------
:as_s4
select tests.expect_error($$select join_room('ZZZZZZ', 'Spam') from generate_series(1, 11)$$, 'WB_RATE_LIMITED',
                          'join attempts are rate limited');
:as_s4
select tests.expect_error($$select create_room('Spam') from generate_series(1, 6)$$, 'WB_RATE_LIMITED',
                          'room creation is rate limited');

-- Room code uniqueness ----------------------------------------------------------------
:as_admin
do $$ begin
  for i in 1..400 loop
    insert into game_rooms(code, host_id, category_ids) values (wb_random_room_code(), tests.uid('s5'),
      array[(select id from categories where slug = 'countries')])
    on conflict do nothing;
  end loop;
end $$;
select tests.assert_eq((select count(*) from game_rooms where status <> 'expired'),
                       (select count(distinct code) from game_rooms where status <> 'expired'),
                       'live room codes are unique');
select tests.expect_error(format($$insert into game_rooms(code, host_id, category_ids) values (%L, %L, array[%L]::uuid[])$$,
                                 tests.get('codeA'), tests.get('s5'), (select id from categories where slug = 'countries')),
                          'game_rooms_live_code_key', 'duplicate live code rejected by unique index');

-- Maintenance as service role -------------------------------------------------------
update game_rooms set last_activity_at = now() - interval '1 day' where host_id = tests.uid('s5');
reset role; set role service_role;
select tests.assert_true((maintain_rooms() ->> 'expired_rooms')::int >= 1, 'maintenance expires idle rooms');
reset role;
