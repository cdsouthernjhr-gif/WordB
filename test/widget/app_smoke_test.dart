import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_battle/app/app.dart';
import 'package:word_battle/app/providers.dart';
import 'package:word_battle/app/router.dart';
import 'package:word_battle/app/settings.dart';
import 'package:word_battle/services/database/app_database.dart';

/// Opens every route of an offline, unconfigured build and checks that each
/// screen renders without throwing.
void main() {
  testWidgets('every screen renders offline (EN and BM)', (tester) async {
    for (final locale in ['en', 'ms']) {
      SharedPreferences.setMockInitialValues({'onboarding_done': true, 'locale': locale, 'sound_on': false});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          isOnlineProvider.overrideWithValue(false),
        ],
      );
      await tester.runAsync(() => container.read(vocabularyProvider.future));
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const WordBattleApp()));
      await tester.pump();

      final router = container.read(routerProvider);
      for (final route in [
        '/onboarding',
        '/home',
        '/mode',
        '/settings',
        '/profile',
        '/login',
        '/register',
        '/single',
        '/single/history',
        '/single/best',
        '/categories',
        '/categories/new',
        '/stats',
        '/leaderboard',
        '/history',
        '/mp',
        '/mp/create',
        '/mp/join',
      ]) {
        router.go(route);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '$locale $route');
        expect(find.byType(Scaffold), findsWidgets, reason: '$locale $route');
      }
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.runAsync(db.close);
    }
  });
}
