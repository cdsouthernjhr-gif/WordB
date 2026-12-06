import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/domain/game_enums.dart';
import 'package:word_battle/core/letters/letter_engine.dart';
import 'package:word_battle/core/text/word_normalizer.dart';
import 'package:word_battle/core/time/game_clock.dart';
import 'package:word_battle/features/dictionary/data/dictionary_service.dart';
import 'package:word_battle/features/single_player/data/session_repository.dart';
import 'package:word_battle/features/single_player/domain/single_player_engine.dart';
import 'package:word_battle/services/database/app_database.dart';
import 'package:word_battle/services/sync/sync_service.dart';

import '../support/fake_time.dart';
import '../support/test_vocabulary.dart';

/// Serves real asset files from disk.
class DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(bytes);
  }
}

void main() {
  late AppDatabase db;
  late DictionaryService dictionary;
  late SessionRepository sessions;
  late FakeTimeSource clock;
  final bundled = BundledVocabulary.load();

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dictionary = DictionaryService(db, bundle: DiskAssetBundle());
    clock = FakeTimeSource(DateTime(2026, 5, 1, 10));
    sessions = SessionRepository(db, now: clock.now);
  });
  tearDown(() => db.close());

  Future<SinglePlayerEngine> newEngine({
    String? userId,
    ValidationPolicy policy = ValidationPolicy.strict,
    int seconds = 60,
  }) async {
    final index = await dictionary.loadIndex();
    final config = SinglePlayerConfig(
      language: GameLanguage.en,
      categoryMode: CategoryMode.single,
      categoryIds: [bundled.id('fruits')],
      letterMode: LetterMode.fixed,
      duration: Duration(seconds: seconds),
      difficulty: Difficulty.normal,
      policy: policy,
    );
    final engine = SinglePlayerEngine(
      config: config,
      vocabulary: index,
      letterProfiles: bundled.letterProfiles,
      random: Random(5),
      timer: GameTimer(source: clock, duration: config.duration, startedAt: clock.now()),
    );
    await sessions.start(engine, guestId: 'guest-1', userId: userId);
    return engine;
  }

  List<String> words(SinglePlayerEngine e, int n) => bundled
      .canonicalWords(bundled.id('fruits'), 'en')
      .where((w) => matchKey(w).startsWith(e.currentLetter.toLowerCase()))
      .take(n)
      .toList();

  test('bundled dictionary installs once and works offline', () async {
    final status = await dictionary.ensureInstalled();
    expect(status.version, 1);
    expect(status.wordCount, greaterThan(3000));
    final again = await dictionary.ensureInstalled();
    expect(again.wordCount, status.wordCount, reason: 'no duplicate import');
    final cats = await dictionary.categories();
    expect(cats.where((c) => c.isDefault), hasLength(18));
    final index = await dictionary.loadIndex();
    expect(index.lookup(bundled.id('countries'), 'brunei'), 'brunei');
  });

  test('reinstalling defaults keeps custom categories', () async {
    await dictionary.ensureInstalled();
    await db
        .into(db.localCategories)
        .insert(
          LocalCategoriesCompanion.insert(
            id: 'custom-1',
            nameEn: 'Heroes',
            nameMs: 'Wira',
            isLocalOnly: const Value(true),
          ),
        );
    await db
        .into(db.localWords)
        .insert(
          LocalWordsCompanion.insert(categoryId: 'custom-1', language: 'en', word: 'Batman', canonicalWord: 'Batman'),
        );
    await db.setMeta('dictionary_checksum', 'stale');
    await dictionary.ensureInstalled();
    final index = await dictionary.loadIndex();
    expect(index.lookup('custom-1', 'batman'), 'batman');
  });

  test('offline result persistence, history and personal best', () async {
    await dictionary.ensureInstalled();
    final e = await newEngine();
    for (final w in words(e, 3)) {
      e.submit(w);
    }
    e.submit('${e.currentLetter}qqqq');
    clock.advance(const Duration(seconds: 61));
    await sessions.complete(e);

    final history = await sessions.history();
    expect(history, hasLength(1));
    final s = history.single;
    expect(s.row.acceptedCount, 3);
    expect(s.row.invalidCount, 1);
    expect(s.row.basePoints, 30);
    expect(s.row.multiplier, 1.25);
    expect(s.row.finalScore, 38);
    expect(s.row.syncStatus, 'local_only', reason: 'guest sessions stay local');
    expect(s.letters, [e.currentLetter]);
    expect(await sessions.answersOf(e.sessionId), hasLength(4));

    final best = await sessions.personalBest();
    expect(best!.row.finalScore, 38);
    final stats = await sessions.stats();
    expect(stats.totalSessions, 1);
    expect(stats.totalAccepted, 3);
    expect(stats.averageAccuracy, closeTo(0.75, 0.001));
    expect(stats.bestLetter, e.currentLetter);
    expect(stats.bestCategoryId, bundled.id('fruits'));
  });

  test('practice sessions never count as personal best', () async {
    await dictionary.ensureInstalled();
    final e = await newEngine(policy: ValidationPolicy.practice);
    e.submit('${e.currentLetter}qqqq');
    clock.advance(const Duration(seconds: 61));
    await sessions.complete(e);
    expect(await sessions.personalBest(), isNull);
  });

  test('interrupted session can be found and finalized', () async {
    await dictionary.ensureInstalled();
    final e = await newEngine();
    e.submit(words(e, 1).first);
    await sessions.checkpoint(e);
    final unfinished = await sessions.unfinishedSession();
    expect(unfinished!.id, e.sessionId);
    expect(unfinished.acceptedCount, 1);
    await sessions.finalizeInterrupted(unfinished, clock.now().add(const Duration(hours: 1)));
    final row = await sessions.session(e.sessionId);
    expect(row!.status, 'completed');
    expect(row.completedAt, e.timer.startedAt.add(const Duration(seconds: 60)), reason: 'capped at deadline');
    expect(await sessions.unfinishedSession(), isNull);
  });

  group('sync', () {
    test('signed-in sessions are queued once and uploaded idempotently', () async {
      await dictionary.ensureInstalled();
      final e = await newEngine(userId: 'user-1');
      e.submit(words(e, 1).first);
      clock.advance(const Duration(seconds: 61));
      await sessions.complete(e);
      await sessions.enqueueSync(e.sessionId); // duplicate enqueue is ignored
      final sync = SyncService(db, appVersion: '1.1.0', now: clock.now);
      expect(await sync.pendingCount(), 1);

      final uploads = <Map<String, dynamic>>[];
      final report = await sync.processQueue((p) async {
        uploads.add(p);
        return {'verification': 'server_rechecked', 'server_final_score': 13};
      }, currentUserId: 'user-1');
      expect(report.uploaded, 1);
      expect(uploads.single['id'], e.sessionId);
      expect(uploads.single['answers'], hasLength(1));
      expect(await sync.pendingCount(), 0);
      final row = await sessions.session(e.sessionId);
      expect(row!.syncStatus, 'synced');
      expect(row.verification, 'server_rechecked');
    });

    test('failures back off and retry after reconnect', () async {
      await dictionary.ensureInstalled();
      final e = await newEngine(userId: 'user-1');
      clock.advance(const Duration(seconds: 61));
      await sessions.complete(e);
      final sync = SyncService(db, appVersion: '1.1.0', now: clock.now);

      final failed = await sync.processQueue((_) async => throw const SocketException('offline'));
      expect(failed.failed, 1);
      // Not due yet: nothing is attempted.
      var calls = 0;
      await sync.processQueue((_) async {
        calls++;
        return {};
      });
      expect(calls, 0);
      clock.advance(SyncService.backoff(1));
      final ok = await sync.processQueue((_) async {
        calls++;
        return {'verification': 'server_rechecked'};
      });
      expect(ok.uploaded, 1);
      expect(calls, 1);
    });

    test('guest sessions can be linked to a new account', () async {
      await dictionary.ensureInstalled();
      final e = await newEngine();
      clock.advance(const Duration(seconds: 61));
      await sessions.complete(e);
      expect(await sessions.guestSessionCount(), 1);
      expect(await sessions.linkGuestSessions('user-9'), 1);
      expect(await sessions.guestSessionCount(), 0);
      final sync = SyncService(db, appVersion: '1.1.0', now: clock.now);
      expect(await sync.pendingCount(), 1);
      final skipped = await sync.processQueue((_) async => {}, currentUserId: 'someone-else');
      expect(skipped.skipped, 1, reason: 'never upload another account\'s sessions');
    });

    test('backoff grows and is capped', () {
      expect(SyncService.backoff(1), const Duration(seconds: 30));
      expect(SyncService.backoff(2), const Duration(seconds: 60));
      expect(SyncService.backoff(20), const Duration(hours: 1));
    });
  });

  test('letter profiles asset parses', () {
    final profiles = LetterProfiles.fromJsonString(File('assets/config/letter_profiles.json').readAsStringSync());
    expect(profiles.profileFor(GameLanguage.ms, Difficulty.easy).disabled, contains('Z'));
  });
}
