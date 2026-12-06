import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/settings.dart';
import 'services/database/app_database.dart';
import 'services/supabase/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(driftDatabase(name: 'word_battle'));

  SupabaseClient? client;
  if (SupabaseConfig.looksLikeServiceRoleKey(SupabaseConfig.anonKey)) {
    // A service-role key must never ship in a client build.
    throw StateError('SUPABASE_ANON_KEY is a service-role key. Use the anon/publishable key.');
  }
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(url: SupabaseConfig.url, publishableKey: SupabaseConfig.anonKey);
      client = Supabase.instance.client;
    } catch (e) {
      // Offline single player still works without the backend.
      debugPrint('Supabase init failed: $e');
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        supabaseClientProvider.overrideWithValue(client),
      ],
      child: const WordBattleApp(),
    ),
  );
}
