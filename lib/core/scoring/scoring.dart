import '../domain/game_enums.dart';

/// Single-player scoring: transparent and independent of multiplayer rules.
///   valid new word        -> 10 base points
///   provisional (practice)-> 10 base points, labelled provisional
///   duplicate / invalid   -> 0
///   final = round(base * difficulty multiplier)
class SinglePlayerScore {
  const SinglePlayerScore({
    required this.confirmedWords,
    required this.provisionalWords,
    required this.difficulty,
  });

  static const int pointsPerWord = 10;

  final int confirmedWords;
  final int provisionalWords;
  final Difficulty difficulty;

  int get basePoints => (confirmedWords + provisionalWords) * pointsPerWord;
  double get multiplier => difficulty.multiplier;
  int get finalScore => (basePoints * multiplier).round();

  /// Score counting only dictionary-confirmed words.
  int get confirmedScore => (confirmedWords * pointsPerWord * multiplier).round();
  int get provisionalPoints => finalScore - confirmedScore;
}

/// One answer as the multiplayer scoring rule sees it.
class RoundAnswerInput {
  const RoundAnswerInput({required this.playerId, required this.isValid, required this.identity});
  final String playerId;
  final bool isValid;

  /// Canonical match key; identical answers share it.
  final String identity;
}

/// Reference implementation of the OFFICIAL multiplayer rule. The server
/// (`wb_calculate_scores`) is authoritative; this mirror powers the rules
/// screen examples and is pinned to the same fixtures in tests.
///   unique valid answer        -> eligiblePlayers points
///   valid answer in a group >1 -> 1 point each (never divided)
///   invalid / empty            -> 0
Map<String, int> multiplayerRoundScores({
  required int eligiblePlayers,
  required List<RoundAnswerInput> answers,
}) {
  final groups = <String, int>{};
  for (final a in answers.where((a) => a.isValid)) {
    groups[a.identity] = (groups[a.identity] ?? 0) + 1;
  }
  return {
    for (final a in answers)
      a.playerId: !a.isValid ? 0 : (groups[a.identity] == 1 ? eligiblePlayers : 1),
  };
}

/// Standard competition ranking ("1224"): ties share a rank.
List<int> competitionRanks(List<int> scoresDescending) {
  final ranks = <int>[];
  for (var i = 0; i < scoresDescending.length; i++) {
    if (i > 0 && scoresDescending[i] == scoresDescending[i - 1]) {
      ranks.add(ranks[i - 1]);
    } else {
      ranks.add(i + 1);
    }
  }
  return ranks;
}
