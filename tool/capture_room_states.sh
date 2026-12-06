#!/usr/bin/env bash
# Regenerates test/fixtures/room_states.json from a disposable local database
# so the Dart RoomState parser is tested against real server output.
set -euo pipefail
cd "$(dirname "$0")/.."
DB=wb_fixture_$$
trap 'dropdb --if-exists "$DB" >/dev/null 2>&1 || true' EXIT
createdb "$DB"
psql -q -v ON_ERROR_STOP=1 -d "$DB" -f supabase/tests/00_supabase_shim.sql >/dev/null
for f in supabase/migrations/*.sql; do psql -q -v ON_ERROR_STOP=1 -d "$DB" -f "$f" >/dev/null; done
psql -q -v ON_ERROR_STOP=1 -d "$DB" -f supabase/seed.sql >/dev/null
psql -q -v ON_ERROR_STOP=1 -d "$DB" -f supabase/tests/01_test_helpers.sql >/dev/null
psql -X -q -v ON_ERROR_STOP=1 -d "$DB" -f supabase/tests/fixtures_room_states.sql | grep -v '^$' > test/fixtures/room_states.json
echo "wrote test/fixtures/room_states.json"
