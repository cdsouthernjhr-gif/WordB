# Word Battle

A word game for Android in English and Bahasa Melayu. Players are given a
letter and a category and race to name matching words.

* **Multiplayer**: private rooms of up to 10 players, 30-second rounds timed by
  the server, server-side scoring (unique answer = number of players, shared
  answer = 1 point each), disputes with host review, host failover and reconnection.
* **Single player**: fully offline, four category modes, three letter modes,
  six durations or custom, three difficulties, strict and practice validation,
  history, personal best, optional upload when signed in.

Built with Flutter, Riverpod, go_router, Drift (SQLite) and Supabase
(Auth, Postgres RPC, Realtime, Edge Functions).

## Quick start

```bash
flutter pub get
flutter run                     # offline: single player only
flutter run --dart-define=SUPABASE_URL=https://<ref>.supabase.co \
            --dart-define=SUPABASE_ANON_KEY=<anon key>
```

## Tests

```bash
flutter analyze && flutter test        # 129 Dart tests (unit, engine, widget, multiplayer client)
PGHOST=... PGPORT=... PGUSER=postgres supabase/tests/run_tests.sh   # 186 SQL assertions + concurrency
```

## Documentation

| Document | Content |
|----------|---------|
| [docs/architecture.md](docs/architecture.md) | layers, data flow, realtime room controller |
| [docs/database.md](docs/database.md) | tables, RLS, settings, migrations |
| [docs/api.md](docs/api.md) | RPCs, errors, realtime events, Edge Function |
| [docs/game_rules.md](docs/game_rules.md) | validation, scoring, disputes, single-player modes |
| [docs/offline_sync.md](docs/offline_sync.md) | local storage, dictionary updates, upload queue |
| [docs/security.md](docs/security.md) | keys, RLS, rate limits, honest score labels |
| [docs/build_and_release.md](docs/build_and_release.md) | backend setup, APK build, signing, release checklist |
| [docs/audit_and_plan.md](docs/audit_and_plan.md) | initial audit and development plan |
| [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md) | what is done, verified and still open |

## Editing words and strings

Vocabulary lives in `tool/vocab/*.txt` and is compiled to the app asset and the
server seed with `dart run tool/build_vocab.dart`. UI strings live in
`tool/l10n_source.py`.
