import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../shared/widgets/common.dart' show WordBattleException;
import '../data/multiplayer_repository.dart';
import '../domain/room_state.dart';

/// Server-emitted realtime events. Clients treat them as "something changed"
/// hints and always re-read the authoritative snapshot.
const roomEvents = [
  'player_joined',
  'player_left',
  'player_ready',
  'room_updated',
  'host_changed',
  'game_started',
  'round_started',
  'answer_submitted',
  'round_finished',
  'score_updated',
  'leaderboard_updated',
  'dispute_created',
  'answer_review',
  'game_finished',
];

class RoomView {
  const RoomView({
    this.state,
    this.error,
    this.connected = false,
    this.clockOffset = Duration.zero,
    this.onlineUserIds = const {},
    this.removed = false,
    this.dismissedGameId,
    this.lastEvent,
  });

  final RoomState? state;
  final Object? error;
  final bool connected;

  /// server time − device time, so countdowns follow the server clock.
  final Duration clockOffset;
  final Set<String> onlineUserIds;

  /// The player was kicked or the membership ended.
  final bool removed;
  final String? dismissedGameId;
  final String? lastEvent;

  DateTime serverNow() => DateTime.now().toUtc().add(clockOffset);

  RoomView copyWith({
    RoomState? state,
    Object? error,
    bool clearError = false,
    bool? connected,
    Duration? clockOffset,
    Set<String>? onlineUserIds,
    bool? removed,
    String? dismissedGameId,
    String? lastEvent,
  }) => RoomView(
    state: state ?? this.state,
    error: clearError ? null : (error ?? this.error),
    connected: connected ?? this.connected,
    clockOffset: clockOffset ?? this.clockOffset,
    onlineUserIds: onlineUserIds ?? this.onlineUserIds,
    removed: removed ?? this.removed,
    dismissedGameId: dismissedGameId ?? this.dismissedGameId,
    lastEvent: lastEvent ?? this.lastEvent,
  );
}

/// Owns one room session: realtime channel, presence, heartbeat, server clock
/// sync, snapshot refresh and the automatic close/advance calls any member
/// may make once the server deadline has passed.
class RoomController extends Notifier<RoomView> {
  RoomController(this.roomId);
  final String roomId;

  static const heartbeatInterval = Duration(seconds: 10);
  static const autoAdvanceDelay = Duration(seconds: 20);
  static const closeGrace = Duration(milliseconds: 700);

  RealtimeChannel? _channel;
  Timer? _heartbeat;
  Timer? _ticker;
  Timer? _debounce;
  bool _refreshing = false;
  bool _refreshQueued = false;
  final Set<String> _closeRequested = {};
  DateTime? _lastAdvanceAttempt;
  final Map<String, String> _requestIds = {};

  MultiplayerRepository get _repo => ref.read(multiplayerRepositoryProvider);
  String? get _uid => ref.read(currentUserProvider)?.id;

  @override
  RoomView build() {
    ref.onDispose(_teardown);
    Future.microtask(_start);
    return const RoomView();
  }

