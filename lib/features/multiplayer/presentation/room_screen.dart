import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/common.dart';
import '../domain/room_state.dart';
import 'multiplayer_screens.dart';
import 'room_controller.dart';

class RoomScreen extends ConsumerStatefulWidget {
  const RoomScreen({super.key, required this.roomId});
  final String roomId;

  @override
  ConsumerState<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends ConsumerState<RoomScreen> with WidgetsBindingObserver {
  Timer? _ticker;

  RoomController get _controller => ref.read(roomControllerProvider(widget.roomId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Rebuild for countdowns; values come from the server clock offset.
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.syncClock();
      _controller.refresh();
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(context, e), error: true);
    }
  }

  Future<void> _leave() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.leaveRoom),
        content: Text(l.leaveRoomConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.leaveRoom)),
        ],
      ),
    );
    if (ok != true) return;
    await _run(_controller.leave);
    if (mounted) context.go('/mp');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final view = ref.watch(roomControllerProvider(widget.roomId));
    final s = view.state;
    final uid = ref.watch(currentUserProvider)?.id;

    // Announce host changes.
    ref.listen(roomControllerProvider(widget.roomId).select((v) => v.state?.room.hostId), (prev, next) {
      if (prev != null && next != null && prev != next) {
        final name = view.state?.player(next)?.displayName ?? '';
        showSnack(context, l.hostChanged(name));
      }
    });

    Widget body;
    if (view.removed) {
      body = _Message(icon: Icons.block_rounded, text: l.err_KICKED_FROM_ROOM, onBack: () => context.go('/mp'));
    } else if (s == null) {
      body = view.error != null
          ? ErrorView(error: friendlyError(context, view.error!), onRetry: _controller.refresh)
          : const LoadingView();
    } else {
      final phase = s.phase(dismissedGameId: view.dismissedGameId);
      body = switch (phase) {
        RoomPhase.lobby => _Lobby(view: view, uid: uid, run: _run),
        RoomPhase.round => _RoundView(view: view, uid: uid, run: _run),
        RoomPhase.results => _ResultsView(view: view, uid: uid, run: _run),
        RoomPhase.finished => _FinalView(view: view, uid: uid, onBack: _controller.dismissResults),
        RoomPhase.expired => _Message(
          icon: Icons.timer_off_rounded,
          text: l.err_ROOM_NOT_FOUND,
          onBack: () => context.go('/mp'),
        ),
      };
    }

    final isHost = s?.isHost(uid) ?? false;
    final inLobby = s != null && s.phase(dismissedGameId: view.dismissedGameId) == RoomPhase.lobby;
    return PopScope(
      canPop: view.removed || s?.room.status == 'expired',
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(s == null ? l.lobby : '${l.roomCode}: ${s.room.code}'),
          actions: [
            if (!view.connected && s != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Tooltip(
                  message: l.reconnecting,
                  child: const Icon(Icons.sync_problem_rounded, color: AppTheme.warning),
                ),
              ),
            if (s != null)
              IconButton(
                tooltip: l.roomLeaderboard,
                icon: const Icon(Icons.leaderboard_rounded),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => _LeaderboardSheet(roomId: widget.roomId),
                ),
              ),
            if (isHost && inLobby)
              IconButton(
                tooltip: l.roomSettings,
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => context.push('/mp/room/${widget.roomId}/settings'),
              ),
            IconButton(tooltip: l.leaveRoom, icon: const Icon(Icons.logout_rounded), onPressed: _leave),
          ],
        ),
        body: SafeArea(child: body),
      ),
    );
  }
}

typedef _Runner = Future<void> Function(Future<void> Function() action);

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, required this.onBack});
  final IconData icon;
  final String text;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: onBack, child: Text(context.l10n.back)),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------------ lobby

