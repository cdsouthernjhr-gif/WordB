import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/domain/game_enums.dart';
import '../../../services/database/app_database.dart';
import '../../../shared/widgets/common.dart';
import '../data/session_repository.dart';
import 'single_player_providers.dart';
import 'single_player_setup_screen.dart' show categoryModeLabel, difficultyLabel, letterModeLabel;

String _signed(int v) => v > 0 ? '+$v' : '$v';

class _ResultData {
  const _ResultData(this.summary, this.answers, this.best);
  final SessionSummary summary;
  final List<AnswerRow> answers;
  final SessionSummary? best;
}

final _resultProvider = FutureProvider.family<_ResultData?, String>((ref, id) async {
  ref.watch(sessionsChangedProvider);
  final repo = ref.watch(sessionRepositoryProvider);
  final row = await repo.session(id);
  if (row == null) return null;
  final summary = SessionSummary(row);
  final answers = await repo.answersOf(id);
  final best = await repo.personalBest(durationSeconds: row.durationSeconds);
  return _ResultData(summary, answers, best);
});

String verificationLabel(BuildContext context, String verification) {
  final l = context.l10n;
  return switch (verification) {
    'server_rechecked' => l.verificationRechecked,
    'server_mismatch' => l.verificationMismatch,
    _ => l.verificationLocal,
  };
}

String rejectionReason(BuildContext context, String status) {
  final l = context.l10n;
  return switch (status) {
    'invalid_letter' => l.reason_invalid_letter,
    'invalid_category' => l.reason_invalid_category,
    'unknown_pending_review' => l.reason_unknown_pending_review,
    'duplicate' => l.reason_duplicate,
    'empty' => l.reason_empty,
    _ => l.reason_malformed,
  };
}

class SinglePlayerResultScreen extends ConsumerWidget {
  const SinglePlayerResultScreen({super.key, required this.sessionId});
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.results),
        leading: IconButton(icon: const Icon(Icons.home_rounded), onPressed: () => context.go('/home')),
      ),
      body: AsyncView<_ResultData?>(
        value: ref.watch(_resultProvider(sessionId)),
        builder: (data) => data == null ? ErrorView(error: l.errorGeneric) : _ResultBody(data: data),
      ),
    );
  }
}

class _ResultBody extends ConsumerWidget {
  const _ResultBody({required this.data});
  final _ResultData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = context.localeCode;
    final s = data.summary;
    final row = s.row;
    final bundle = ref.watch(vocabularyProvider).value;
    String catName(String? id) => id == null ? '-' : (bundle?.category(id)?.name(locale) ?? '?');

    final accepted = data.answers.where((a) => a.status == 'valid' || a.status == 'provisional').toList();
    final rejected = data.answers.where((a) => a.status != 'valid' && a.status != 'provisional').toList();
    final best = data.best;
    final isNewBest = !s.isPractice && best != null && best.row.id == row.id && row.finalScore > 0;
    final categories = s.categoryIds.map(catName).join(', ');
    final elapsed = row.elapsedMs ~/ 1000;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(l.finalScore, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  '${row.finalScore}',
                  key: const Key('finalScore'),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(l.scoreBreakdown(row.basePoints, '×${row.multiplier}', row.finalScore)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.verified_outlined, size: 18),
                      label: Text(verificationLabel(context, row.verification)),
                    ),
                    if (s.isPractice)
                      Chip(label: Text(l.practiceLabel), backgroundColor: AppTheme.warning.withValues(alpha: .2)),
                  ],
                ),
                if (isNewBest)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l.newPersonalBest,
                      style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                  )
                else if (best != null && !s.isPractice)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l.bestComparison(best.row.finalScore, _signed(row.finalScore - best.row.finalScore))),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            StatTile(label: l.totalValidWords, value: '${row.acceptedCount + row.provisionalCount}'),
            StatTile(label: l.uniqueWords, value: '${row.acceptedCount}'),
            StatTile(label: l.provisionalWords, value: '${row.provisionalCount}'),
            StatTile(label: l.invalidAttempts, value: '${row.invalidCount}'),
            StatTile(label: l.duplicateAttempts, value: '${row.duplicateCount}'),
            StatTile(label: l.accuracy, value: '${(s.accuracy * 100).round()}%'),
            StatTile(label: l.gameDuration, value: formatDuration(elapsed)),
            StatTile(label: l.selectDifficulty, value: difficultyLabel(context, Difficulty.fromWire(row.difficulty))),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(title: Text(l.category), subtitle: Text(categories)),
              ListTile(
                title: Text(l.selectCategory),
                subtitle: Text(categoryModeLabel(context, CategoryMode.fromWire(row.categoryMode))),
              ),
              ListTile(
                title: Text(l.selectLetterMode),
                subtitle: Text(letterModeLabel(context, LetterMode.fromWire(row.letterMode))),
              ),
            ],
          ),
        ),
        SectionHeader(l.letterHistory),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final span in s.spans) Chip(label: Text('${span.letter}  ${formatDuration(span.start.inSeconds)}')),
          ],
        ),
        SectionHeader(l.acceptedWords),
        if (accepted.isEmpty) Text('—', style: Theme.of(context).textTheme.bodyMedium),
        for (final a in accepted)
          ListTile(
            dense: true,
            leading: CircleAvatar(radius: 14, child: Text(a.letter)),
            title: Text(a.rawAnswer.trim()),
            subtitle: Text([catName(a.categoryId), if (a.status == 'provisional') l.provisionalLabel].join(' · ')),
            trailing: Text('+${a.points}'),
          ),
        SectionHeader(l.rejectedWords),
        if (rejected.isEmpty) Text('—', style: Theme.of(context).textTheme.bodyMedium),
        for (final a in rejected)
          ListTile(
            dense: true,
            leading: const Icon(Icons.close_rounded, color: AppTheme.danger),
            title: Text(a.rawAnswer.trim()),
            subtitle: Text(rejectionReason(context, a.status)),
          ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => context.pushReplacement('/single'),
          icon: const Icon(Icons.replay_rounded),
          label: Text(l.playAgain),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => SharePlus.instance.share(
            ShareParams(
              text: l.shareResultText(
                row.finalScore,
                categories,
                s.letters.join(', '),
                row.acceptedCount + row.provisionalCount,
              ),
            ),
          ),
          icon: const Icon(Icons.share_rounded),
          label: Text(l.share),
        ),
      ],
    );
  }
}

