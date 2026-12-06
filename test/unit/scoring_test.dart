import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/domain/game_enums.dart';
import 'package:word_battle/core/scoring/scoring.dart';

void main() {
  group('multiplayer official rule', () {
    test('spec example with 10 eligible players', () {
      final answers = [
        for (var i = 0; i < 3; i++) RoundAnswerInput(playerId: 'brazil$i', isValid: true, identity: 'brazil'),
        for (var i = 0; i < 2; i++) RoundAnswerInput(playerId: 'belgium$i', isValid: true, identity: 'belgium'),
        const RoundAnswerInput(playerId: 'brunei', isValid: true, identity: 'brunei'),
        const RoundAnswerInput(playerId: 'bad', isValid: false, identity: 'banana'),
        const RoundAnswerInput(playerId: 'empty', isValid: false, identity: ''),
      ];
      final s = multiplayerRoundScores(eligiblePlayers: 10, answers: answers);
      expect(s['brazil0'], 1);
      expect(s['brazil2'], 1);
      expect(s['belgium1'], 1);
      expect(s['brunei'], 10);
      expect(s['bad'], 0);
      expect(s['empty'], 0);
    });

    test('unique answer worth the frozen eligible count (7)', () {
      final s = multiplayerRoundScores(
        eligiblePlayers: 7,
        answers: const [RoundAnswerInput(playerId: 'a', isValid: true, identity: 'x')],
      );
      expect(s['a'], 7);
    });

    test('duplicate group never divides the full score', () {
      final s = multiplayerRoundScores(
        eligiblePlayers: 10,
        answers: [for (var i = 0; i < 10; i++) RoundAnswerInput(playerId: '$i', isValid: true, identity: 'same')],
      );
      expect(s.values.toSet(), {1});
    });

    test('invalid answers do not form duplicate groups with valid ones', () {
      final s = multiplayerRoundScores(
        eligiblePlayers: 5,
        answers: const [
          RoundAnswerInput(playerId: 'a', isValid: true, identity: 'x'),
          RoundAnswerInput(playerId: 'b', isValid: false, identity: 'x'),
        ],
      );
      expect(s['a'], 5);
      expect(s['b'], 0);
    });
  });

  group('single player scoring', () {
    test('10 base points per word, difficulty multipliers', () {
      expect(
        const SinglePlayerScore(confirmedWords: 3, provisionalWords: 0, difficulty: Difficulty.easy).finalScore,
        30,
      );
      expect(
        const SinglePlayerScore(confirmedWords: 3, provisionalWords: 0, difficulty: Difficulty.normal).finalScore,
        38,
      );
      expect(
        const SinglePlayerScore(confirmedWords: 3, provisionalWords: 0, difficulty: Difficulty.hard).finalScore,
        45,
      );
    });

    test('base, multiplier and final are separate', () {
      const s = SinglePlayerScore(confirmedWords: 4, provisionalWords: 2, difficulty: Difficulty.hard);
      expect(s.basePoints, 60);
      expect(s.multiplier, 1.5);
      expect(s.finalScore, 90);
      expect(s.confirmedScore, 60);
      expect(s.provisionalPoints, 30);
    });
  });

  test('competition ranking shares ranks on ties', () {
    expect(competitionRanks([30, 20, 20, 10]), [1, 2, 2, 4]);
    expect(competitionRanks([]), isEmpty);
    expect(competitionRanks([5, 5, 5]), [1, 1, 1]);
  });
}
