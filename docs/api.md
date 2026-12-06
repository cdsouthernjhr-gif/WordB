# API (Supabase RPCs and Realtime)

All RPCs are `SECURITY DEFINER` functions with `search_path = public, pg_temp`.
`EXECUTE` is revoked from `public` and `anon` and granted to `authenticated`
only for the functions below. Errors are raised as `WB_<CODE>` (SQLSTATE
`P0001`); the client maps them to localized messages (`friendlyError`).

## Rooms

| RPC | Who | Returns / notes |
|-----|-----|-----------------|
| `get_server_time()` | any user | `timestamptz`, used for the client clock offset |
| `create_room(p_display_name, p_avatar, p_language, p_category_ids, p_total_rounds, p_round_duration_seconds, p_max_players)` | any user | `{room_id, code}`; 5/min rate limit; rounds 1–20, duration 10–120 s, players 2–10; `null` categories = all defaults |
| `join_room(p_code, p_display_name, p_avatar)` | any user | `{room_id, code, reconnected}` or `{error: "ROOM_NOT_FOUND"}` (returned, not raised, so code-guessing stays rate limited); `WB_ROOM_FULL` for the 11th player; row-locked capacity check; re-join = reconnect |
| `leave_room(p_room_id)` | member | host leaving transfers host; last player leaving expires the room |
| `heartbeat(p_room_id)` | member | updates `last_seen_at`; replaces a host silent for `host_timeout_seconds` |
| `transfer_host(p_room_id, p_new_host_id)` | host | |
| `kick_player(p_room_id, p_user_id)` | host | kicked players cannot rejoin (`WB_KICKED_FROM_ROOM`) |
| `update_player_ready(p_room_id, p_ready)` | member | |
| `update_room_settings(p_room_id, p_language, p_category_ids, p_total_rounds, p_round_duration_seconds)` | host, lobby | |
| `get_room_state(p_room_id)` | current or former member | authoritative snapshot: room, players, game, round, `my_answer`, leaderboard, disputes. Other players' answers only once the round is closed |

## Gameplay

| RPC | Who | Notes |
|-----|-----|-------|
| `start_game(p_room_id)` | host | ≥ `min_players`, everyone ready; starts round 1; idempotent while playing |
| `start_round(p_game_id, p_round_number)` | host | explicit alias; normally `next_round` is used |
| `submit_answer(p_round_id, p_answer, p_client_request_id)` | eligible player | one answer per round; idempotent per request id; `WB_LATE_SUBMISSION` after `ends_at + grace`, `WB_ALREADY_ANSWERED`, `WB_NOT_ELIGIBLE`; auto-closes the round when every eligible player has answered |
| `validate_answer(p_round_id, p_answer)` | member | preview only, stores nothing |
| `close_round(p_round_id)` | member | only after the deadline (or all answered); scores exactly once |
| `calculate_scores(p_round_id)` | host | idempotent rescoring of a closed round |
| `next_round(p_game_id, p_expected_round)` | host any time; any member after `auto_advance_seconds` | `WB_DISPUTES_PENDING` while disputes are open (until the dispute deadline); last round → finishes the game |
| `finish_game(p_game_id)` | host | ends early; writes history and statistics |
| `sync_player_statistics()` | user | recomputes own `player_statistics` |

## Disputes and review

| RPC | Who | Notes |
|-----|-----|-------|
| `raise_dispute(p_answer_id, p_reason)` | member | inside the dispute window; max 3 per round per player; one per answer per player; 10/min |
| `resolve_dispute(p_dispute_id, p_accept, p_note)` | host | applies to every answer with the same canonical word, rescoring the round in one transaction; audited |
| `review_answer(p_answer_id, p_accept)` | host | only `unknown_pending_review` answers |

## Leaderboards and sync

| RPC | Notes |
|-----|-------|
| `get_leaderboard(p_scope, p_id, p_limit)` | `game` / `room` (members) / `global_mp` / `global_sp` (server-verified scores only) |
| `sync_single_player_session(p_session jsonb)` | idempotent on the session UUID; server re-validates every accepted word and recomputes the score; returns `verification` and `server_final_score` |
| `maintain_rooms()` | `service_role` only, called by the `room-maintenance` Edge Function: expires idle rooms, closes overdue rounds |

## Realtime

Private channel per room: topic `room:<room_id>`. RLS on `realtime.messages`
allows members to **receive** broadcasts and to **write presence only**;
clients cannot broadcast. The server emits with `realtime.send` (`wb_emit`):

`player_joined, player_left, player_ready, room_updated, host_changed,
game_started, round_started, answer_submitted, round_finished, score_updated,
leaderboard_updated, dispute_created, answer_review, game_finished`

Payloads are hints only; clients re-read `get_room_state`. Presence payload: `{user_id, online_at}`.

## Edge Function

`supabase/functions/room-maintenance` — call with `Authorization: Bearer $MAINTENANCE_SECRET`
from a scheduler (e.g. every minute). It uses the service role key from the
function's environment; that key is never in the app.
