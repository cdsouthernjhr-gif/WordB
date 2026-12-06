import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/settings.dart';
import '../../../core/vocabulary/vocabulary.dart';
import '../../../shared/widgets/common.dart';
import '../../authentication/data/auth_repository.dart';
import '../../single_player/presentation/single_player_setup_screen.dart' show categoryIcon;
import '../data/multiplayer_repository.dart';

/// Identity used in rooms: server profile first, then local settings.
({String name, String avatar}) playerIdentity(WidgetRef ref) {
  final profile = ref.read(profileProvider).value;
  final settings = ref.read(settingsProvider);
  final name = profile?.displayName ?? settings.displayName;
  return (name: name.trim().isEmpty ? 'Player' : name.trim(), avatar: profile?.avatar ?? settings.avatar);
}

/// Categories that exist on the server: defaults (same deterministic ids on
/// both sides) and the player's own synced categories.
List<WordCategory> roomCategories(VocabularyBundle bundle, String? userId) => [
  for (final c in bundle.categories)
    if (!c.archived && (c.isDefault || (userId != null && c.ownerId == userId))) c,
];

class _RequiresOnline extends ConsumerWidget {
  const _RequiresOnline({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (ref.watch(supabaseClientProvider) == null) return Center(child: Text(l.serverNotConfigured));
    if (ref.watch(currentUserProvider) == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.notSignedIn),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.push('/login', extra: '/mp'),
              child: Text(l.login),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        const OfflineBanner(),
        Expanded(child: child),
      ],
    );
  }
}

