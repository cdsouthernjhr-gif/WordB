import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/letters/letter_engine.dart';
import '../core/vocabulary/vocabulary.dart';
import '../features/dictionary/data/dictionary_service.dart';
import '../features/single_player/data/session_repository.dart';
import '../services/database/app_database.dart';
import '../services/sync/sync_service.dart';

const String appVersion = '1.1.0';

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('appDatabaseProvider must be overridden at startup'),
);

/// Null when Supabase is not configured for this build.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

/// True when the device reports a network connection.
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool online(List<ConnectivityResult> r) => r.any((e) => e != ConnectivityResult.none);
  try {
    yield online(await connectivity.checkConnectivity());
  } catch (_) {
    yield true;
  }
  yield* connectivity.onConnectivityChanged.map(online);
});

final isOnlineProvider = Provider<bool>((ref) => ref.watch(connectivityProvider).value ?? true);

/// Current Supabase user (null for offline guests).
final authUserProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return Stream.value(null);
  return client.auth.onAuthStateChange
      .map((s) => s.session?.user)
      .transform(StreamTransformer.fromHandlers(handleError: (e, st, sink) => sink.add(client.auth.currentUser)));
});

final currentUserProvider = Provider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ref.watch(authUserProvider).value ?? client?.auth.currentUser;
});

final dictionaryServiceProvider = Provider<DictionaryService>(
  (ref) => DictionaryService(ref.watch(appDatabaseProvider)),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(ref.watch(appDatabaseProvider)),
);

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(ref.watch(appDatabaseProvider), appVersion: appVersion),
);

/// Everything single player needs to validate offline.
class VocabularyBundle {
  const VocabularyBundle({
    required this.categories,
    required this.index,
    required this.letterProfiles,
    required this.status,
  });

  final List<WordCategory> categories;
  final VocabularyIndex index;
  final LetterProfiles letterProfiles;
  final DictionaryStatus status;

  WordCategory? category(String id) => categories.where((c) => c.id == id).firstOrNull;
}

final vocabularyProvider = FutureProvider<VocabularyBundle>((ref) async {
  final service = ref.watch(dictionaryServiceProvider);
  final status = await service.ensureInstalled();
  final profiles = LetterProfiles.fromJsonString(await rootBundle.loadString('assets/config/letter_profiles.json'));
  return VocabularyBundle(
    categories: await service.categories(includeArchived: true),
    index: await service.loadIndex(),
    letterProfiles: profiles,
    status: status,
  );
});
