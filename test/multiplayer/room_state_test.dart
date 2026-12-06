import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/scoring/scoring.dart';
import 'package:word_battle/features/multiplayer/domain/room_state.dart';

/// Snapshots captured from the real `get_room_state` RPC on a local database
/// (tool/capture_room_states.sh), so the client parser follows the server.
void main() {
  final fixtures = jsonDecode(File('test/fixtures/room_states.json').readAsStringSync()) as Map<String, dynamic>;
  RoomState snap(String name) => RoomState.fromJson(fixtures[name] as Map<String, dynamic>);

  test('lobby snapshot', () {
    final s = snap('lobby');
    expect(s.phase(), RoomPhase.lobby);
    expect(s.room.code, matches(RegExp(r'^[A-Z2-9]{6}$')));
    expect(s.players.map((p) => p.displayName), ['Hana', 'Amir', 'Bella']);
    expect(s.isHost(s.players.first.userId), isTrue);
    expect(s.players.first.isHost, isTrue);
    expect(s.allNonHostReady, isFalse, reason: 'Amir is not ready yet');
    expect(s.game, isNull);
    expect(s.room.totalRounds, 2);
  });

  test('active round hides other answers and shows my answer', () {
    final s = snap('round_active');
    expect(s.phase(), RoomPhase.round);
    final r = s.round!;
    expect(r.letter, 'M');
    expect(r.isActive, isTrue);
    expect(r.answers, isEmpty, reason: 'answers are hidden until the round closes');
    expect(r.submittedCount, 1);
    expect(r.eligibleCount, 3);
    expect(r.endsAt!.isAfter(r.startsAt!), isTrue);
    expect(r.categoryLabel('ms'), 'Negara');
    expect(s.myAnswer!.rawAnswer, 'Malaysia');
    expect(s.isEligible(s.players.first.userId), isTrue);
  });

  test('closed round: unique = eligible count, duplicates = 1 each', () {
    final s = snap('round_results');
    expect(s.phase(), RoomPhase.results);
    final answers = {for (final a in s.round!.answers) a.displayName: a};
    expect(answers['Hana']!.points, 3);
    expect(answers['Hana']!.isUnique, isTrue);
    expect(answers['Amir']!.points, 1);
    expect(answers['Bella']!.points, 1);
    expect(answers['Amir']!.groupSize, 2);
    expect(s.round!.disputeDeadline, isNotNull);

    // The client-side reference mirror of the rule agrees with the server.
    final mirror = multiplayerRoundScores(
      eligiblePlayers: 3,
      answers: [
        for (final a in s.round!.answers)
          RoundAnswerInput(playerId: a.userId, identity: a.rawAnswer.toLowerCase(), isValid: a.isValid),
      ],
    );
    for (final a in s.round!.answers) {
      expect(mirror[a.userId], a.points);
    }
  });

  test('finished game shows final results until dismissed', () {
    final s = snap('finished');
    expect(s.room.status, 'lobby');
    expect(s.phase(), RoomPhase.finished);
    expect(s.phase(dismissedGameId: s.game!.id), RoomPhase.lobby);
    expect(s.game!.winnerIds, [s.players.first.userId]);
    expect(s.leaderboard.first.displayName, 'Hana');
    expect(s.leaderboard.first.rank, 1);
    expect(s.leaderboard.first.total, 3);
  });
}