class SinglePlayerHistoryScreen extends ConsumerStatefulWidget {
  const SinglePlayerHistoryScreen({super.key});

  @override
  ConsumerState<SinglePlayerHistoryScreen> createState() => _SinglePlayerHistoryScreenState();
}

class _SinglePlayerHistoryScreenState extends ConsumerState<SinglePlayerHistoryScreen> {
  GameLanguage? _language;
  String? _categoryId;
  int? _duration;
  int? _days;
  DateTime? _from;

  SessionFilter get _filter =>
      SessionFilter(language: _language, categoryId: _categoryId, durationSeconds: _duration, from: _from);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = context.localeCode;
    final bundle = ref.watch(vocabularyProvider).value;
    final history = ref.watch(sessionHistoryProvider(_filter));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.singlePlayerHistory),
        actions: [
          IconButton(
            tooltip: l.personalBest,
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => context.push('/single/best'),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _Drop<GameLanguage?>(
                  value: _language,
                  items: {null: l.allLanguages, GameLanguage.en: l.english, GameLanguage.ms: l.malay},
                  onChanged: (v) => setState(() => _language = v),
                ),
                _Drop<String?>(
                  value: _categoryId,
                  items: {null: l.allCategories, for (final c in bundle?.categories ?? const []) c.id: c.name(locale)},
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
                _Drop<int?>(
                  value: _duration,
                  items: {
                    null: l.allDurations,
                    for (final s in const [30, 60, 90, 120, 180, 300]) s: formatDuration(s),
                  },
                  onChanged: (v) => setState(() => _duration = v),
                ),
                _Drop<int?>(
                  value: _days,
                  items: {null: l.allTime, 7: l.last7Days, 30: l.last30Days},
                  onChanged: (v) => setState(() {
                    _days = v;
                    _from = v == null ? null : DateTime.now().subtract(Duration(days: v));
                  }),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<SessionSummary>>(
              value: history,
              builder: (items) => items.isEmpty
                  ? Center(child: Text(l.noGamesYet))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) => SessionTile(summary: items[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Drop<T> extends StatelessWidget {
  const _Drop({required this.value, required this.items, required this.onChanged});
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: DropdownButton<T>(
      value: value,
      underline: const SizedBox.shrink(),
      items: [for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
      onChanged: (v) => onChanged(v as T),
    ),
  );
}

class SessionTile extends ConsumerWidget {
  const SessionTile({super.key, required this.summary});
  final SessionSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = context.localeCode;
    final bundle = ref.watch(vocabularyProvider).value;
    final row = summary.row;
    final date = row.completedAt ?? row.startedAt;
    final cats = summary.categoryIds.map((id) => bundle?.category(id)?.name(locale) ?? '?').join(', ');
    return ListTile(
      leading: CircleAvatar(child: Text(summary.letters.isEmpty ? '?' : summary.letters.first)),
      title: Text('${row.finalScore} · $cats', maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          MaterialLocalizations.of(context).formatShortDate(date.toLocal()),
          formatDuration(row.durationSeconds),
          '${l.words}: ${row.acceptedCount + row.provisionalCount}',
          if (summary.isPractice) l.practiceLabel,
          verificationLabel(context, row.verification),
        ].join(' · '),
      ),
      onTap: () => context.push('/single/result/${row.id}'),
    );
  }
}

class PersonalBestScreen extends ConsumerWidget {
  const PersonalBestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final history = ref.watch(sessionHistoryProvider(const SessionFilter()));
    return Scaffold(
      appBar: AppBar(title: Text(l.personalBest)),
      body: AsyncView<List<SessionSummary>>(
        value: history,
        builder: (items) {
          final strict = items.where((s) => !s.isPractice).toList();
          if (strict.isEmpty) return Center(child: Text(l.noGamesYet));
          // Best per duration.
          final best = <int, SessionSummary>{};
          for (final s in strict) {
            final d = s.row.durationSeconds;
            if (best[d] == null || s.row.finalScore > best[d]!.row.finalScore) best[d] = s;
          }
          final overall = strict.reduce((a, b) => a.row.finalScore >= b.row.finalScore ? a : b);
          final durations = best.keys.toList()..sort();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.emoji_events_rounded, color: AppTheme.accent, size: 40),
                  title: Text(l.highestScore),
                  subtitle: Text(verificationLabel(context, overall.row.verification)),
                  trailing: Text('${overall.row.finalScore}', style: Theme.of(context).textTheme.headlineSmall),
                  onTap: () => context.push('/single/result/${overall.row.id}'),
                ),
              ),
              SectionHeader(l.bestDuration),
              for (final d in durations)
                ListTile(
                  title: Text(formatDuration(d)),
                  trailing: Text('${best[d]!.row.finalScore}'),
                  onTap: () => context.push('/single/result/${best[d]!.row.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
