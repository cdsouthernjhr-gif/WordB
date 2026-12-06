-- Single-player session upload: idempotency, server re-check labels, ownership.
\set ON_ERROR_STOP 1
\set QUIET 1

select tests.set('p' || i, tests.create_user('Solo' || i)::text) from generate_series(1, 2) i;
select tests.set('fruits', (select id::text from categories where slug = 'fruits'));
\set as_p1 'reset role; select tests.login(tests.uid(''p1'')); set role authenticated;'
\set as_p2 'reset role; select tests.login(tests.uid(''p2'')); set role authenticated;'

create or replace function tests.sp_payload(p_id uuid, p_final integer, p_words text[], p_policy text default 'strict',
                                            p_provisional integer default 0)
returns jsonb language sql as $$
  select jsonb_build_object(
    'id', p_id, 'language', 'en', 'category_mode', 'single',
    'category_ids', jsonb_build_array(tests.get('fruits')), 'letter_mode', 'fixed',
    'duration_seconds', 60, 'difficulty', 'normal', 'validation_policy', p_policy,
    'starting_letters', jsonb_build_array('M'), 'accepted_count', cardinality(p_words) - p_provisional,
    'provisional_count', p_provisional, 'invalid_count', 1, 'duplicate_count', 0,
    'base_points', cardinality(p_words) * 10, 'multiplier', 1.25, 'final_score', p_final,
    'started_at', now() - interval '61 seconds', 'completed_at', now(), 'client_app_version', '1.1.0',
    'answers', (select jsonb_agg(jsonb_build_object('id', gen_random_uuid(), 'raw_answer', w, 'normalized', lower(w),
                 'letter', 'M', 'category_id', tests.get('fruits'),
                 'status', case when w = 'Mxyz' then 'provisional' else 'valid' end,
                 'points', 10, 'submitted_offset_ms', 1000)) from unnest(p_words) w)
             || jsonb_build_array(jsonb_build_object('id', gen_random_uuid(), 'raw_answer', 'Banana', 'normalized', 'banana',
                 'letter', 'M', 'category_id', tests.get('fruits'), 'status', 'invalid_letter',
                 'rejection_reason', 'invalid_letter', 'points', 0, 'submitted_offset_ms', 2000)))
$$;
grant execute on function tests.sp_payload(uuid, integer, text[], text, integer) to authenticated;

:as_p1
select tests.set('sess1', gen_random_uuid()::text);
-- 3 words * 10 * 1.25 = 37.5 -> 38
select tests.assert_eq(sync_single_player_session(tests.sp_payload(tests.uid('sess1'), 38, array['Mango', 'Melon', 'Mangosteen'])) ->> 'verification',
                       'server_rechecked', 'honest session is server re-checked');
select tests.assert_eq((sync_single_player_session(tests.sp_payload(tests.uid('sess1'), 38, array['Mango'])) ->> 'already_synced')::boolean,
                       true, 'repeat upload is idempotent');
select tests.assert_eq((select count(*)::int from single_player_sessions), 1, 'no duplicate session rows');
select tests.assert_eq((select count(*)::int from single_player_answers where session_id = tests.uid('sess1')), 4,
                       'answers stored once');

select tests.assert_eq(sync_single_player_session(tests.sp_payload(gen_random_uuid(), 500, array['Mango', 'Melon'])) ->> 'verification',
                       'server_mismatch', 'inflated local score is flagged');
select tests.assert_eq(sync_single_player_session(tests.sp_payload(gen_random_uuid(), 25, array['Mango', 'Mxyz'], 'practice', 1)) ->> 'verification',
                       'local_unverified', 'practice provisional words stay unverified');
select tests.assert_eq((select sp_sessions from player_statistics where user_id = auth.uid()), 3, 'statistics include sessions');
select tests.assert_eq((select sp_best_verified_score from player_statistics where user_id = auth.uid()), 38,
                       'verified best ignores mismatched/unverified sessions');

:as_p2
select tests.expect_error(format($$select sync_single_player_session(tests.sp_payload(%L, 38, array['Mango']))$$, tests.get('sess1')),
                          'WB_SESSION_CONFLICT', 'cannot overwrite another user''s session id');
select tests.assert_eq((select count(*)::int from single_player_sessions), 0, 'RLS: other users'' sessions hidden');
select tests.expect_error($$select sync_single_player_session('{"id": null}'::jsonb)$$, 'WB_MISSING_SESSION_ID',
                          'session id required');
select tests.expect_error(format($$select sync_single_player_session(jsonb_set(tests.sp_payload(gen_random_uuid(), 10, array['Mango']), '{duration_seconds}', '99999'))$$),
                          'sps_duration', 'session duration validated');
reset role;
