import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../../core/domain/game_enums.dart';
import '../../../services/database/app_database.dart';
import '../domain/single_player_engine.dart';

String encodeSpans(List<LetterSpan> spans) => jsonEncode([
  for (final s in spans) {'l': s.letter, 'c': s.categoryIds, 's': s.start.inMilliseconds},
]);

List<LetterSpan> decodeSpans(String json) => [
  for (final e in (jsonDecode(json) as List))
    if (e is String)
      LetterSpan(letter: e, categoryIds: const [], start: Duration.zero)
    else
      LetterSpan(
        letter: (e as Map)['l'] as String,
        categoryIds: ((e['c'] as List?) ?? const []).cast<String>(),
        start: Duration(milliseconds: (e['s'] as num?)?.toInt() ?? 0),
      ),
];

/// Filters for history and statistics.
class SessionFilter {
  const SessionFilter({this.from, this.to, this.language, this.categoryId, this.durationSeconds});
  final DateTime? from;
  final DateTime? to;
  final GameLanguage? language;
  final String? categoryId;
  final int? durationSeconds;

  @override
  bool operator ==(Object other) =>
      other is SessionFilter &&
      other.from == from &&
      other.to == to &&
      other.language == language &&
      other.categoryId == categoryId &&
      other.durationSeconds == durationSeconds;

  @override
  int get hashCode => Object.hash(from, to, language, categoryId, durationSeconds);
}

class SessionSummary {
  const SessionSummary(this.row);
  final SessionRow row;

  List<String> get categoryIds => (jsonDecode(row.categoryIdsJson) as List).cast<String>();
  List<LetterSpan> get spans => decodeSpans(row.lettersJson);
  List<String> get letters => spans.map((s) => s.letter).toList();
  int get attempts => row.acceptedCount + row.provisionalCount + row.invalidCount + row.duplicateCount;
  double get accuracy => attempts == 0 ? 0 : (row.acceptedCount + row.provisionalCount) / attempts;
  bool get isPractice => row.validationPolicy == ValidationPolicy.practice.wire;
}

class SinglePlayerStats {
  const SinglePlayerStats({
    required this.totalSessions,
    required this.personalBest,
    required this.totalAccepted,
    required this.averageAccuracy,
    required this.totalPlaySeconds,
    this.bestCategoryId,
    this.bestLetter,
    this.bestDurationSeconds,
  });

  final int totalSessions;
  final int personalBest;
  final int totalAccepted;
  final double averageAccuracy;
  final int totalPlaySeconds;
  final String? bestCategoryId;
  final String? bestLetter;
  final int? bestDurationSeconds;

  static const empty = SinglePlayerStats(
    totalSessions: 0,
    personalBest: 0,
    totalAccepted: 0,
    averageAccuracy: 0,
    totalPlaySeconds: 0,
  );
}

/// Local persistence of single-player sessions (works fully offline).
class SessionRepository {
  SessionRepository(this.db, {DateTime Function()? now}) : _now = now ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() _now;

  /// Creates the session row when a game starts (enables crash recovery).
  Future<void> start(SinglePlayerEngine engine, {required String guestId, String? userId}) async {
    final c = engine.config;
    await db
        .into(db.spSessions)
        .insert(
          SpSessionsCompanion.insert(
            id: engine.sessionId,
            userId: Value(userId),
            guestId: guestId,
            language: c.language.wire,
            categoryMode: c.categoryMode.wire,
            categoryIdsJson: jsonEncode(c.categoryIds),
            letterMode: c.letterMode.wire,
            miniRoundSeconds: Value(c.letterMode == LetterMode.perRound ? c.miniRoundDuration.inSeconds : null),
            durationSeconds: c.duration.inSeconds,
            difficulty: c.difficulty.wire,
            validationPolicy: c.policy.wire,
            pauseEnabled: Value(c.pauseEnabled),
            multiplier: c.difficulty.multiplier,
            startedAt: engine.timer.startedAt,
            lettersJson: Value(encodeSpans(engine.letterHistory)),
          ),
        );
  }

