#!/usr/bin/env bash
# Concurrency tests with truly parallel database sessions:
#  1. 15 users join a 10-player room at the same moment -> exactly 10 members.
#  2. Two rooms play simultaneously; all 10 players per room submit at once ->
#     every answer stored, each round closed exactly once, scores isolated.
set -euo pipefail
DB=${WB_TEST_DB:?}
q() { psql -X -q -t -A -v ON_ERROR_STOP=1 -d "$DB" -c "$1"; }
as_user() { # $1 = user uuid, $2 = sql; prints the last result row or the WB_ error code
  psql -X -q -t -A -d "$DB" -c "select tests.login('$1'); set role authenticated; $2" 2>&1 \
    | grep -o 'ERROR: .*\|^[^A-Z].*' | grep -v '^$' | tail -1
}
fail() { echo "FAILED: $1"; exit 1; }

# --- 1. simultaneous joins ---------------------------------------------------
HOST=$(q "select tests.create_user('cc_host')")
ROOM=$(as_user "$HOST" "select create_room('Host', 'fox', 'en', null, 1, 30, 10) ->> 'room_id'")
CODE=$(q "select code from game_rooms where id = '$ROOM'")
USERS=()
for i in $(seq 1 15); do USERS+=("$(q "select tests.create_user('cc_$i')")"); done

TMP=$(mktemp -d)
for i in "${!USERS[@]}"; do
  as_user "${USERS[$i]}" "select join_room('$CODE', 'P$i')" >"$TMP/join_$i" &
done
wait
ACTIVE=$(q "select count(*) from room_players where room_id = '$ROOM' and status = 'active'")
FULL=$(cat "$TMP"/join_* | grep -c 'WB_ROOM_FULL' || true)
[ "$ACTIVE" = "10" ] || fail "expected 10 active players after concurrent joins, got $ACTIVE"
[ "$FULL" = "6" ] || fail "expected 6 ROOM_FULL rejections, got $FULL"
echo "   ok - 15 concurrent joins: 10 members, 6 rejected with ROOM_FULL"

# --- 2. two simultaneous rooms with simultaneous submissions -----------------
setup_room() { # $1 = prefix; prints room id
  local host room code
  host=$(q "select tests.create_user('$1_host')")
  room=$(as_user "$host" "select create_room('H', 'fox', 'en', array[(select id from categories where slug='fruits')], 1, 30, 10) ->> 'room_id'")
  code=$(q "select code from game_rooms where id = '$room'")
  for i in $(seq 1 9); do
    local u; u=$(q "select tests.create_user('$1_$i')")
    as_user "$u" "select join_room('$code', 'P$i'); select update_player_ready('$room', true);" >/dev/null
  done
  as_user "$host" "select start_game('$room')" >/dev/null
  q "update game_rounds set letter = 'M', starts_at = now() - interval '1 second'
     where room_id = '$room'" >/dev/null
  echo "$room"
}
ROOM_A=$(setup_room ra)
ROOM_B=$(setup_room rb)

submit_all() { # $1 = room, $2 = answer for player index 0 (others alternate)
  local room=$1 round
  round=$(q "select id from game_rounds where room_id = '$room' and status = 'active'")
  local i=0
  for u in $(q "select user_id from room_players where room_id = '$room' and status = 'active'"); do
    local ans="Mango"; [ $((i % 2)) -eq 1 ] && ans="Melon"; [ $i -eq 0 ] && ans="$2"
    as_user "$u" "select submit_answer('$round', '$ans', gen_random_uuid())" >"$TMP/sub_${room}_$i" &
    i=$((i + 1))
  done
}
submit_all "$ROOM_A" "Mangosteen"
submit_all "$ROOM_B" "Mandarin"
wait

if grep -l 'ERROR' "$TMP"/sub_* >/dev/null 2>&1; then cat $(grep -l 'ERROR' "$TMP"/sub_*); fail "a concurrent submission errored"; fi
for R in "$ROOM_A" "$ROOM_B"; do
  N=$(q "select count(*) from round_answers where room_id = '$R'")
  [ "$N" = "10" ] || fail "room $R expected 10 answers, got $N"
  ST=$(q "select status from game_rounds where room_id = '$R'")
  [ "$ST" = "closed" ] || fail "room $R round should auto-close when all answered, got $ST"
  CL=$(q "select count(*) from realtime.messages where topic = 'room:$R' and event = 'round_finished'")
  [ "$CL" = "1" ] || fail "room $R expected exactly one round_finished event, got $CL"
  UNIQ=$(q "select points from round_answers where room_id = '$R' and group_size = 1")
  [ "$UNIQ" = "10" ] || fail "room $R unique answer should score 10, got $UNIQ"
  # 10 answers: 1 unique + 5 Melon + 4 Mango => 10 + 5 + 4
  TOT=$(q "select sum(points) from round_scores where game_id = (select current_game_id from game_rooms where id = '$R')")
  [ "$TOT" = "19" ] || fail "room $R expected total 19, got $TOT"
done
LEAK=$(q "select count(*) from round_scores rs join games g on g.id = rs.game_id
          where g.room_id = '$ROOM_A' and rs.user_id in (select user_id from room_players where room_id = '$ROOM_B')")
[ "$LEAK" = "0" ] || fail "scores leaked between rooms"
echo "   ok - 2 rooms x 10 simultaneous submissions: all stored, closed once, scores isolated"
rm -rf "$TMP"
