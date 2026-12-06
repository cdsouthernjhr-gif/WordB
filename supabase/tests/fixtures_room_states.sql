-- Captures real get_room_state snapshots for the Dart client parser tests
-- (test/fixtures/room_states.json). Run via tool/capture_room_states.sh.
\set ON_ERROR_STOP 1
\set QUIET 1
set client_min_messages = warning;
\o /dev/null
create temp table snaps(name text primary key, body jsonb);
grant all on snaps to authenticated;

select tests.set('h', tests.create_user('Hana')::text), tests.set('a', tests.create_user('Amir')::text),
       tests.set('b', tests.create_user('Bella')::text);
select tests.set('countries', (select id::text from categories where slug = 'countries'));

\set as_h 'reset role; select tests.login(tests.uid(''h'')); set role authenticated;'
\set as_a 'reset role; select tests.login(tests.uid(''a'')); set role authenticated;'
\set as_b 'reset role; select tests.login(tests.uid(''b'')); set role authenticated;'
\set as_admin 'reset role; select tests.login(null);'

:as_h
select tests.set('room', create_room('Hana', 'fox', 'en', array[tests.uid('countries')], 2, 30, 10) ->> 'room_id');
:as_admin
select tests.set('code', (select code from game_rooms where id = tests.uid('room')));
:as_a
select join_room(tests.get('code'), 'Amir', 'owl');
:as_b
select join_room(tests.get('code'), 'Bella', 'cat');
select update_player_ready(tests.uid('room'), true);
insert into snaps values ('lobby', get_room_state(tests.uid('room')));
:as_a
select update_player_ready(tests.uid('room'), true);
:as_h
select start_game(tests.uid('room'));
-- Force a known letter so answers are deterministic.
:as_admin
update game_rounds set letter = 'M' where room_id = tests.uid('room');
:as_h
select submit_answer((get_room_state(tests.uid('room')) -> 'round' ->> 'round_id')::uuid, 'Malaysia', gen_random_uuid());
insert into snaps values ('round_active', get_room_state(tests.uid('room')));
:as_a
select submit_answer((get_room_state(tests.uid('room')) -> 'round' ->> 'round_id')::uuid, 'Mexico', gen_random_uuid());
:as_b
select submit_answer((get_room_state(tests.uid('room')) -> 'round' ->> 'round_id')::uuid, 'Mexico', gen_random_uuid());
insert into snaps values ('round_results', get_room_state(tests.uid('room')));
:as_h
select next_round((get_room_state(tests.uid('room')) -> 'game' ->> 'id')::uuid, 1);
select finish_game((get_room_state(tests.uid('room')) -> 'game' ->> 'id')::uuid);
insert into snaps values ('finished', get_room_state(tests.uid('room')));
:as_admin
\o
\t on
\pset format unaligned
select jsonb_pretty(jsonb_object_agg(name, body)) from snaps;
