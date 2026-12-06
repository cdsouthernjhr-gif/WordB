import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:word_battle/app/providers.dart';
import 'package:word_battle/app/settings.dart';
import 'package:word_battle/features/multiplayer/domain/room_state.dart';
import 'package:word_battle/features/multiplayer/presentation/room_controller.dart';
import 'package:word_battle/features/multiplayer/presentation/room_screen.dart';
import 'package:word_battle/l10n/app_localizations.dart';
import 'package:word_battle/services/database/app_database.dart';

final _fixtures = jsonDecode(File('test/fixtures/room_states.json').readAsStringSync()) as Map<String, dynamic>;

/// Serves a captured server snapshot without any network.
class _FixtureRoomController extends RoomController {
  _FixtureRoomController(super.roomId, this.snapshot, this.now);
  final RoomState snapshot;
  final DateTime now;

  @override
  RoomView build() => RoomView(state: snapshot, connected: true, clockOffset: now.difference(DateTime.now().toUtc()));

  @override
  Future<void> refresh() async {}

  @override
  Future<void> syncClock() async {}
}

Future<void> _pump(
  WidgetTester tester,
  String fixture, {
  required String asPlayer,
  Duration after = Duration.zero,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final snapshot = RoomState.fromJson(_fixtures[fixture] as Map<String, dynamic>);
  final me = snapshot.players.firstWhere((p) => p.displayName == asPlayer);
  final now = (snapshot.round?.closedAt ?? snapshot.serverTime).add(after);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        currentUserProvider.overrideWithValue(
          User(id: me.userId, appMetadata: const {}, userMetadata: const {}, aud: 'authenticated', createdAt: ''),
        ),
        roomControllerProvider(snapshot.room.id)
            .overrideWith(() => _FixtureRoomController(snapshot.room.id, snapshot, now)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RoomScreen(roomId: snapshot.room.id),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('lobby: host cannot start until everyone is ready', (tester) async {
    await _pump(tester, 'lobby', asPlayer: 'Hana');
    expect(find.byKey(const Key('roomCode')), findsOneWidget);
    expect(find.text('Hana (you)'), findsOneWidget);
    final start = tester.widget<ButtonStyleButton>(find.byKey(const Key('startGame')));
    expect(start.onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lobby: guest sees ready button', (tester) async {
    await _pump(tester, 'lobby', asPlayer: 'Amir');
    expect(find.byKey(const Key('readyButton')), findsOneWidget);
    expect(find.byKey(const Key('startGame')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('results: points per answer and host controls', (tester) async {
    await _pump(tester, 'round_results', asPlayer: 'Hana');
    expect(find.text('Hana: Malaysia'), findsOneWidget);
    expect(find.text('Amir: Mexico'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));
    expect(find.byKey(const Key('nextRound')), findsOneWidget);
    // Dispute window is open right after closing.
    expect(find.byIcon(Icons.flag_outlined), findsNWidgets(3));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('results: disputes close after the window', (tester) async {
    await _pump(tester, 'round_results', asPlayer: 'Amir', after: const Duration(seconds: 61));
    expect(find.byIcon(Icons.flag_outlined), findsNothing);
    expect(find.byKey(const Key('nextRound')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('final results show the winner', (tester) async {
    await _pump(tester, 'finished', asPlayer: 'Bella');
    expect(find.textContaining('Winner'), findsOneWidget);
    expect(find.textContaining('Hana'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });
}