class MultiplayerHomeScreen extends ConsumerWidget {
  const MultiplayerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final online = ref.watch(isOnlineProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.multiplayerMode), actions: const [ConnectivityBadge()]),
      body: _RequiresOnline(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FilledButton.icon(
              onPressed: online ? () => context.push('/mp/create') : null,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.createRoom),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: online ? () => context.push('/mp/join') : null,
              icon: const Icon(Icons.login_rounded),
              label: Text(l.joinRoom),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.scoringRules, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(l.scoringRulesBody),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: Text(l.multiplayerHistory),
              onTap: () => context.push('/history'),
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events_rounded),
              title: Text(l.globalLeaderboard),
              onTap: () => context.push('/leaderboard'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Room options shared by create and settings screens.
class RoomOptions {
  const RoomOptions({
    this.language = 'mixed',
    this.categoryIds = const [],
    this.totalRounds = 5,
    this.durationSeconds = 30,
    this.maxPlayers = 10,
  });
  final String language;
  final List<String> categoryIds;
  final int totalRounds;
  final int durationSeconds;
  final int maxPlayers;

  RoomOptions copyWith({
    String? language,
    List<String>? categoryIds,
    int? totalRounds,
    int? durationSeconds,
    int? maxPlayers,
  }) => RoomOptions(
    language: language ?? this.language,
    categoryIds: categoryIds ?? this.categoryIds,
    totalRounds: totalRounds ?? this.totalRounds,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    maxPlayers: maxPlayers ?? this.maxPlayers,
  );
}

class RoomOptionsForm extends ConsumerWidget {
  const RoomOptionsForm({super.key, required this.value, required this.onChanged, this.showMaxPlayers = true});
  final RoomOptions value;
  final ValueChanged<RoomOptions> onChanged;
  final bool showMaxPlayers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = context.localeCode;
    final bundle = ref.watch(vocabularyProvider).value;
    final cats = bundle == null ? const <WordCategory>[] : roomCategories(bundle, ref.watch(currentUserProvider)?.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.roomLanguage),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'en', label: Text(l.english)),
            ButtonSegment(value: 'ms', label: Text(l.malay)),
            ButtonSegment(value: 'mixed', label: Text(l.mixedLanguages)),
          ],
          selected: {value.language},
          onSelectionChanged: (s) => onChanged(value.copyWith(language: s.first)),
        ),
        SectionHeader('${l.rounds}: ${value.totalRounds}'),
        Slider(
          value: value.totalRounds.toDouble(),
          min: 1,
          max: 20,
          divisions: 19,
          label: '${value.totalRounds}',
          onChanged: (v) => onChanged(value.copyWith(totalRounds: v.round())),
        ),
        SectionHeader('${l.roundDuration}: ${l.seconds(value.durationSeconds)}'),
        Slider(
          value: value.durationSeconds.toDouble(),
          min: 10,
          max: 120,
          divisions: 22,
          label: l.seconds(value.durationSeconds),
          onChanged: (v) => onChanged(value.copyWith(durationSeconds: v.round())),
        ),
        if (showMaxPlayers) ...[
          SectionHeader('${l.maxPlayers}: ${value.maxPlayers}'),
          Slider(
            value: value.maxPlayers.toDouble(),
            min: 2,
            max: 10,
            divisions: 8,
            label: '${value.maxPlayers}',
            onChanged: (v) => onChanged(value.copyWith(maxPlayers: v.round())),
          ),
        ],
        SectionHeader(
          l.categories,
          trailing: TextButton(
            onPressed: () => onChanged(value.copyWith(categoryIds: const [])),
            child: Text(l.allCategories),
          ),
        ),
        Text(
          value.categoryIds.isEmpty ? l.allCategories : l.selectedCount(value.categoryIds.length),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in cats)
              FilterChip(
                avatar: Icon(categoryIcon(c.icon), size: 18),
                label: Text(c.name(locale)),
                selected: value.categoryIds.contains(c.id),
                onSelected: (on) => onChanged(
                  value.copyWith(
                    categoryIds: on ? [...value.categoryIds, c.id] : value.categoryIds.where((x) => x != c.id).toList(),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});
  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  RoomOptions _options = const RoomOptions();
  bool _busy = false;

  Future<void> _create() async {
    setState(() => _busy = true);
    try {
      final me = playerIdentity(ref);
      final room = await ref
          .read(multiplayerRepositoryProvider)
          .createRoom(
            displayName: me.name,
            avatar: me.avatar,
            language: _options.language,
            categoryIds: _options.categoryIds,
            totalRounds: _options.totalRounds,
            roundDurationSeconds: _options.durationSeconds,
            maxPlayers: _options.maxPlayers,
          );
      if (mounted) context.pushReplacement('/mp/room/${room.roomId}');
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.createRoom)),
      body: _RequiresOnline(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            RoomOptionsForm(value: _options, onChanged: (v) => setState(() => _options = v)),
            const SizedBox(height: 24),
            FilledButton(onPressed: _busy ? null : _create, child: Text(l.createRoom)),
          ],
        ),
      ),
    );
  }
}

class JoinRoomScreen extends ConsumerStatefulWidget {
  const JoinRoomScreen({super.key, this.initialCode});
  final String? initialCode;
  @override
  ConsumerState<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends ConsumerState<JoinRoomScreen> {
  late final _code = TextEditingController(text: widget.initialCode ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final code = _code.text.trim().toUpperCase();
    if (!RegExp(r'^[A-Z2-9]{6}$').hasMatch(code)) {
      showSnack(context, context.l10n.roomNotFound, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final me = playerIdentity(ref);
      final roomId = await ref.read(multiplayerRepositoryProvider).joinRoom(code, me.name, me.avatar);
      if (mounted) context.pushReplacement('/mp/room/$roomId');
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.joinRoom)),
      body: _RequiresOnline(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              key: const Key('roomCodeField'),
              controller: _code,
              autofocus: true,
              maxLength: 6,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontSize: 32, letterSpacing: 8, fontWeight: FontWeight.w700),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[A-Za-z2-9]')),
                TextInputFormatter.withFunction((o, n) => n.copyWith(text: n.text.toUpperCase())),
              ],
              decoration: InputDecoration(labelText: l.roomCode, helperText: l.roomCodeHint),
              onSubmitted: (_) => _join(),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _busy ? null : _join, child: Text(l.join)),
          ],
        ),
      ),
    );
  }
}
