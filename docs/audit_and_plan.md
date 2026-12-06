# Word Battle v1.1 — Repository Audit, Environment Audit and Development Plan

Date: 2026-12-06

## 1. Repository audit

| Item | Finding |
|---|---|
| Git state | Empty repository: no commits and no files, on branch `ccr-182987ba-vh8f7p`. |
| Existing code | None. No working files existed, so nothing was overwritten. |
| Existing Supabase config | None in the repository. The connected Supabase account has two unrelated projects (`familysync`, `Library`). **Word Battle was not applied to either one.** It needs a dedicated project (see README). |
| Existing dependencies | None. |

The project was scaffolded with `flutter create --platforms android --org com.wordbattle --project-name word_battle`.

## 2. Environment audit

| Tool | Status |
|---|---|
| Flutter | Not preinstalled. Installed **Flutter 3.50.2 stable** (Dart **3.14.2**) from the official release bucket. |
| Material | In this Flutter release Material is a separate package (`material_ui`). App code imports `package:material_ui/material_ui.dart`. |
| Java | OpenJDK 21. |
| Android SDK | **Not installed, and it cannot be installed here:** `dl.google.com` is blocked by the sandbox network policy. **APKs cannot be built in this environment.** `flutter analyze` and `flutter test` run normally. APK build steps are documented in `docs/build_and_release.md` for a developer machine. |
| Supabase CLI / Deno | Not installed. GitHub release downloads and `deno.land` are blocked. Edge Functions are written in TypeScript but cannot be executed here. |
| PostgreSQL | **PostgreSQL 16 server available locally.** All migrations, RLS policies and RPC functions are tested against a real Postgres. A small shim emulates the Supabase `auth` and `realtime` schemas and the `anon`/`authenticated`/`service_role` roles (`supabase/tests/`). |
| SQLite | System `libsqlite3` available. Host-side Drift tests use it through the `sqlite3` package hook user-define `source: {linux: system}`. Android builds keep the default bundled SQLite. |

## 3. Proposed architecture

Feature-first Flutter app with a clean split between layers:

```
lib/
  app/        app widget, router, theme, localization wiring, bootstrap
  core/       pure-Dart domain shared by both modes: text normalization,
              letter engine, validation engine, game clock, result types
  features/<feature>/{data,domain,presentation}
  services/   supabase client, connectivity, local database (Drift), sync
  shared/     reusable widgets (letter tile, countdown, result cards)
```

Key decisions:

1. **Server-authoritative multiplayer in PostgreSQL.** Every privileged operation (`create_room`, `join_room`, `submit_answer`, `close_round`, `calculate_scores`, `resolve_dispute`, and the rest) is a `SECURITY DEFINER` PL/pgSQL RPC. It checks `auth.uid()`, room membership, host rights, game state and server deadlines inside one transaction, with row locks. Clients have **no** insert/update/delete rights on game tables.
2. **Realtime is a notification channel, not the record.** RPCs persist state first, then call `realtime.send()` on the private topic `room:<room_id>`. RLS on `realtime.messages` allows only room members to receive. Clients may write only Presence, not Broadcast, so they cannot spoof game events. Whenever a client receives an event, reconnects or resumes, it re-reads `get_room_state()`.
3. **Server clock.** Rounds store `starts_at`/`ends_at` (server `now()`). Clients estimate their clock offset with `get_server_time()` and render the countdown against the server deadline. Late answers are rejected by the server.
4. **Round closing needs no cron.** Any member may call `close_round` once the deadline has passed. It is idempotent and locks the round row. An optional `room-maintenance` Edge Function / pg_cron job closes stale rounds and expires idle rooms.
5. **Frozen eligibility.** `game_rounds.eligible_player_ids` and `eligible_player_count` are written when a round starts. Scoring always uses the frozen count.
6. **Single player is fully local.** It has a pure-Dart engine, a Drift SQLite database, and a vocabulary bundled as an asset and imported on first launch, so it works offline out of the box. Newer dictionary versions can be pulled from Supabase.
7. **One vocabulary source.** Word lists live in `tool/vocab/<lang>/<category>.txt`. `tool/build_vocab.dart` generates both the app asset (`assets/dictionaries/vocabulary.json`) and `supabase/seed.sql`, so client and server validate against identical data.
8. **Honest result labels.** Uploaded single-player sessions are stored with `verification = 'local_unverified'` or `'server_rechecked'`. The server re-checks the words against its vocabulary. Timing cannot be verified and is never claimed to be.

