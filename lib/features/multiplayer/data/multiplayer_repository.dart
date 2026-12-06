import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../shared/widgets/common.dart' show WordBattleException;
import '../domain/room_state.dart';

/// Thin wrapper over the server-authoritative RPCs. Clients never write game
/// tables directly (RLS forbids it); every action is a SECURITY DEFINER RPC.
class MultiplayerRepository {
  MultiplayerRepository(this._client);
  final SupabaseClient? _client;
  static const _uuid = Uuid();

  SupabaseClient get client {
    final c = _client;
    if (c == null) throw const WordBattleException('NOT_CONFIGURED');
    return c;
  }

  Future<Map<String, dynamic>> _call(String fn, [Map<String, dynamic>? params]) async {
    final res = await client.rpc(fn, params: params);
    if (res == null) return const {};
    return Map<String, dynamic>.from(res as Map);
  }

  Future<DateTime> serverTime() async {
    final res = await client.rpc('get_server_time');
    return DateTime.parse(res as String).toUtc();
  }

  Future<({String roomId, String code})> createRoom({
    required String displayName,
    required String avatar,
    required String language,
    required List<String> categoryIds,
    required int totalRounds,
    required int roundDurationSeconds,
    required int maxPlayers,
  }) async {
    final r = await _call('create_room', {
      'p_display_name': displayName,
      'p_avatar': avatar,
      'p_language': language,
      'p_category_ids': categoryIds.isEmpty ? null : categoryIds,
      'p_total_rounds': totalRounds,
      'p_round_duration_seconds': roundDurationSeconds,
      'p_max_players': maxPlayers,
    });
    return (roomId: r['room_id'] as String, code: r['code'] as String);
  }

  Future<String> joinRoom(String code, String displayName, String avatar) async {
    final r = await _call('join_room', {
      'p_code': code.trim().toUpperCase(),
      'p_display_name': displayName,
      'p_avatar': avatar,
    });
    final error = r['error'] as String?;
    if (error != null) throw WordBattleException(error);
    return r['room_id'] as String;
  }

  Future<RoomState> roomState(String roomId) async =>
      RoomState.fromJson(await _call('get_room_state', {'p_room_id': roomId}));

  Future<void> leaveRoom(String roomId) => _call('leave_room', {'p_room_id': roomId});
  Future<void> heartbeat(String roomId) => _call('heartbeat', {'p_room_id': roomId});
  Future<void> setReady(String roomId, bool ready) =>
      _call('update_player_ready', {'p_room_id': roomId, 'p_ready': ready});
  Future<void> transferHost(String roomId, String userId) =>
      _call('transfer_host', {'p_room_id': roomId, 'p_new_host_id': userId});
  Future<void> kick(String roomId, String userId) => _call('kick_player', {'p_room_id': roomId, 'p_user_id': userId});

  Future<void> updateSettings(
    String roomId, {
    String? language,
    List<String>? categoryIds,
    int? totalRounds,
    int? roundDurationSeconds,
  }) => _call('update_room_settings', {
    'p_room_id': roomId,
    'p_language': language,
    'p_category_ids': categoryIds,
    'p_total_rounds': totalRounds,
    'p_round_duration_seconds': roundDurationSeconds,
  });

  Future<void> startGame(String roomId) => _call('start_game', {'p_room_id': roomId});

  /// One answer per round. The request id makes retries idempotent.
  Future<Map<String, dynamic>> submitAnswer(String roundId, String answer, {String? requestId}) => _call(
    'submit_answer',
    {'p_round_id': roundId, 'p_answer': answer, 'p_client_request_id': requestId ?? _uuid.v4()},
  );

  Future<void> closeRound(String roundId) => _call('close_round', {'p_round_id': roundId});
  Future<Map<String, dynamic>> nextRound(String gameId, int expectedRound) =>
      _call('next_round', {'p_game_id': gameId, 'p_expected_round': expectedRound});
  Future<void> finishGame(String gameId) => _call('finish_game', {'p_game_id': gameId});

  Future<void> raiseDispute(String answerId, String reason) =>
      _call('raise_dispute', {'p_answer_id': answerId, 'p_reason': reason});
  Future<void> resolveDispute(String disputeId, bool accept, {String? note}) =>
      _call('resolve_dispute', {'p_dispute_id': disputeId, 'p_accept': accept, 'p_note': note});
  Future<void> reviewAnswer(String answerId, bool accept) =>
      _call('review_answer', {'p_answer_id': answerId, 'p_accept': accept});

  /// scope: game | room | global_mp | global_sp
  Future<List<LeaderboardEntry>> leaderboard(String scope, {String? id, int limit = 50}) async {
    final res = await client.rpc('get_leaderboard', params: {'p_scope': scope, 'p_id': id, 'p_limit': limit});
    return [for (final e in (res as List? ?? const [])) LeaderboardEntry.fromJson(Map<String, dynamic>.from(e as Map))];
  }

  /// The signed-in player's recent multiplayer games (RLS: own rows only).
  Future<List<Map<String, dynamic>>> myGameHistory({int limit = 50}) async {
    final user = client.auth.currentUser;
    if (user == null) return const [];
    final rows = await client
        .from('game_history')
        .select()
        .eq('user_id', user.id)
        .order('finished_at', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> myStatistics() async {
    final user = client.auth.currentUser;
    if (user == null) return null;
    return client.from('player_statistics').select().eq('user_id', user.id).maybeSingle();
  }
}

final multiplayerRepositoryProvider = Provider<MultiplayerRepository>(
  (ref) => MultiplayerRepository(ref.watch(supabaseClientProvider)),
);
