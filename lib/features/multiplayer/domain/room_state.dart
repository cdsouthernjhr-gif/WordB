/// Typed view of the `get_room_state` RPC snapshot. The server is the single
/// source of truth: clients never compute scores or timing on their own.
library;

DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String).toUtc();
int _int(Object? v, [int fallback = 0]) => (v as num?)?.toInt() ?? fallback;
List<String> _strings(Object? v) => ((v as List?) ?? const []).map((e) => e.toString()).toList();
Map<String, dynamic> _map(Object? v) => Map<String, dynamic>.from(v as Map);

class RoomInfo {
  const RoomInfo({
    required this.id,
    required this.code,
    required this.hostId,
    required this.status,
    required this.maxPlayers,
    required this.language,
    required this.categoryIds,
    required this.totalRounds,
    required this.roundDurationSeconds,
    this.currentGameId,
  });

  factory RoomInfo.fromJson(Map<String, dynamic> j) => RoomInfo(
    id: j['id'] as String,
    code: j['code'] as String,
    hostId: j['host_id'] as String,
    status: j['status'] as String,
    maxPlayers: _int(j['max_players'], 10),
    language: j['language'] as String? ?? 'mixed',
    categoryIds: _strings(j['category_ids']),
    totalRounds: _int(j['total_rounds'], 5),
    roundDurationSeconds: _int(j['round_duration_seconds'], 30),
    currentGameId: j['current_game_id'] as String?,
  );

  final String id;
  final String code;
  final String hostId;

  /// lobby | playing | expired
  final String status;
  final int maxPlayers;
  final String language;
  final List<String> categoryIds;
  final int totalRounds;
  final int roundDurationSeconds;
  final String? currentGameId;
}

class RoomPlayer {
  const RoomPlayer({
    required this.userId,
    required this.displayName,
    required this.avatar,
    required this.isReady,
    required this.isHost,
    this.lastSeenAt,
  });

  factory RoomPlayer.fromJson(Map<String, dynamic> j) => RoomPlayer(
    userId: j['user_id'] as String,
    displayName: j['display_name'] as String? ?? 'Player',
    avatar: j['avatar'] as String? ?? 'fox',
    isReady: j['is_ready'] as bool? ?? false,
    isHost: j['is_host'] as bool? ?? false,
    lastSeenAt: _date(j['last_seen_at']),
  );

  final String userId;
  final String displayName;
  final String avatar;
  final bool isReady;
  final bool isHost;
  final DateTime? lastSeenAt;
}

class GameInfo {
  const GameInfo({
    required this.id,
    required this.status,
    required this.totalRounds,
    required this.currentRound,
    required this.winnerIds,
  });

  factory GameInfo.fromJson(Map<String, dynamic> j) => GameInfo(
    id: j['id'] as String,
    status: j['status'] as String,
    totalRounds: _int(j['total_rounds'], 1),
    currentRound: _int(j['current_round_number']),
    winnerIds: _strings(j['winner_ids']),
  );

  final String id;

  /// in_progress | finished | abandoned
  final String status;
  final int totalRounds;
  final int currentRound;
  final List<String> winnerIds;

  bool get isRunning => status == 'in_progress';
}

class RoundAnswer {
  const RoundAnswer({
    required this.answerId,
    required this.userId,
    required this.displayName,
    required this.rawAnswer,
    required this.validationStatus,
    required this.isValid,
    required this.groupSize,
    required this.points,
    this.reviewOverride,
  });

  factory RoundAnswer.fromJson(Map<String, dynamic> j) => RoundAnswer(
    answerId: j['answer_id'] as String,
    userId: j['user_id'] as String? ?? '',
    displayName: j['display_name'] as String? ?? 'Player',
    rawAnswer: j['raw_answer'] as String? ?? '',
    validationStatus: j['validation_status'] as String? ?? 'malformed',
    isValid: j['is_valid'] as bool? ?? false,
    groupSize: _int(j['group_size'], 1),
    points: _int(j['points']),
    reviewOverride: j['review_override'] as String?,
  );

  final String answerId;
  final String userId;
  final String displayName;
  final String rawAnswer;
  final String validationStatus;
  final bool isValid;
  final int groupSize;
  final int points;
  final String? reviewOverride;

  bool get isUnique => isValid && groupSize == 1;
  bool get needsReview => validationStatus == 'unknown_pending_review' && reviewOverride == null;
}

class RoundInfo {
  const RoundInfo({
    required this.id,
    required this.roundNumber,
    required this.letter,
    required this.categoryId,
    required this.status,
    required this.eligibleCount,
    required this.eligiblePlayerIds,
    required this.answers,
    required this.categoryName,
    this.submittedCount = 0,
    this.startsAt,
    this.endsAt,
    this.closedAt,
    this.disputeDeadline,
  });

  factory RoundInfo.fromJson(Map<String, dynamic> j) => RoundInfo(
    id: j['round_id'] as String,
    roundNumber: _int(j['round_number'], 1),
    letter: j['letter'] as String? ?? '?',
    categoryId: j['category_id'] as String? ?? '',
    status: j['status'] as String,
    eligibleCount: _int(j['eligible_player_count']),
    eligiblePlayerIds: _strings(j['eligible_player_ids']),
    submittedCount: _int(j['submitted_count']),
    answers: [for (final a in (j['answers'] as List? ?? const [])) RoundAnswer.fromJson(_map(a))],
    categoryName: {
      for (final e in ((j['category_name'] as Map?) ?? const {}).entries) e.key as String: e.value as String,
    },
    startsAt: _date(j['starts_at']),
    endsAt: _date(j['ends_at']),
    closedAt: _date(j['closed_at']),
    disputeDeadline: _date(j['dispute_deadline']),
  );

