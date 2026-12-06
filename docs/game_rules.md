# Game rules

## Answers and validation (both modes)

An answer is normalized (trim, collapse spaces, unify quotes/dashes, lowercase),
then reduced to a **match key** (accents folded, `-` → space, `.` and `'` removed;
allowed `^[a-z][a-z0-9 &]*$`, max 40 characters). Aliases resolve to their
canonical word, so `Burma` and `Myanmar` are the same answer.

| Status | Meaning |
|--------|---------|
| `valid` | starts with the letter and is in the category's vocabulary |
| `invalid_letter` | does not start with the letter |
| `invalid_category` | is a known word, but of a different category |
| `duplicate` | already accepted in this session (single player) |
| `unknown_pending_review` | starts with the letter but is not in the vocabulary |
| `empty` / `malformed` | blank, or characters that cannot form a key |

## Multiplayer (server-authoritative)

* Private rooms, 6-character codes, **2–10 players including the host**. The 11th player is rejected.
* Rounds are timed by the server clock: a 3 s lead-in, then the round duration
  (default 30 s). Answers after `ends_at` + 500 ms are rejected.
* **One answer per player per round.**
* The eligible players and their count are **frozen when the round starts**.
  Players without a heartbeat for 45 s are not eligible for a new round.
* Scoring, per round:
  * unique valid answer → **points = eligible player count** (frozen at round start);
  * the same valid answer given by 2+ players → **1 point each** (never divided);
  * invalid, empty, missing or late → **0**.
* Unknown words count as invalid until the host reviews them (`review_answer`).
* **Disputes**: for 60 s after results, any member may dispute an answer (max 3
  per round). The host accepts or rejects. Acceptance applies to every answer
  with the same canonical word and rescores the round in one transaction.
  Everything is written to the audit log.
* The host may start the next round at any time. Any member may advance
  20 s after results, unless disputes are still open. Open disputes expire at
  the dispute deadline.
* Ranking uses standard competition ranking (ties share a rank); all tied
  leaders are winners.
* Host leaves or goes silent for 30 s → host passes to an active player with a
  recent heartbeat (earliest joined first).

## Single player

* Works fully offline. Language: English or Bahasa Melayu.
* Category modes: **single**, **multiple** (any selected category counts),
  **random** (one category drawn from the selected pool for the whole game),
  **mixed** (the category rotates through the pool: after every accepted word in
  fixed-letter mode, and with every new letter in per-word / per-round modes).
* Durations: 30, 60, 90, 120, 180, 300 s or custom (10–3600 s).
* Letter modes: **fixed** (one letter), **per word** (new letter after every
  accepted word), **per round** (new letter every mini-round, 5–60 s).
* **10 points per valid new word.** Duplicates are rejected and score 0.
* Difficulty multiplier on the final score: easy ×1, normal ×1.25, hard ×1.5
  (harder levels also draw harder letters). Final score = round(base × multiplier).
* Validation policy:
  * **strict** — only dictionary words count;
  * **practice** — unknown words starting with the letter score provisionally and
    are labelled *provisional*. Practice results never count as a personal best.
* Timer: monotonic clock with a wall-clock floor, so changing the device time or
  backgrounding the app cannot add time. Pausing is optional (Settings): at most
  3 pauses and 60 s in total.
* Results: score breakdown, accepted / provisional / rejected words with reasons,
  accuracy, letter history, personal-best comparison, sharing.

### Score labels

Single-player scores are computed on the device. They are labelled honestly:

* **Locally recorded** — not checked by the server (offline, guest, or practice words);
* **Server re-checked** — the server re-validated every accepted word and recomputed the score;
* **Server mismatch** — the server's vocabulary disagrees with the local result.

A local result is never presented as tamper-proof: the server can re-check
words and arithmetic, but not how fast they were typed.
