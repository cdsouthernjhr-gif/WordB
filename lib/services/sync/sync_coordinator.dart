import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'sync_service.dart';

/// Runs uploads and dictionary updates whenever the app is online and a user
/// is signed in. Safe to trigger repeatedly: SyncService is re-entrancy safe
/// and the server RPC is idempotent.
class SyncCoordinator {
  SyncCoordinator(this.ref);
  final Ref ref;
  Timer? _timer;
  bool _dictionaryChecked = false;
  final pending = ValueNotifier<int>(0);

  void start() {
    _timer ??= Timer.periodic(const Duration(minutes: 2), (_) => syncNow());
    syncNow();
  }

  Future<SyncReport> syncNow() async {
    final client = ref.read(supabaseClientProvider);
    final user = ref.read(currentUserProvider);
    final online = ref.read(isOnlineProvider);
    final sync = ref.read(syncServiceProvider);
    SyncReport report = const SyncReport();
    try {
      if (client != null && online) {
        if (!_dictionaryChecked) {
          _dictionaryChecked = true;
          final updated = await ref.read(dictionaryServiceProvider).updateFromServer(client);
          if (updated) ref.invalidate(vocabularyProvider);
        }
        if (user != null) {
          report = await sync.processQueue((payload) async {
            final res = await client.rpc('sync_single_player_session', params: {'p_session': payload});
            return Map<String, dynamic>.from(res as Map);
          }, currentUserId: user.id);
          if (report.uploaded > 0) {
            await client.rpc('sync_player_statistics');
          }
        }
      }
    } catch (e) {
      debugPrint('sync failed: $e');
    } finally {
      pending.value = await sync.pendingCount();
    }
    return report;
  }

  /// Forces a fresh dictionary check (Settings > Check for updates).
  Future<bool> checkDictionary() async {
    final client = ref.read(supabaseClientProvider);
    if (client == null) return false;
    final updated = await ref.read(dictionaryServiceProvider).updateFromServer(client);
    if (updated) ref.invalidate(vocabularyProvider);
    return updated;
  }

  void dispose() {
    _timer?.cancel();
    pending.dispose();
  }
}

final syncCoordinatorProvider = Provider<SyncCoordinator>((ref) {
  final coordinator = SyncCoordinator(ref);
  // Re-sync when connectivity or the signed-in user changes.
  ref.listen(isOnlineProvider, (prev, online) {
    if (online && prev != true) coordinator.syncNow();
  });
  ref.listen(currentUserProvider, (prev, user) {
    if (user != null && prev?.id != user.id) coordinator.syncNow();
  });
  ref.onDispose(coordinator.dispose);
  coordinator.start();
  return coordinator;
});
