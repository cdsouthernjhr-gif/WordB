# Development progress — Word Battle v1.1

Last updated: 2026-12-06. Branch: `ccr-182987ba-vh8f7p`.

## Verification status

| Check | Result |
|-------|--------|
| `flutter analyze` | no issues |
| `flutter test` | 129 tests passing |
| Database suite (Postgres 16 + Supabase shim) | 186 SQL assertions + concurrency script passing |
| Client ↔ server normalization parity | 25 shared fixture cases pass on both sides |
| Release APK build | built (single-player test build, no backend config, debug-signed, 66 MB, minSdk 24 / targetSdk 36); not yet installed on a device |
| Live Supabase project | **not deployed** — migrations, Auth, PostgREST and Realtime were not exercised against a hosted project |
| Edge Function `room-maintenance` | **not run** — no Deno in the container; the SQL it calls (`maintain_rooms`) is tested |
| Real devices | **not tested** |

## Phases

### Phase 1 — Audit and plan ✅
`docs/audit_and_plan.md`.

### Phase 2 — Backend ✅ (verified locally)
* 17 tables (+ `audit_log`, `rate_limit_events`), RLS on all, column-level grants.
* Room, gameplay, dispute, leaderboard, sync and maintenance RPCs; realtime authorization.
* Tests: multiplayer rules (70), security (54), single-player sync (12),
  normalization parity (50), concurrency (15 simultaneous joins, 2 × 10 simultaneous submits).

### Phase 3 — Core engines ✅ (verified)
Normalization, weighted letter engine, validation pipeline, scoring, tamper-resistant timer,
single-player engine. Unit tests in `test/unit` and `test/single_player`.

### Phase 4 — App foundation ✅
Theme (light/dark), EN/BM localization (337 keys), router, bootstrap with
service-key guard, settings, auth (email, anonymous guest, in-place guest upgrade).

### Phase 5 — Single player ✅ (verified with widget tests)
Setup, game (pause policy, lifecycle checkpoints, resume after the app is killed),
results, history with filters, personal best, local persistence, upload queue,
guest-session linking. `test/widget/single_player_flow_test.dart` plays a full game.

### Phase 6 — Multiplayer client ✅ (verified against captured server data, not a live server)
RPC repository, `RoomState` model, `RoomController` (private realtime channel,
presence, heartbeat, server clock offset, polling fallback, automatic
close/advance), hub, create, join, lobby, round, results with disputes and host
review, final results, room settings, room leaderboard.
`RoomState` parsing and the room screen are tested against snapshots produced by
the real `get_room_state` RPC (`tool/capture_room_states.sh`).

### Phase 7 — Remaining screens and docs ✅
Custom categories (server-backed when signed in, local-only otherwise),
statistics, global leaderboards, game history; smoke test renders every route
offline in EN and BM. Docs: architecture, database, api, game_rules,
offline_sync, security, build_and_release (APK + checklist), README.

## Known gaps and decisions

* **Live integration not yet run.** The Supabase free plan's two active
  projects are in use; options are pausing one or self-hosting. The next step is to set up a Supabase
  project, apply the migrations and seed, build the APK, and run the release
  checklist on two or more devices. Realtime private-channel behaviour and
  anonymous-to-email upgrade are the most important things to confirm there.
* Single-player selection steps (language, categories, letter mode, duration,
  difficulty) are sections of one setup screen, not separate screens. Answer
  review and disputes are part of the round-results screen.
* Categories created while signed out stay on the device; they are not uploaded
  later automatically and are not offered in multiplayer rooms.
* Sound effects use system click and haptics; there are no custom audio assets.
* Single-player scores are computed on the device. The server re-checks words
  and arithmetic but cannot verify timing; results are labelled accordingly.