## 4. Database migration plan

| Migration | Contents |
|---|---|
| `0001_core_schema.sql` | Extensions, enums, the 17 required tables (+ `audit_log`, `rate_limit_events`), constraints, indexes, `updated_at` triggers. |
| `0002_functions_helpers.sql` | Normalization (`wb_normalize`), membership helpers, rate limiter, letter picker, answer validator, realtime emit helper. |
| `0003_rpc_rooms.sql` | create/join/leave room, ready, settings, heartbeat, host transfer/claim, room state. |
| `0004_rpc_gameplay.sql` | start_game, start_round, submit_answer, close_round, calculate_scores, next_round, finish_game, statistics. |
| `0005_rpc_disputes_leaderboard.sql` | raise/resolve dispute with transactional rescoring; leaderboards; single-player sync; maintenance. |
| `0006_rls_policies.sql` | RLS on every table, realtime.messages policies, grants and revokes. |
| `seed.sql` (generated) | Default categories, words, aliases, letter profiles, game settings, dictionary version. |

## 5. Dependencies (resolved against Flutter 3.50.2 / Dart 3.14.2)

Runtime: `material_ui`, `flutter_riverpod 3.x`, `go_router 18.x`, `supabase_flutter 2.18`, `drift 2.35` + `drift_flutter`, `shared_preferences`, `connectivity_plus`, `uuid`, `intl`, `flutter_localizations`, `share_plus`, `path_provider`, `crypto`.
Dev: `drift_dev`, `build_runner`, `mocktail`, `flutter_lints`.

## 6. Development phases

1. Foundation: architecture, theme, localization (EN/BM), router, Supabase bootstrap, authentication, migrations.
2. Game mode selection and the complete Single Player mode (offline DB, dictionaries, timer, validation, scoring, history, personal best).
3. Multiplayer rooms, codes, lobby, presence and host management.
4. Multiplayer engine: synchronized rounds, submission, validation, duplicate grouping, scoring.
5. Disputes, leaderboards, profile, statistics, history.
6. Offline sync, security audit, tests, release documentation.

## 7. Risks and technical decisions

| Risk | Mitigation |
|---|---|
| No Android SDK in this sandbox, so the APK cannot be built or run on a device here | Code is analyzed and unit/widget-tested. Build steps are documented. **On-device testing remains an open item.** |
| Edge Functions cannot be executed here (no Deno) | Gameplay logic lives in tested SQL RPCs. The single Edge Function is a thin wrapper around a tested RPC. |
| Category membership cannot be proven by a generic dictionary | Curated per-category lists with aliases. Unknown words are `unknown_pending_review`: disputable in multiplayer, and in single player either rejected (strict) or labelled provisional (practice). |
| Vocabulary coverage is finite | Versioned dictionary tables, user custom categories, and a dispute flow. The lists are a starting set and need ongoing curation. |
| Clock manipulation in single player | Elapsed time = max(monotonic stopwatch, wall-clock delta, last checkpoint). Moving the clock backwards never adds time. Offline results are labelled unverified. |
| Android `CLOCK_MONOTONIC` pauses in deep sleep | Same max() rule: the wall clock covers the time asleep. |
| Concurrent joins exceeding capacity | `join_room` takes `SELECT … FOR UPDATE` on the room row before counting. Tested with 11 joins. |