  Future<void> _start() async {
    await syncClock();
    await refresh();
    _subscribe();
    _heartbeat = Timer.periodic(heartbeatInterval, (_) => _beat());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _teardown() {
    _heartbeat?.cancel();
    _ticker?.cancel();
    _debounce?.cancel();
    final channel = _channel;
    if (channel != null) {
      final client = ref.read(supabaseClientProvider);
      unawaited(client?.removeChannel(channel));
    }
  }

  void _subscribe() {
    final client = ref.read(supabaseClientProvider);
    if (client == null) return;
    var channel = client.channel('room:$roomId', opts: const RealtimeChannelConfig(private: true));
    for (final event in roomEvents) {
      channel = channel.onBroadcast(event: event, callback: (_) => _onEvent(event));
    }
    channel = channel.onPresenceSync((_) => _onPresence());
    _channel = channel.subscribe((status, error) async {
      final connected = status == RealtimeSubscribeStatus.subscribed;
      state = state.copyWith(connected: connected);
      if (connected) {
        // (Re)connected: announce presence and catch up on missed events.
        final uid = _uid;
        if (uid != null) {
          try {
            await _channel?.track({'user_id': uid, 'online_at': DateTime.now().toUtc().toIso8601String()});
          } catch (e) {
            debugPrint('presence track failed: $e');
          }
        }
        scheduleRefresh();
      }
    });
  }

  void _onEvent(String event) {
    state = state.copyWith(lastEvent: event);
    scheduleRefresh();
  }

  void _onPresence() {
    final channel = _channel;
    if (channel == null) return;
    final ids = <String>{};
    for (final s in channel.presenceState()) {
      for (final p in s.presences) {
        final id = p.payload['user_id'];
        if (id is String) ids.add(id);
      }
    }
    state = state.copyWith(onlineUserIds: ids);
  }

  /// Coalesces bursts of events into one snapshot read.
  void scheduleRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), refresh);
  }

  Future<void> refresh() async {
    if (_refreshing) {
      _refreshQueued = true;
      return;
    }
    _refreshing = true;
    try {
      final snapshot = await _repo.roomState(roomId);
      final uid = _uid;
      final removed = uid != null && snapshot.room.status != 'expired' && snapshot.player(uid) == null;
      state = state.copyWith(state: snapshot, removed: removed, clearError: true);
    } catch (e) {
      final code = e is PostgrestException ? e.message : (e is WordBattleException ? e.code : null);
      final removed = code != null && code.contains('NOT_ROOM_MEMBER');
      state = state.copyWith(error: e, removed: removed || state.removed);
    } finally {
      _refreshing = false;
      if (_refreshQueued) {
        _refreshQueued = false;
        unawaited(refresh());
      }
    }
  }

  /// Estimates the server clock offset using the request midpoint.
  Future<void> syncClock() async {
    try {
      final sent = DateTime.now().toUtc();
      final server = await _repo.serverTime();
      final received = DateTime.now().toUtc();
      final midpoint = sent.add(received.difference(sent) ~/ 2);
      state = state.copyWith(clockOffset: server.difference(midpoint));
    } catch (e) {
      debugPrint('clock sync failed: $e');
    }
  }

  Future<void> _beat() async {
    try {
      await _repo.heartbeat(roomId);
    } catch (e) {
      debugPrint('heartbeat failed: $e');
    }
    // Without realtime, fall back to polling so the game still progresses.
    if (!state.connected) unawaited(refresh());
  }

  Future<void> _tick() async {
    final s = state.state;
    if (s == null || state.removed) return;
    final now = state.serverNow();
    final round = s.round;
    final game = s.game;
    if (round == null || game == null || !game.isRunning) return;

    if (round.isActive && round.endsAt != null && now.isAfter(round.endsAt!.add(closeGrace))) {
      // Any member may close an overdue round; the server checks the clock.
      if (_closeRequested.add(round.id)) {
        try {
          await _repo.closeRound(round.id);
        } catch (e) {
          debugPrint('close_round: $e');
        }
        await refresh();
      }
    } else if (round.isClosed && round.closedAt != null && now.isAfter(round.closedAt!.add(autoAdvanceDelay))) {
      final last = _lastAdvanceAttempt;
      if (last != null && DateTime.now().difference(last) < const Duration(seconds: 5)) return;
      _lastAdvanceAttempt = DateTime.now();
      try {
        await _repo.nextRound(game.id, round.roundNumber);
      } catch (e) {
        debugPrint('auto next_round: $e');
      }
      await refresh();
    }
  }

  // ------------------------------------------------------------- actions

  Future<T> _act<T>(Future<T> Function() action) async {
    try {
      return await action();
    } finally {
      await refresh();
    }
  }

  Future<void> setReady(bool ready) => _act(() => _repo.setReady(roomId, ready));
  Future<void> startGame() => _act(() => _repo.startGame(roomId));
  Future<void> kick(String userId) => _act(() => _repo.kick(roomId, userId));
  Future<void> makeHost(String userId) => _act(() => _repo.transferHost(roomId, userId));

  Future<void> updateSettings({String? language, List<String>? categoryIds, int? totalRounds, int? duration}) => _act(
    () => _repo.updateSettings(
      roomId,
      language: language,
      categoryIds: categoryIds,
      totalRounds: totalRounds,
      roundDurationSeconds: duration,
    ),
  );

  /// Submits the player's single answer for the current round. Retrying the
  /// same round reuses the request id, so the server never records twice.
  Future<void> submit(String answer) {
    final round = state.state?.round;
    if (round == null) return Future.value();
    final requestId = _requestIds.putIfAbsent(round.id, () => const Uuid().v4());
    return _act(() => _repo.submitAnswer(round.id, answer, requestId: requestId));
  }

  Future<void> nextRound() {
    final s = state.state;
    final game = s?.game;
    final round = s?.round;
    if (game == null || round == null) return Future.value();
    return _act(() => _repo.nextRound(game.id, round.roundNumber));
  }

  Future<void> endGameEarly() {
    final game = state.state?.game;
    if (game == null) return Future.value();
    return _act(() => _repo.finishGame(game.id));
  }

  Future<void> raiseDispute(String answerId, String reason) => _act(() => _repo.raiseDispute(answerId, reason));
  Future<void> resolveDispute(String disputeId, bool accept) => _act(() => _repo.resolveDispute(disputeId, accept));
  Future<void> reviewAnswer(String answerId, bool accept) => _act(() => _repo.reviewAnswer(answerId, accept));

  void dismissResults() {
    final id = state.state?.game?.id;
    if (id != null) state = state.copyWith(dismissedGameId: id);
  }

  Future<void> leave() async {
    _heartbeat?.cancel();
    await _repo.leaveRoom(roomId);
  }
}

final roomControllerProvider = NotifierProvider.autoDispose.family<RoomController, RoomView, String>(
  RoomController.new,
);
