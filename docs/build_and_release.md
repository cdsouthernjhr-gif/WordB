# Build and release

## Requirements

* Flutter 3.50.x / Dart 3.14.x (this project uses `material_ui`, the
  standalone Material package of current Flutter).
* Android SDK (platform 36, build-tools 36.0.0, NDK 28.2.13676358; Gradle
  installs CMake itself) and a JDK 17 or 21. A release build without
  Supabase settings has been built successfully with JDK 21.
* Supabase CLI (for migrations, seed and Edge Functions).

## 1. Backend

```bash
supabase link --project-ref <your-project-ref>
supabase db push                                   # migrations
psql "<connection string>" -f supabase/seed.sql   # categories, words, settings (idempotent)
supabase functions deploy room-maintenance
supabase secrets set MAINTENANCE_SECRET=<random string>
```

In the dashboard:

* Authentication → enable **Anonymous sign-ins** (guest multiplayer) and email sign-in.
* Authentication → URL configuration → add the redirect URL
  `com.wordbattle.word_battle://login-callback`.
* Realtime → keep "allow public access" **off** (the app uses private channels).
* Schedule the maintenance function every minute (Cron / `pg_cron` + `pg_net`,
  or any external scheduler) with `Authorization: Bearer <MAINTENANCE_SECRET>`.

## 2. Generated sources

```bash
flutter pub get
dart run tool/build_vocab.dart           # only after editing tool/vocab or tool/config
python3 tool/l10n_source.py && flutter gen-l10n   # only after editing strings
dart run build_runner build -d           # only after editing the Drift schema
```

## 3. Verify

```bash
dart format -l 120 lib test tool
flutter analyze
flutter test
PGHOST=... PGPORT=... PGUSER=postgres supabase/tests/run_tests.sh
```

## 4. APK

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://<ref>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon / publishable key>
# output: build/app/outputs/flutter-apk/app-release.apk
```

Use `flutter build appbundle` for Google Play. Without the two `--dart-define`
values the app still builds and single player works; multiplayer shows
"server not configured".

### Signing

Create a keystore once and keep it outside the repository:

```bash
keytool -genkey -v -keystore ~/wordbattle-release.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias wordbattle
```

`android/key.properties` (git-ignored):

```
storeFile=/home/you/wordbattle-release.jks
storePassword=...
keyAlias=wordbattle
keyPassword=...
```

Without this file, release builds are signed with the debug key and must not be published.

## Release checklist

- [ ] `flutter analyze` clean, `flutter test` green, database suite green
- [ ] Migrations applied to the production project; seed run; dictionary version correct
- [ ] Anonymous sign-ins enabled; redirect URL added; Realtime public access off
- [ ] `room-maintenance` deployed, `MAINTENANCE_SECRET` set, schedule active
- [ ] Supabase security and performance advisors show no errors
- [ ] APK built with the **anon** key (the app refuses a service-role key)
- [ ] Release keystore configured; version bumped in `pubspec.yaml`
- [ ] Manual test on two or more real devices: create/join, 10-player cap, rounds,
      disputes, host leave and failover, reconnect after airplane mode, app backgrounding
- [ ] Single player offline (airplane mode): all modes, resume after force-close, sync after reconnect
- [ ] English and Bahasa Melayu checked on a small and a large screen
- [ ] Privacy policy / store listing mention accounts, anonymous play and stored data
