import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../features/single_player/data/session_repository.dart' show decodeSpans;
import '../database/app_database.dart';

/// Uploads a session payload; implemented with Supabase RPC in production and
/// faked in tests. Returns the server response.
typedef SessionUploader = Future<Map<String, dynamic>> Function(Map<String, dynamic> payload);

class SyncReport {
  const SyncReport({this.uploaded = 0, this.failed = 0, this.skipped = 0});
  final int uploaded;
  final int failed;
  final int skipped;
}

/// Conflict-safe offline sync for single-player sessions.
///
/// * The queue holds one row per session (unique entity), so a session can
///   never be queued twice.
/// * The server RPC is idempotent on the client-generated session UUID, so
///   retries after a lost response cannot create duplicates.
/// * Failures back off exponentially (30s, 1m, 2m … capped at 1h).
class SyncService {
  SyncService(this.db, {required this.appVersion, DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase db;
  final String appVersion;
  final DateTime Function() _now;
  bool _running = false;

  static Duration backoff(int attempts) {
    final seconds = min(3600, 30 * pow(2, max(0, attempts - 1)).toInt());
    return Duration(seconds: seconds);
  }

  Future<SyncReport> processQueue(SessionUploader upload, {String? currentUserId}) async {
    if (_running) return const SyncReport();
    _running = true;
    var uploaded = 0, failed = 0, skipped = 0;
    try {
      final due =
          await (db.select(db.syncQueue)
                ..where((t) => t.nextAttemptAt.isSmallerOrEqualValue(_now()))
                ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
              .get();
      for (final item in due) {
        if (item.entityType != 'sp_session') continue;
        final session = await (db.select(db.spSessions)..where((t) => t.id.equals(item.entityId))).getSingleOrNull();
        if (session == null) {
          await (db.delete(db.syncQueue)..where((t) => t.id.equals(item.id))).go();
          continue;
        }
        // Never upload another account's sessions from this device.
        if (session.userId == null || (currentUserId != null && session.userId != currentUserId)) {
          skipped++;
          continue;
        }
        try {
          final answers = await (db.select(db.spAnswers)..where((t) => t.sessionId.equals(session.id))).get();
          final result = await upload(buildPayload(session, answers, appVersion));
          await db.transaction(() async {
            await (db.update(db.spSessions)..where((t) => t.id.equals(session.id))).write(
              SpSessionsCompanion(
                syncStatus: const Value('synced'),
                verification: Value((result['verification'] as String?) ?? 'local_unverified'),
                serverFinalScore: Value((result['server_final_score'] as num?)?.toInt()),
              ),
            );
            await (db.delete(db.syncQueue)..where((t) => t.id.equals(item.id))).go();
          });
          uploaded++;
        } catch (e) {
          failed++;
          await (db.update(db.syncQueue)..where((t) => t.id.equals(item.id))).write(
            SyncQueueCompanion(
              attempts: Value(item.attempts + 1),
              nextAttemptAt: Value(_now().add(backoff(item.attempts + 1))),
              lastError: Value(e.toString().substring(0, min(200, e.toString().length))),
            ),
          );
        }
      }
    } finally {
      _running = false;
    }
    return SyncReport(uploaded: uploaded, failed: failed, skipped: skipped);
  }

  Future<int> pendingCount() async {
    final count = db.syncQueue.id.count();
    final row = await (db.selectOnly(db.syncQueue)..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  static Map<String, dynamic> buildPayload(SessionRow s, List<AnswerRow> answers, String appVersion) => {
    'id': s.id,
    'local_guest_id': s.guestId,
    'language': s.language,
    'category_mode': s.categoryMode,
    'category_ids': jsonDecode(s.categoryIdsJson),
    'letter_mode': s.letterMode,
    'mini_round_seconds': s.miniRoundSeconds,
    'duration_seconds': s.durationSeconds,
    'difficulty': s.difficulty,
    'validation_policy': s.validationPolicy,
    'starting_letters': [for (final span in decodeSpans(s.lettersJson)) span.letter],
    'accepted_count': s.acceptedCount,
    'provisional_count': s.provisionalCount,
    'invalid_count': s.invalidCount,
    'duplicate_count': s.duplicateCount,
    'base_points': s.basePoints,
    'multiplier': s.multiplier,
    'final_score': s.finalScore,
    'started_at': s.startedAt.toUtc().toIso8601String(),
    'completed_at': (s.completedAt ?? s.startedAt).toUtc().toIso8601String(),
    'client_app_version': appVersion,
    'answers': [
      for (final a in answers)
        {
          'id': a.id,
          'raw_answer': a.rawAnswer,
          'normalized': a.normalized,
          'letter': a.letter,
          'category_id': a.categoryId,
          'status': a.status,
          'rejection_reason': a.status == 'valid' || a.status == 'provisional' ? null : a.status,
          'points': a.points,
          'submitted_offset_ms': a.offsetMs,
        },
    ],
  };
}