class _Lobby extends ConsumerWidget {
  const _Lobby({required this.view, required this.uid, required this.run});
  final RoomView view;
  final String? uid;
  final _Runner run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = view.state!;
    final c = ref.read(roomControllerProvider(s.room.id).notifier);
    final isHost = s.isHost(uid);
    final me = uid == null ? null : s.player(uid!);
    final enough = s.players.length >= 2;
    final canStart = isHost && enough && s.allNonHostReady;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(l.roomCode, style: Theme.of(context).textTheme.labelLarge),
                SelectableText(
                  s.room.code,
                  key: const Key('roomCode'),
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(letterSpacing: 6, fontWeight: FontWeight.w800),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: s.room.code));
                        if (context.mounted) showSnack(context, l.copied);
                      },
                      icon: const Icon(Icons.copy_rounded),
                      label: Text(l.copy),
                    ),
                    TextButton.icon(
                      onPressed: () => SharePlus.instance.share(ShareParams(text: l.shareRoomCode(s.room.code))),
                      icon: const Icon(Icons.share_rounded),
                      label: Text(l.share),
                    ),
                  ],
                ),
                Text(
                  '${l.rounds}: ${s.room.totalRounds} · ${l.roundDuration}: ${l.seconds(s.room.roundDurationSeconds)}',
                ),
              ],
            ),
          ),
        ),
        SectionHeader(l.playersCount(s.players.length, s.room.maxPlayers)),
        for (final p in s.players)
          _PlayerTile(
            player: p,
            isMe: p.userId == uid,
            online: view.onlineUserIds.isEmpty ? null : view.onlineUserIds.contains(p.userId),
            hostControls: isHost && p.userId != uid,
            onKick: () => run(() => c.kick(p.userId)),
            onMakeHost: () => run(() => c.makeHost(p.userId)),
          ),
        const SizedBox(height: 16),
        if (isHost) ...[
          FilledButton.icon(
            key: const Key('startGame'),
            onPressed: canStart ? () => run(c.startGame) : null,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l.startGame),
          ),
          const SizedBox(height: 8),
          Text(
            !enough ? l.needTwoPlayers : (s.allNonHostReady ? '' : l.everyoneMustBeReady),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          FilledButton.icon(
            key: const Key('readyButton'),
            onPressed: me == null ? null : () => run(() => c.setReady(!me.isReady)),
            icon: Icon(me?.isReady ?? false ? Icons.check_circle_rounded : Icons.radio_button_unchecked),
            label: Text(me?.isReady ?? false ? l.ready : l.imReady),
          ),
          const SizedBox(height: 8),
          Text(l.waitingForHost, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    required this.player,
    required this.isMe,
    required this.online,
    required this.hostControls,
    required this.onKick,
    required this.onMakeHost,
  });
  final RoomPlayer player;
  final bool isMe;
  final bool? online;
  final bool hostControls;
  final VoidCallback onKick;
  final VoidCallback onMakeHost;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: ListTile(
        leading: AvatarBadge(avatar: player.avatar, online: online),
        title: Text(isMe ? '${player.displayName} (${l.you})' : player.displayName),
        subtitle: Text(
          [
            if (player.isHost) l.host,
            player.isHost ? '' : (player.isReady ? l.ready : l.notReady),
          ].where((e) => e.isNotEmpty).join(' · '),
        ),
        trailing: hostControls
            ? PopupMenuButton<String>(
                onSelected: (v) => v == 'kick' ? onKick() : onMakeHost(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'host', child: Text(l.makeHost)),
                  PopupMenuItem(value: 'kick', child: Text(l.kick)),
                ],
              )
            : (player.isHost ? const Icon(Icons.star_rounded, color: AppTheme.accent) : null),
      ),
    );
  }
}

// ------------------------------------------------------------------ round

class _RoundView extends ConsumerStatefulWidget {
  const _RoundView({required this.view, required this.uid, required this.run});
  final RoomView view;
  final String? uid;
  final _Runner run;

  @override
  ConsumerState<_RoundView> createState() => _RoundViewState();
}