  final String id;
  final int roundNumber;
  final String letter;
  final String categoryId;

  /// active | closed
  final String status;
  final int eligibleCount;
  final List<String> eligiblePlayerIds;
  final int submittedCount;
  final List<RoundAnswer> answers;
  final Map<String, String> categoryName;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final DateTime? closedAt;
  final DateTime? disputeDeadline;

  bool get isActive => status == 'active';
  bool get isClosed => status == 'closed';
  String categoryLabel(String locale) => categoryName[locale] ?? categoryName['en'] ?? '';
}

class MyAnswer {
  const MyAnswer({
    required this.answerId,
    required this.rawAnswer,
    required this.validationStatus,
    required this.points,
  });
  factory MyAnswer.fromJson(Map<String, dynamic> j) => MyAnswer(
    answerId: j['answer_id'] as String,
    rawAnswer: j['raw_answer'] as String? ?? '',
    validationStatus: j['validation_status'] as String? ?? '',
    points: _int(j['points']),
  );
  final String answerId;
  final String rawAnswer;
  final String validationStatus;
  final int points;
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.avatar,
    required this.total,
    required this.rank,
    this.uniqueAnswers = 0,
    this.duplicateAnswers = 0,
    this.games = 0,
    this.wins = 0,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> j) => LeaderboardEntry(
    userId: j['user_id'] as String,
    displayName: j['display_name'] as String? ?? 'Player',
    avatar: j['avatar'] as String? ?? 'fox',
    total: _int(j['total']),
    rank: _int(j['rank'], 1),
    uniqueAnswers: _int(j['unique_answers']),
    duplicateAnswers: _int(j['duplicate_answers']),
    games: _int(j['games']),
    wins: _int(j['wins']),
  );

  final String userId;
  final String displayName;
  final String avatar;
  final int total;
  final int rank;
  final int uniqueAnswers;
  final int duplicateAnswers;
  final int games;
  final int wins;
}

class DisputeInfo {
  const DisputeInfo({
    required this.id,
    required this.answerId,
    required this.raisedBy,
    required this.reason,
    required this.requestedOutcome,
    required this.status,
  });

  factory DisputeInfo.fromJson(Map<String, dynamic> j) => DisputeInfo(
    id: j['dispute_id'] as String,
    answerId: j['answer_id'] as String,
    raisedBy: j['raised_by'] as String,
    reason: j['reason'] as String? ?? '',
    requestedOutcome: j['requested_outcome'] as String? ?? '',
    status: j['status'] as String,
  );

  final String id;
  final String answerId;
  final String raisedBy;
  final String reason;

  /// accept | reject
  final String requestedOutcome;

  /// open | accepted | rejected | expired
  final String status;
  bool get isOpen => status == 'open';
}

/// What the room screen should show.
enum RoomPhase { lobby, round, results, finished, expired }

class RoomState {
  const RoomState({
    required this.serverTime,
    required this.room,
    required this.players,
    required this.leaderboard,
    required this.disputes,
    this.game,
    this.round,
    this.myAnswer,
  });

  factory RoomState.fromJson(Map<String, dynamic> j) => RoomState(
    serverTime: _date(j['server_time'])!,
    room: RoomInfo.fromJson(_map(j['room'])),
    players: [for (final p in (j['players'] as List? ?? const [])) RoomPlayer.fromJson(_map(p))],
    game: j['game'] == null ? null : GameInfo.fromJson(_map(j['game'])),
    round: j['round'] == null ? null : RoundInfo.fromJson(_map(j['round'])),
    myAnswer: j['my_answer'] == null ? null : MyAnswer.fromJson(_map(j['my_answer'])),
    leaderboard: [for (final e in (j['leaderboard'] as List? ?? const [])) LeaderboardEntry.fromJson(_map(e))],
    disputes: [for (final d in (j['disputes'] as List? ?? const [])) DisputeInfo.fromJson(_map(d))],
  );

  final DateTime serverTime;
  final RoomInfo room;
  final List<RoomPlayer> players;
  final GameInfo? game;
  final RoundInfo? round;
  final MyAnswer? myAnswer;
  final List<LeaderboardEntry> leaderboard;
  final List<DisputeInfo> disputes;

  bool isHost(String? userId) => userId != null && room.hostId == userId;
  RoomPlayer? player(String userId) => players.where((p) => p.userId == userId).firstOrNull;
  bool isEligible(String? userId) => round?.eligiblePlayerIds.contains(userId) ?? false;
  bool get allNonHostReady => players.where((p) => !p.isHost).every((p) => p.isReady);
  List<DisputeInfo> get openDisputes => disputes.where((d) => d.isOpen).toList();

  /// [dismissedGameId]: a finished game whose results the player already closed.
  RoomPhase phase({String? dismissedGameId}) {
    if (room.status == 'expired') return RoomPhase.expired;
    final g = game;
    if (g != null && !g.isRunning) {
      return g.id == dismissedGameId ? RoomPhase.lobby : RoomPhase.finished;
    }
    if (room.status == 'lobby' || g == null) return RoomPhase.lobby;
    final r = round;
    if (r == null) return RoomPhase.lobby;
    return r.isActive ? RoomPhase.round : RoomPhase.results;
  }
}