  /// Persists answers and a time checkpoint (called after every submission
  /// and periodically). Idempotent.
  Future<void> checkpoint(SinglePlayerEngine engine) async {
    await db.transaction(() async {
      await db.batch((b) {
        for (final a in engine.answers) {
          b.insert(
            db.spAnswers,
            SpAnswersCompanion.insert(
              id: a.id,
              sessionId: engine.sessionId,
              rawAnswer: a.raw,
              normalized: a.normalized,
              identity: a.identity,
              letter: a.letter,
              categoryId: Value(a.categoryId),
              status: a.status.wire,
              points: a.points,
              offsetMs: a.offset.inMilliseconds,
            ),
            mode: InsertMode.insertOrIgnore,
          );
        }
      });
      await (db.update(db.spSessions)..where((t) => t.id.equals(engine.sessionId))).write(_counts(engine));
    });
  }

  /// Marks the session completed and, if a user is signed in, queues upload.
  Future<void> complete(SinglePlayerEngine engine) async {
    await checkpoint(engine);
    final row = await (db.select(db.spSessions)..where((t) => t.id.equals(engine.sessionId))).getSingle();
    await db.transaction(() async {
      await (db.update(db.spSessions)..where((t) => t.id.equals(engine.sessionId))).write(
        SpSessionsCompanion(
          status: const Value('completed'),
          completedAt: Value(engine.timer.startedAt.add(engine.timer.elapsed)),
          syncStatus: Value(row.userId == null ? 'local_only' : 'pending'),
        ),
      );
      if (row.userId != null) await enqueueSync(engine.sessionId);
    });
  }

  SpSessionsCompanion _counts(SinglePlayerEngine e) {
    final score = e.score;
    return SpSessionsCompanion(
      lettersJson: Value(encodeSpans(e.letterHistory)),
      acceptedCount: Value(e.confirmedCount),
      provisionalCount: Value(e.provisionalCount),
      invalidCount: Value(e.invalidCount),
      duplicateCount: Value(e.duplicateCount),
      basePoints: Value(score.basePoints),
      finalScore: Value(score.finalScore),
      elapsedMs: Value(e.timer.elapsed.inMilliseconds),
      pausedMs: Value(e.timer.pausedTotal.inMilliseconds),
      pauseCount: Value(e.timer.pauseCount),
    );
  }

