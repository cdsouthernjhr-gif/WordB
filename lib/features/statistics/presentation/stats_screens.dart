import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/domain/game_enums.dart';
import '../../../shared/widgets/common.dart';
import '../../multiplayer/data/multiplayer_repository.dart';
import '../../multiplayer/domain/room_state.dart';
import '../../multiplayer/presentation/room_screen.dart' show LeaderboardList;
import '../../single_player/data/session_repository.dart';
import '../../single_player/presentation/single_player_providers.dart';
import '../../single_player/presentation/single_player_result_screens.dart' show SessionTile;

final _mpStatsProvider = FutureProvider<Map<String, dynamic>?>((ref) {
  if (ref.watch(currentUserProvider) == null || ref.watch(supabaseClientProvider) == null) return null;
  return ref.watch(multiplayerRepositoryProvider).myStatistics();
});

final _mpHistoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  if (ref.watch(currentUserProvider) == null || ref.watch(supabaseClientProvider) == null) return const [];
  return ref.watch(multiplayerRepositoryProvider).myGameHistory();
});

final _globalLeaderboardProvider = FutureProvider.family<List<LeaderboardEntry>, String>((ref, scope) {
  if (ref.watch(currentUserProvider) == null || ref.watch(supabaseClientProvider) == null) return const [];
  return ref.watch(multiplayerRepositoryProvider).leaderboard(scope);
});

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.signInForOnlineStats, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => context.push('/login'), child: Text(context.l10n.login)),
        ],
      ),
    ),
  );
}

Widget _grid(List<Widget> tiles) => GridView.count(
  crossAxisCount: 2,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  childAspectRatio: 2.2,
  mainAxisSpacing: 8,
  crossAxisSpacing: 8,
  children: tiles,
);

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});
  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  GameLanguage? _language;
  int? _duration;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = context.localeCode;
    final bundle = ref.watch(vocabularyProvider).value;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.statistics),
          bottom: TabBar(
            tabs: [
              Tab(text: l.singlePlayerStats),
              Tab(text: l.multiplayerStats),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final lang in [null, GameLanguage.en, GameLanguage.ms])
                      ChoiceChip(
                        label: Text(lang == null ? l.allLanguages : (lang == GameLanguage.en ? l.english : l.malay)),
                        selected: _language == lang,
                        onSelected: (_) => setState(() => _language = lang),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final d in [null, 30, 60, 90, 120, 180, 300])
                      ChoiceChip(
                        label: Text(d == null ? l.allDurations : formatDuration(d)),
                        selected: _duration == d,
                        onSelected: (_) => setState(() => _duration = d),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                AsyncView<SinglePlayerStats>(
                  value: ref.watch(
                    singlePlayerStatsProvider(SessionFilter(language: _language, durationSeconds: _duration)),
                  ),
                  builder: (s) => _grid([
                    StatTile(label: l.totalSessions, value: '${s.totalSessions}'),
                    StatTile(label: l.personalBest, value: '${s.personalBest}'),
                    StatTile(label: l.totalAccepted, value: '${s.totalAccepted}'),
                    StatTile(label: l.averageAccuracy, value: '${(s.averageAccuracy * 100).round()}%'),
                    StatTile(
                      label: l.bestCategory,
                      value: s.bestCategoryId == null
                          ? '-'
                          : (bundle?.category(s.bestCategoryId!)?.name(locale) ?? '-'),
                    ),
                    StatTile(label: l.bestLetter, value: s.bestLetter ?? '-'),
                    StatTile(
                      label: l.bestDuration,
                      value: s.bestDurationSeconds == null ? '-' : formatDuration(s.bestDurationSeconds!),
                    ),
                    StatTile(label: l.totalPlayTime, value: formatDuration(s.totalPlaySeconds)),
                  ]),
                ),
              ],
            ),
            ref.watch(currentUserProvider) == null
                ? const _SignInPrompt()
                : AsyncView<Map<String, dynamic>?>(
                    value: ref.watch(_mpStatsProvider),
                    onRetry: () => ref.invalidate(_mpStatsProvider),
                    builder: (s) {
                      int v(String k) => (s?[k] as num?)?.toInt() ?? 0;
                      final games = v('mp_games');
                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _grid([
                            StatTile(label: l.totalGames, value: '$games'),
                            StatTile(label: l.wins, value: '${v('mp_wins')}'),
                            StatTile(label: l.totalPoints, value: '${v('mp_total_points')}'),
                            StatTile(
                              label: l.averageScore,
                              value: games == 0 ? '0' : (v('mp_total_points') / games).toStringAsFixed(1),
                            ),
                            StatTile(label: l.highestScore, value: '${v('mp_highest_score')}'),
                            StatTile(label: l.uniqueAnswers, value: '${v('mp_unique_answers')}'),
                            StatTile(label: l.duplicateAnswers, value: '${v('mp_duplicate_answers')}'),
                            StatTile(label: l.rounds, value: '${v('mp_rounds_played')}'),
                          ]),
                        ],
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final signedIn = ref.watch(currentUserProvider) != null;
    final configured = ref.watch(supabaseClientProvider) != null;
    Widget board(String scope) {
      if (!configured) return Center(child: Text(l.serverNotConfigured));
      if (!signedIn) return const _SignInPrompt();
      return RefreshIndicator(
        onRefresh: () => ref.refresh(_globalLeaderboardProvider(scope).future),
        child: AsyncView<List<LeaderboardEntry>>(
          value: ref.watch(_globalLeaderboardProvider(scope)),
          onRetry: () => ref.invalidate(_globalLeaderboardProvider(scope)),
          builder: (entries) => ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (scope == 'global_sp')
                Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.leaderboardVerifiedNote)),
              if (entries.isEmpty) Center(child: Text(l.noGamesYet)),
              LeaderboardList(entries: entries, highlightUserId: ref.watch(currentUserProvider)?.id),
            ],
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.globalLeaderboard),
          bottom: TabBar(
            tabs: [
              Tab(text: l.multiplayerMode),
              Tab(text: l.singlePlayerMode),
            ],
          ),
        ),
        body: TabBarView(children: [board('global_mp'), board('global_sp')]),
      ),
    );
  }
}

