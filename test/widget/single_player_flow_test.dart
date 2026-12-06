import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_battle/app/providers.dart';
import 'package:word_battle/app/settings.dart';
import 'package:word_battle/core/domain/game_enums.dart';
import 'package:word_battle/core/letters/letter_engine.dart';
import 'package:word_battle/features/single_player/domain/single_player_engine.dart';
import 'package:word_battle/features/single_player/presentation/single_player_game_screen.dart';
import 'package:word_battle/features/single_player/presentation/single_player_result_screens.dart';
import 'package:word_battle/l10n/app_localizations.dart';
import 'package:word_battle/services/database/app_database.dart';

import '../support/fake_time.dart';
import '../support/test_vocabulary.dart';

void main() {
  final bundled = BundledVocabulary.load();

  testWidgets('single player: play, score, duplicate, time up, result saved', (tester) async {
    SharedPreferences.setMockInitialValues({'sound_on': false});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        isOnlineProvider.overrideWithValue(false),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
    await tester.runAsync(() => container.read(vocabularyProvider.future));

    final clock = FakeTimeSource(DateTime(2026, 6, 1, 12));
    final config = SinglePlayerConfig(
      language: GameLanguage.en,
      categoryMode: CategoryMode.single,
      categoryIds: [bundled.id('countries')],
      letterMode: LetterMode.fixed,
      duration: const Duration(seconds: 30),
      difficulty: Difficulty.normal,
      disabledLetters: {
        for (final c in alphabet)
          if (c != 'M') c,
      },
    );

    final router = GoRouter(
      initialLocation: '/play',
      routes: [
        GoRoute(
          path: '/play',
          builder: (_, _) => SinglePlayerGameScreen(start: config, timeSource: clock),
        ),
        GoRoute(
          path: '/single/result/:id',
          builder: (_, s) => SinglePlayerResultScreen(sessionId: s.pathParameters['id']!),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.byKey(const Key('answerField')), findsOneWidget);

    Future<void> answer(String word) async {
      await tester.enterText(find.byKey(const Key('answerField')), word);
      await tester.tap(find.byKey(const Key('submitButton')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }

    await answer('Malaysia');
    expect(find.textContaining('+10'), findsWidgets);
    await answer('malaysia ');
    expect(find.textContaining('Already used'), findsOneWidget);
    await answer('Brazil');
    await answer('Mexico');

    // Time runs out: the game finishes and the result screen shows the score.
    clock.advance(const Duration(seconds: 31));
    await tester.pump(const Duration(milliseconds: 250));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(find.byKey(const Key('finalScore')), findsOneWidget);
    // 2 words × 10 × 1.25 = 25
    expect(tester.widget<Text>(find.byKey(const Key('finalScore'))).data, '25');

    final rows = await tester.runAsync(() => db.select(db.spSessions).get());
    expect(rows!.single.status, 'completed');
    expect(rows.single.acceptedCount, 2);
    expect(rows.single.duplicateCount, 1);
    expect(rows.single.invalidCount, 1);
    expect(rows.single.syncStatus, 'local_only');
  });
}