class _RoundViewState extends ConsumerState<_RoundView> {
  final _answer = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _answer.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final c = ref.read(roomControllerProvider(widget.view.state!.room.id).notifier);
    await widget.run(() => c.submit(text));
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final view = widget.view;
    final s = view.state!;
    final round = s.round!;
    final game = s.game!;
    final now = view.serverNow();
    final startsAt = round.startsAt ?? now;
    final endsAt = round.endsAt ?? now;
    final leadIn = now.isBefore(startsAt);
    final total = endsAt.difference(startsAt);
    final remaining = leadIn ? total : (endsAt.isAfter(now) ? endsAt.difference(now) : Duration.zero);
    final eligible = s.isEligible(widget.uid);
    final mine = s.myAnswer;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.roundOf(round.roundNumber, game.totalRounds),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        if (leadIn) ...[
          Center(child: Text(l.getReady, style: Theme.of(context).textTheme.headlineSmall)),
          const SizedBox(height: 8),
          Center(
            child: Text('${startsAt.difference(now).inSeconds + 1}', style: Theme.of(context).textTheme.displayMedium),
          ),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              LetterTile(letter: round.letter, size: 110),
              CountdownRing(remaining: remaining, total: total),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(round.categoryLabel(context.localeCode), style: Theme.of(context).textTheme.headlineSmall),
          ),
          const SizedBox(height: 16),
          if (!eligible)
            Text(l.notEligible, textAlign: TextAlign.center)
          else if (mine != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle_rounded, color: AppTheme.success),
                title: Text(l.answerSubmitted(mine.rawAnswer)),
                subtitle: Text(l.waitingForResults),
              ),
            )
          else ...[
            TextField(
              key: const Key('mpAnswerField'),
              controller: _answer,
              autofocus: true,
              maxLength: 60,
              enabled: !_sending && remaining > Duration.zero,
              textCapitalization: TextCapitalization.words,
              autocorrect: false,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l.yourAnswer,
                hintText: l.typeAWord(round.letter),
                helperText: l.oneAnswerOnly,
              ),
            ),
            FilledButton(onPressed: _sending || remaining <= Duration.zero ? null : _submit, child: Text(l.submit)),
          ],
        ],
        const SizedBox(height: 16),
        Text(l.submittedCount(round.submittedCount, round.eligibleCount), textAlign: TextAlign.center),
      ],
    );
  }
}

// ---------------------------------------------------------------- results

String _statusLabel(BuildContext context, RoundAnswer a) {
  final l = context.l10n;
  if (a.isValid) return a.groupSize == 1 ? l.uniqueAnswer : l.sharedAnswer(a.groupSize);
  return switch (a.validationStatus) {
    'invalid_letter' => l.reason_invalid_letter,
    'invalid_category' => l.reason_invalid_category,
    'unknown_pending_review' => l.reason_unknown_pending_review,
    'empty' => l.reason_empty,
    _ => l.reason_malformed,
  };
}

class _ResultsView extends ConsumerWidget {
  const _ResultsView({required this.view, required this.uid, required this.run});
  final RoomView view;
  final String? uid;
  final _Runner run;

