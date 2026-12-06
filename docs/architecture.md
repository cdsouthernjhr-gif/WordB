# Architecture

Word Battle is an Android Flutter app with a Supabase backend. Single player is
fully offline. Multiplayer is server-authoritative: the database decides
timing, validity and scores, and clients only display results.

## Layers

```
lib/
  app/            bootstrap wiring: providers, settings, theme, router, MaterialApp
  core/           pure Dart, no Flutter: shared by both game modes and mirrored in SQL
    text/         normalizeWord / matchKey (identical rules in SQL wb_normalize / wb_match_key)
    letters/      weighted, configurable letter picker (profiles from assets/config)
    vocabulary/   WordCategory, VocabularyIndex (lookup by match key, aliases → canonical)
    validation/   WordValidator: valid | invalid_letter | invalid_category | duplicate |
                  unknown_pending_review | empty | malformed
    scoring/      single-player scoring; reference mirror of the multiplayer rule
    time/         GameTimer (monotonic + wall clock, pause policy)
  features/
    authentication/  Supabase Auth (email + anonymous guest), profile
    home/            splash, onboarding, home, mode select, settings, profile
    single_player/   engine (domain), Drift persistence (data), screens (presentation)
    multiplayer/     RPC repository, RoomState model, realtime RoomController, screens
    categories/      custom categories (server-backed or local-only)
    dictionary/      bundled + server dictionary install / update
    statistics/      statistics, global leaderboard, game history
  services/
    database/     Drift SQLite schema (local categories, words, sessions, answers, sync queue)
    sync/         SyncService (queue + backoff) and SyncCoordinator (when to run)
    supabase/     build-time configuration (dart-define), service-key guard
  shared/widgets/ common widgets, error mapping, feedback
  l10n/           generated from tool/l10n_source.py (EN + BM, 337 keys)
```

State management is Riverpod 3 (`Provider`, `FutureProvider`, `Notifier`,
`NotifierProvider.family` for rooms). Navigation is go_router (`lib/app/router.dart`).

## Single source of truth for words

`tool/vocab/*.txt` (18 categories, 3,867 entries) is compiled by
`dart run tool/build_vocab.dart` into:

* `assets/dictionaries/vocabulary.json` — bundled into the APK, installed into SQLite on first run;
* `assets/config/letter_profiles.json` — letter weights per language and difficulty;
* `supabase/seed.sql` — the same categories and words for the server.

Category ids are deterministic UUID v5 values (`wordbattle:category:<slug>`),
so the client and server agree on ids without a round trip.
`test/fixtures/normalization_cases.json` is checked by both the Dart tests and
`supabase/tests/50_normalization_parity_test.sql`, so both sides normalize answers the same way.

## Single player flow

1. Setup screen → `SinglePlayerConfig` (validated).
2. `SinglePlayerEngine` validates every submission locally against the SQLite vocabulary.
3. `SessionRepository` writes the session when it starts, checkpoints after every
   answer and every 5 s, and on backgrounding. A game interrupted by the app being
   killed can be resumed (time keeps counting) or finalized.
4. On completion, signed-in sessions are queued; `SyncCoordinator` uploads them
   when online. Results stay "locally recorded" until the server re-checks them.

## Multiplayer flow

1. `create_room` / `join_room` RPC → room id.
2. `RoomController` (one per open room):
   * subscribes to the private Realtime channel `room:<id>` (server broadcasts + presence);
   * re-reads `get_room_state` after every event (debounced), on reconnect and on app resume;
   * sends `heartbeat` every 10 s (the server uses it for eligibility and host failover);
   * syncs a server clock offset (`get_server_time`, request midpoint) for countdowns;
   * calls `close_round` once the server deadline passes and `next_round` after the
     auto-advance delay. Any member may do this; the server checks the clock, so
     duplicate calls are harmless.
   * polls when Realtime is disconnected, so a game still progresses.
3. Screens render `RoomState.phase`: lobby → round → results → finished.

Clients never write game tables; RLS denies it. Every action is a
`SECURITY DEFINER` RPC that validates membership, host rights, deadlines and rate limits.
