# Offline play and sync

## Local storage (Drift / SQLite)

| Table | Content |
|-------|---------|
| `local_categories`, `local_words` | installed dictionary (bundled or server) + custom categories |
| `dictionary_meta` | installed version, checksum, source |
| `sp_sessions`, `sp_answers` | every single-player session and answer |
| `sync_queue` | one row per session waiting for upload |

Settings (theme, language, sound, pause, guest id, name, avatar) live in SharedPreferences.

## Dictionary

* First launch installs `assets/dictionaries/vocabulary.json` (version + checksum).
* When online, the app compares the server's current `dictionary_versions` row
  and downloads newer default categories in pages of 1,000 words.
  Custom categories are never touched by updates.
* Settings → Dictionary shows the installed version and can check for updates.

## Session lifecycle

1. **start**: the session row is written immediately (crash recovery).
2. **checkpoint**: after every answer, every 5 s and when the app goes to the background.
3. **interrupted** (app killed): on the next visit to single player the app offers
   to resume while time remains (wall-clock time kept running) or finalizes the
   session with the answers saved so far.
4. **complete**: guests' sessions stay `local_only`. Signed-in sessions are marked
   `pending` and queued.

## Upload

* `SyncCoordinator` runs on start, every 2 minutes, when connectivity returns
  and when the signed-in user changes.
* The queue holds one row per session (unique), so a session is never queued twice.
* `sync_single_player_session` is idempotent on the client-generated session
  UUID, so a retry after a lost response cannot create duplicates.
* Failures back off exponentially: 30 s, 1 min, 2 min … capped at 1 h.
* Sessions belonging to another account on the same device are skipped.
* After upload, the server's verification label and score are stored locally.

## Guests

* Offline guests play without an account; results are stored on the device.
* Multiplayer guests use Supabase anonymous auth. Registering from a guest
  account upgrades it in place (same user id, history kept).
* After signing in, the app offers to link this device's guest sessions to the
  account; linked sessions are uploaded and labelled like any other local result.
