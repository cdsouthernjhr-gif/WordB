-- Server normalization must match the Dart client (same fixture file).
\set ON_ERROR_STOP 1
\set QUIET 1
\set cases `cat test/fixtures/normalization_cases.json`
select tests.assert_eq(wb_match_key(c ->> 0), c ->> 1, format('match key of %s', c ->> 0))
  from jsonb_array_elements(:'cases'::jsonb) c;
select tests.assert_eq(wb_normalize(c ->> 0), c ->> 2, format('normalized form of %s', c ->> 0))
  from jsonb_array_elements(:'cases'::jsonb) c;