class GameHistoryScreen extends ConsumerWidget {
  const GameHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.history),
          bottom: TabBar(
            tabs: [
              Tab(text: l.singlePlayerMode),
              Tab(text: l.multiplayerMode),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            AsyncView<List<SessionSummary>>(
              value: ref.watch(sessionHistoryProvider(const SessionFilter())),
              builder: (items) => items.isEmpty
                  ? Center(child: Text(l.noGamesYet))
                  : ListView(children: [for (final s in items) SessionTile(summary: s)]),
            ),
            ref.watch(currentUserProvider) == null
                ? const _SignInPrompt()
                : AsyncView<List<Map<String, dynamic>>>(
                    value: ref.watch(_mpHistoryProvider),
                    onRetry: () => ref.invalidate(_mpHistoryProvider),
                    builder: (rows) => rows.isEmpty
                        ? Center(child: Text(l.noGamesYet))
                        : ListView(
                            children: [
                              for (final r in rows)
                                ListTile(
                                  leading: CircleAvatar(child: Text('${r['rank']}')),
                                  title: Text('${r['final_score']} · ${l.rankValue(r['rank'] as int)}'),
                                  subtitle: Text(
                                    [
                                      MaterialLocalizations.of(context)
                                          .formatShortDate(DateTime.parse(r['finished_at'] as String).toLocal()),
                                      l.playersCount(r['player_count'] as int, r['player_count'] as int),
                                      '${l.uniqueAnswers}: ${r['unique_answers']}',
                                    ].join(' · '),
                                  ),
                                  trailing: (r['is_winner'] as bool? ?? false)
                                      ? const Icon(Icons.emoji_events_rounded)
                                      : null,
                                ),
                            ],
                          ),
                  ),
          ],
        ),
      ),
    );
  }
}
