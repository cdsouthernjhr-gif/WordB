# Security

## Keys

* The app ships only the **anon / publishable key**, injected at build time with
  `--dart-define`. Nothing is hard-coded.
* `main.dart` refuses to start if the configured key is a service-role key
  (JWT role `service_role` or `sb_secret_` prefix).
* The service role key is used only by the `room-maintenance` Edge Function,
  from that function's server-side environment. It is never in the repository or the APK.
* `.env*`, `android/key.properties`, `*.jks` and `*.keystore` are git-ignored.

## Database

* RLS is enabled on all tables. Privileges are revoked from `anon` and
  `authenticated` and granted back column by column where needed.
* Clients cannot insert or update rooms, games, rounds, answers, scores,
  disputes, statistics or history. All of that happens in `SECURITY DEFINER`
  RPCs with a fixed `search_path`.
* Each RPC checks authentication, room membership, host rights, room/round
  state and the server clock.
* Answers of other players are invisible until the round is closed.
* Rate limits: room creation 5/min, join attempts (including wrong codes),
  disputes 10/min and 3 per round. Room codes use a 32-character alphabet
  without ambiguous characters.
* Concurrency: room capacity is checked under a row lock; rounds close and score
  exactly once (tested with 15 simultaneous joins and 10 simultaneous submits).
* Host actions, disputes, reviews and rescoring are written to `audit_log`.

## Realtime

* Private channels only. RLS on `realtime.messages` lets members receive room
  broadcasts and write their own presence. Clients cannot broadcast events.
* Event payloads are hints; the client always re-reads `get_room_state`.

## Single player integrity

Single-player games run on the device and can be modified by a determined user.
The server re-validates uploaded words and recomputes scores, and only
server-verified scores appear on the global single-player leaderboard. The app
labels every result (`local_unverified`, `server_rechecked`, `server_mismatch`)
and never calls a local result tamper-proof.

## Tests

`supabase/tests/20_security_test.sql` (54 assertions) covers: anonymous access,
direct table writes, hidden answers, foreign room access, host-only actions,
kicked players, rate limits, realtime authorization and function grants.