  Future<void> enqueueSync(String sessionId) => db
      .into(db.syncQueue)
      .insert(
        SyncQueueCompanion.insert(
          entityType: 'sp_session',
          entityId: sessionId,
          nextAttemptAt: Value(_now()),
          createdAt: Value(_now()),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  /// A session left in progress (app killed). The caller decides whether to
  /// resume it or finalize it.
  Future<SessionRow?> unfinishedSession() =>
      (db.select(db.spSessions)
            ..where((t) => t.status.equals('in_progress'))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<AnswerRow>> answersOf(String sessionId) =>
      (db.select(db.spAnswers)
            ..where((t) => t.sessionId.equals(sessionId))
            ..orderBy([(t) => OrderingTerm.asc(t.offsetMs)]))
          .get();

  Future<SessionRow?> session(String id) => (db.select(db.spSessions)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Finalizes an interrupted session with the answers saved so far.
  Future<void> finalizeInterrupted(SessionRow row, DateTime now) async {
    final deadline = row.startedAt.add(Duration(seconds: row.durationSeconds));
    await (db.update(db.spSessions)..where((t) => t.id.equals(row.id))).write(
      SpSessionsCompanion(
        status: const Value('completed'),
        completedAt: Value(now.isBefore(deadline) ? now : deadline),
        syncStatus: Value(row.userId == null ? 'local_only' : 'pending'),
      ),
    );
    if (row.userId != null) await enqueueSync(row.id);
  }

  Future<List<SessionSummary>> history({SessionFilter filter = const SessionFilter(), int limit = 200}) async {
    final q = db.select(db.spSessions)
      ..where((t) => t.status.equals('completed'))
      ..orderBy([(t) => OrderingTerm.desc(t.completedAt)])
      ..limit(limit);
    if (filter.from != null) q.where((t) => t.completedAt.isBiggerOrEqualValue(filter.from!));
    if (filter.to != null) q.where((t) => t.completedAt.isSmallerOrEqualValue(filter.to!));
    if (filter.language != null) q.where((t) => t.language.equals(filter.language!.wire));
    if (filter.durationSeconds != null) q.where((t) => t.durationSeconds.equals(filter.durationSeconds!));
    var rows = (await q.get()).map(SessionSummary.new);
    if (filter.categoryId != null) rows = rows.where((s) => s.categoryIds.contains(filter.categoryId));
    return rows.toList();
  }

  /// Personal best among strict-mode sessions (practice results are labelled
  /// separately and never count as a personal best).
  Future<SessionSummary?> personalBest({int? durationSeconds, String? categoryId}) async {
    final sessions = await history(
      filter: SessionFilter(durationSeconds: durationSeconds, categoryId: categoryId),
      limit: 100000,
    );
    final strict = sessions.where((s) => !s.isPractice).toList()
      ..sort((a, b) => b.row.finalScore.compareTo(a.row.finalScore));
    return strict.firstOrNull;
  }

  Future<SinglePlayerStats> stats({SessionFilter filter = const SessionFilter()}) async {
    final sessions = await history(filter: filter, limit: 100000);
    if (sessions.isEmpty) return SinglePlayerStats.empty;
    final strict = sessions.where((s) => !s.isPractice).toList();

    final byCategory = <String, int>{};
    final byDuration = <int, int>{};
    for (final s in strict) {
      final d = s.row.durationSeconds;
      byDuration[d] = max(byDuration[d] ?? 0, s.row.finalScore);
    }
    final letterCounts = <String, int>{};
    final ids = sessions.map((s) => s.row.id).toList();
    final answers = await (db.select(
      db.spAnswers,
    )..where((t) => t.sessionId.isIn(ids) & t.status.equals(AnswerStatus.valid.wire))).get();
    for (final a in answers) {
      letterCounts[a.letter] = (letterCounts[a.letter] ?? 0) + 1;
      if (a.categoryId != null) byCategory[a.categoryId!] = (byCategory[a.categoryId!] ?? 0) + 1;
    }

    String? maxKey(Map<String, int> m) =>
        m.isEmpty ? null : (m.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
    final bestDuration = byDuration.isEmpty
        ? null
        : (byDuration.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;

    return SinglePlayerStats(
      totalSessions: sessions.length,
      personalBest: strict.isEmpty ? 0 : strict.map((s) => s.row.finalScore).reduce((a, b) => a > b ? a : b),
      totalAccepted: sessions.fold(0, (n, s) => n + s.row.acceptedCount + s.row.provisionalCount),
      averageAccuracy: sessions.fold<double>(0, (n, s) => n + s.accuracy) / sessions.length,
      totalPlaySeconds: sessions.fold(0, (n, s) => n + (s.row.elapsedMs ~/ 1000)),
      bestCategoryId: maxKey(byCategory),
      bestLetter: maxKey(letterCounts),
      bestDurationSeconds: bestDuration,
    );
  }

  /// Associates this device's guest sessions with a signed-in account and
  /// queues them for upload. Only sessions recorded on this device can be
  /// linked; the server stores them as unverified local results.
  Future<int> linkGuestSessions(String userId) async {
    final guestRows = await (db.select(db.spSessions)..where((t) => t.userId.isNull())).get();
    await db.transaction(() async {
      for (final r in guestRows) {
        await (db.update(db.spSessions)..where((t) => t.id.equals(r.id))).write(
          SpSessionsCompanion(
            userId: Value(userId),
            syncStatus: Value(r.status == 'completed' ? 'pending' : r.syncStatus),
          ),
        );
        if (r.status == 'completed') await enqueueSync(r.id);
      }
    });
    return guestRows.length;
  }

  Future<int> guestSessionCount() async {
    final count = db.spSessions.id.count();
    final row =
        await (db.selectOnly(db.spSessions)
              ..addColumns([count])
              ..where(db.spSessions.userId.isNull()))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> deleteSession(String id) async {
    await (db.delete(db.syncQueue)..where((t) => t.entityId.equals(id))).go();
    await (db.delete(db.spSessions)..where((t) => t.id.equals(id))).go();
  }
}