  Future<void> _dispute(BuildContext context, RoomController c, RoundAnswer a) async {
    final l = context.l10n;
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${l.dispute}: ${a.rawAnswer}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(a.isValid ? l.disputeReject : l.disputeAccept),
            TextField(
              controller: reason,
              maxLength: 200,
              decoration: InputDecoration(labelText: l.disputeReason),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.dispute)),
        ],
      ),
    );
    final text = reason.text;
    reason.dispose();
    if (ok != true) return;
    await run(() => c.raiseDispute(a.answerId, text));
    if (context.mounted) showSnack(context, l.disputeSent);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = view.state!;
    final round = s.round!;
    final game = s.game!;
    final c = ref.read(roomControllerProvider(s.room.id).notifier);
    final isHost = s.isHost(uid);
    final now = view.serverNow();
    final deadline = round.disputeDeadline;
    final windowOpen = deadline != null && now.isBefore(deadline);
    final open = s.openDisputes;
    final answers = [...round.answers]..sort((a, b) => b.points.compareTo(a.points));
    final answered = {for (final a in answers) a.userId};
    final missing = s.players.where((p) => round.eligiblePlayerIds.contains(p.userId) && !answered.contains(p.userId));
    final lastRound = round.roundNumber >= game.totalRounds;
    final advanceAt = round.closedAt?.add(RoomController.autoAdvanceDelay);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.roundResults, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
        Text(
          '${round.letter} · ${round.categoryLabel(context.localeCode)} · ${l.roundOf(round.roundNumber, game.totalRounds)}',
          textAlign: TextAlign.center,
        ),
        if (windowOpen) Text(l.disputeWindowLeft(deadline.difference(now).inSeconds + 1), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        for (final a in answers)
          Card(
            child: ListTile(
              title: Text('${a.displayName}: ${a.rawAnswer.isEmpty ? '—' : a.rawAnswer}'),
              subtitle: Text(_statusLabel(context, a)),
              leading: CircleAvatar(
                backgroundColor: a.points > 0
                    ? AppTheme.success
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Text('${a.points}', style: TextStyle(color: a.points > 0 ? Colors.white : null)),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isHost && a.needsReview) ...[
                    IconButton(
                      tooltip: l.reviewAccept,
                      icon: const Icon(Icons.check_rounded, color: AppTheme.success),
                      onPressed: () => run(() => c.reviewAnswer(a.answerId, true)),
                    ),
                    IconButton(
                      tooltip: l.reviewReject,
                      icon: const Icon(Icons.close_rounded, color: AppTheme.danger),
                      onPressed: () => run(() => c.reviewAnswer(a.answerId, false)),
                    ),
                  ] else if (windowOpen && a.rawAnswer.isNotEmpty)
                    IconButton(
                      tooltip: l.dispute,
                      icon: const Icon(Icons.flag_outlined),
                      onPressed: () => _dispute(context, c, a),
                    ),
                ],
              ),
            ),
          ),
        for (final p in missing)
          Card(
            child: ListTile(
              title: Text(p.displayName),
              subtitle: Text(l.noAnswer),
              leading: const CircleAvatar(child: Text('0')),
            ),
          ),
        if (s.disputes.isNotEmpty) ...[
          SectionHeader(l.disputes),
          for (final d in s.disputes)
            Card(
              child: ListTile(
                title: Text(round.answers.where((a) => a.answerId == d.answerId).firstOrNull?.rawAnswer ?? ''),
                subtitle: Text(
                  [s.player(d.raisedBy)?.displayName ?? '', if (d.reason.isNotEmpty) d.reason, d.status].join(' · '),
                ),
                trailing: isHost && d.isOpen
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l.acceptDispute,
                            icon: const Icon(Icons.check_rounded, color: AppTheme.success),
                            onPressed: () => run(() => c.resolveDispute(d.id, true)),
                          ),
                          IconButton(
                            tooltip: l.rejectDispute,
                            icon: const Icon(Icons.close_rounded, color: AppTheme.danger),
                            onPressed: () => run(() => c.resolveDispute(d.id, false)),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
        ],
        const SizedBox(height: 16),
        if (isHost) ...[
          FilledButton(
            key: const Key('nextRound'),
            onPressed: open.isNotEmpty ? null : () => run(c.nextRound),
            child: Text(lastRound ? l.seeFinalResults : l.nextRound),
          ),
          if (open.isNotEmpty) Text(l.openDisputes(open.length), textAlign: TextAlign.center),
          TextButton(onPressed: () => run(c.endGameEarly), child: Text(l.endGameEarly)),
        ] else
          Text(
            advanceAt != null && now.isBefore(advanceAt)
                ? '${l.nextRoundSoon} (${advanceAt.difference(now).inSeconds + 1})'
                : l.waitingForHost,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------ final

class _FinalView extends StatelessWidget {
  const _FinalView({required this.view, required this.uid, required this.onBack});
  final RoomView view;
  final String? uid;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = view.state!;
    final winners = s.game!.winnerIds;
    final names = winners
        .map((id) => s.leaderboard.where((e) => e.userId == id).firstOrNull?.displayName ?? '')
        .join(', ');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.emoji_events_rounded, size: 72, color: AppTheme.accent),
        Text(l.finalResults, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
        if (winners.isNotEmpty)
          Text(
            '${winners.length > 1 ? l.winners : l.winner}: $names',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        const SizedBox(height: 12),
        LeaderboardList(entries: s.leaderboard, highlightUserId: uid, showAnswerStats: true),
        const SizedBox(height: 16),
        FilledButton(onPressed: onBack, child: Text(l.backToLobby)),
      ],
    );
  }
}

class LeaderboardList extends StatelessWidget {
  const LeaderboardList({super.key, required this.entries, this.highlightUserId, this.showAnswerStats = false});
  final List<LeaderboardEntry> entries;
  final String? highlightUserId;
  final bool showAnswerStats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        for (final e in entries)
          Card(
            color: e.userId == highlightUserId ? Theme.of(context).colorScheme.primaryContainer : null,
            child: ListTile(
              leading: CircleAvatar(child: Text('${e.rank}')),
              title: Text(e.displayName),
              subtitle: showAnswerStats
                  ? Text('${l.uniqueAnswers}: ${e.uniqueAnswers} · ${l.duplicateAnswers}: ${e.duplicateAnswers}')
                  : (e.games > 0 ? Text('${l.gamesCount(e.games)} · ${l.wins}: ${e.wins}') : null),
              trailing: Text('${e.total}', style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
      ],
    );
  }
}

class _LeaderboardSheet extends ConsumerWidget {
  const _LeaderboardSheet({required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final view = ref.watch(roomControllerProvider(roomId));
    final s = view.state;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.roomLeaderboard, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (s == null || s.leaderboard.isEmpty)
              Text(l.noGamesYet)
            else
              LeaderboardList(
                entries: s.leaderboard,
                highlightUserId: ref.watch(currentUserProvider)?.id,
                showAnswerStats: true,
              ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- settings

class RoomSettingsScreen extends ConsumerStatefulWidget {
  const RoomSettingsScreen({super.key, required this.roomId});
  final String roomId;
  @override
  ConsumerState<RoomSettingsScreen> createState() => _RoomSettingsScreenState();
}

class _RoomSettingsScreenState extends ConsumerState<RoomSettingsScreen> {
  RoomOptions? _options;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = ref.watch(roomControllerProvider(widget.roomId)).state;
    if (s != null && _options == null) {
      _options = RoomOptions(
        language: s.room.language,
        categoryIds: s.room.categoryIds,
        totalRounds: s.room.totalRounds,
        durationSeconds: s.room.roundDurationSeconds,
        maxPlayers: s.room.maxPlayers,
      );
    }
    final options = _options;
    return Scaffold(
      appBar: AppBar(title: Text(l.roomSettings)),
      body: options == null
          ? const LoadingView()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                RoomOptionsForm(value: options, showMaxPlayers: false, onChanged: (v) => setState(() => _options = v)),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          try {
                            await ref
                                .read(roomControllerProvider(widget.roomId).notifier)
                                .updateSettings(
                                  language: options.language,
                                  categoryIds: options.categoryIds.isEmpty ? null : options.categoryIds,
                                  totalRounds: options.totalRounds,
                                  duration: options.durationSeconds,
                                );
                            if (context.mounted) context.pop();
                          } catch (e) {
                            if (context.mounted) showSnack(context, friendlyError(context, e), error: true);
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                  child: Text(l.save),
                ),
              ],
            ),
    );
  }
}
