import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/settings.dart';
import '../../../core/domain/game_enums.dart';
import '../../../core/letters/letter_engine.dart';
import '../../../core/vocabulary/vocabulary.dart';
import '../../../shared/widgets/common.dart';
import '../domain/single_player_engine.dart';
import 'single_player_providers.dart';

/// Icon for a category's `icon` field (falls back to a generic icon).
IconData categoryIcon(String name) => switch (name) {
  'public' || 'flag' => Icons.public_rounded,
  'map' => Icons.map_rounded,
  'location_city' => Icons.location_city_rounded,
  'restaurant' || 'fastfood' => Icons.restaurant_rounded,
  'pets' => Icons.pets_rounded,
  'chair' || 'inventory' => Icons.chair_rounded,
  'build' || 'handyman' => Icons.handyman_rounded,
  'local_drink' || 'local_cafe' => Icons.local_cafe_rounded,
  'nutrition' || 'apple' => Icons.apple_rounded,
  'eco' || 'grass' => Icons.eco_rounded,
  'work' || 'badge' => Icons.work_rounded,
  'directions_car' => Icons.directions_car_rounded,
  'sports_soccer' || 'sports' => Icons.sports_soccer_rounded,
  'local_florist' || 'park' => Icons.local_florist_rounded,
  'storefront' || 'sell' => Icons.storefront_rounded,
  'man' || 'boy' => Icons.man_rounded,
  'woman' || 'girl' => Icons.woman_rounded,
  'accessibility' || 'body' => Icons.accessibility_new_rounded,
  _ => Icons.category_rounded,
};

String categoryModeLabel(BuildContext context, CategoryMode m) {
  final l = context.l10n;
  return switch (m) {
    CategoryMode.single => l.categoryModeSingle,
    CategoryMode.multiple => l.categoryModeMultiple,
    CategoryMode.random => l.categoryModeRandom,
    CategoryMode.mixed => l.categoryModeMixed,
  };
}

String letterModeLabel(BuildContext context, LetterMode m) {
  final l = context.l10n;
  return switch (m) {
    LetterMode.fixed => l.letterModeFixed,
    LetterMode.perWord => l.letterModePerWord,
    LetterMode.perRound => l.letterModePerRound,
  };
}

String difficultyLabel(BuildContext context, Difficulty d) {
  final l = context.l10n;
  return switch (d) {
    Difficulty.easy => l.difficultyEasy,
    Difficulty.normal => l.difficultyNormal,
    Difficulty.hard => l.difficultyHard,
  };
}

String setupErrorMessage(BuildContext context, String code) {
  final l = context.l10n;
  return switch (code) {
    'no_category' || 'single_needs_one' => l.noCategorySelected,
    'invalid_duration' => l.invalidDuration,
    'invalid_mini_round' => l.invalidMiniRound,
    _ => l.errorGeneric,
  };
}

/// Categories playable in [language]: not archived and with at least one word.
List<WordCategory> playableCategories(VocabularyBundle bundle, GameLanguage language) => [
  for (final c in bundle.categories)
    if (!c.archived && c.supports(language) && bundle.index.wordCount(c.id, language) > 0) c,
];

class SinglePlayerSetupScreen extends ConsumerStatefulWidget {
  const SinglePlayerSetupScreen({super.key});

  @override
  ConsumerState<SinglePlayerSetupScreen> createState() => _SinglePlayerSetupScreenState();
}

class _SinglePlayerSetupScreenState extends ConsumerState<SinglePlayerSetupScreen> {
  final _custom = TextEditingController();
  bool _resumeChecked = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUnfinished());
  }

  /// Offers to resume a game interrupted by the app being closed. Elapsed
  /// time keeps counting while the app is closed, so an expired game is
  /// finalized with the answers saved so far.
  Future<void> _checkUnfinished() async {
    if (_resumeChecked) return;
    _resumeChecked = true;
    final repo = ref.read(sessionRepositoryProvider);
    final row = await repo.unfinishedSession();
    if (row == null || !mounted) return;
    final now = DateTime.now();
    final deadline = row.startedAt.add(Duration(seconds: row.durationSeconds) + Duration(milliseconds: row.pausedMs));
    if (!now.isBefore(deadline)) {
      await repo.finalizeInterrupted(row, now);
      ref.read(sessionsChangedProvider.notifier).bump();
      return;
    }
    final l = context.l10n;
    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l.resumeGameTitle),
        content: Text(l.resumeGameBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.endGame)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.resume)),
        ],
      ),
    );
    if (!mounted) return;
    if (resume == true) {
      context.push('/single/play', extra: row.id);
    } else {
      await repo.finalizeInterrupted(row, DateTime.now());
      ref.read(sessionsChangedProvider.notifier).bump();
      if (mounted) context.push('/single/result/${row.id}');
    }
  }

  void _start(VocabularyBundle bundle, SinglePlayerSetup setup) {
    final config = setup.toConfig(pauseEnabled: ref.read(settingsProvider).allowPause);
    final problem = config.validate();
    if (problem != null) {
      showSnack(context, setupErrorMessage(context, problem), error: true);
      return;
    }
    context.push('/single/play', extra: config);
  }

  void _quickStart(VocabularyBundle bundle) {
    final setup = ref.read(singlePlayerSetupProvider);
    final pool = playableCategories(bundle, setup.language);
    if (pool.isEmpty) return;
    final notifier = ref.read(singlePlayerSetupProvider.notifier);
    notifier.update(
      (s) => s.copyWith(
        categoryMode: CategoryMode.random,
        categoryIds: [for (final c in pool) c.id],
        letterMode: LetterMode.fixed,
        durationSeconds: 60,
      ),
    );
    _start(bundle, ref.read(singlePlayerSetupProvider));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final vocab = ref.watch(vocabularyProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.singlePlayerSetup),
        actions: [
          IconButton(
            tooltip: l.history,
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/single/history'),
          ),
          IconButton(
            tooltip: l.instructions,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(l.instructions),
                content: SingleChildScrollView(child: Text(l.instructionsBody)),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l.ok))],
              ),
            ),
          ),
        ],
      ),
      body: AsyncView<VocabularyBundle>(
        value: vocab,
        onRetry: () => ref.invalidate(vocabularyProvider),
        builder: (bundle) => _SetupBody(
          bundle: bundle,
          custom: _custom,
          onStart: (setup) => _start(bundle, setup),
          onQuickStart: () => _quickStart(bundle),
        ),
      ),
    );
  }
}

class _SetupBody extends ConsumerWidget {
  const _SetupBody({required this.bundle, required this.custom, required this.onStart, required this.onQuickStart});
  final VocabularyBundle bundle;
  final TextEditingController custom;
  final void Function(SinglePlayerSetup) onStart;
  final VoidCallback onQuickStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = context.localeCode;
    final setup = ref.watch(singlePlayerSetupProvider);
    final n = ref.read(singlePlayerSetupProvider.notifier);
    final categories = playableCategories(bundle, setup.language);
    final available = {for (final c in categories) c.id};
    final selected = setup.categoryIds.where(available.contains).toList();
    final custom = !SinglePlayerConfig.presetDurationsSeconds.contains(setup.durationSeconds);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        OutlinedButton.icon(onPressed: onQuickStart, icon: const Icon(Icons.bolt_rounded), label: Text(l.quickStart)),
        SectionHeader(l.selectLanguage),
        SegmentedButton<GameLanguage>(
          segments: [
            ButtonSegment(value: GameLanguage.en, label: Text(l.english)),
            ButtonSegment(value: GameLanguage.ms, label: Text(l.malay)),
          ],
          selected: {setup.language},
          onSelectionChanged: (s) {
            final lang = s.first;
            final keep = setup.categoryIds
                .where((id) => playableCategories(bundle, lang).any((c) => c.id == id))
                .toList();
            n.update((x) => x.copyWith(language: lang, categoryIds: keep));
          },
        ),
        SectionHeader(l.selectCategory),
        RadioGroup<CategoryMode>(
          groupValue: setup.categoryMode,
          onChanged: (m) => n.setCategoryMode(m!),
          child: Column(
            children: [
              for (final mode in CategoryMode.values)
                RadioListTile<CategoryMode>(
                  value: mode,
                  title: Text(categoryModeLabel(context, mode)),
                  subtitle: Text(switch (mode) {
                    CategoryMode.single => l.categoryModeSingleDesc,
                    CategoryMode.multiple => l.categoryModeMultipleDesc,
                    CategoryMode.random => l.categoryModeRandomDesc,
                    CategoryMode.mixed => l.categoryModeMixedDesc,
                  }),
                  dense: true,
                ),
            ],
          ),
        ),
        SectionHeader(
          l.categories,
          trailing: setup.categoryMode == CategoryMode.single
              ? null
              : TextButton(
                  onPressed: () => n.setCategories(
                    selected.length == categories.length ? const [] : [for (final c in categories) c.id],
                  ),
                  child: Text(selected.length == categories.length ? l.clearSelection : l.selectAll),
                ),
        ),
        Text(l.selectedCount(selected.length), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in categories)
              FilterChip(
                avatar: Icon(categoryIcon(c.icon), size: 18),
                label: Text('${c.name(locale)} (${bundle.index.wordCount(c.id, setup.language)})'),
                selected: selected.contains(c.id),
                onSelected: (_) => n.toggleCategory(c.id),
              ),
          ],
        ),
        SectionHeader(l.selectLetterMode),
        RadioGroup<LetterMode>(
          groupValue: setup.letterMode,
          onChanged: (m) => n.update((x) => x.copyWith(letterMode: m)),
          child: Column(
            children: [
              for (final mode in LetterMode.values)
                RadioListTile<LetterMode>(
                  value: mode,
                  title: Text(letterModeLabel(context, mode)),
                  subtitle: Text(switch (mode) {
                    LetterMode.fixed => l.letterModeFixedDesc,
                    LetterMode.perWord => l.letterModePerWordDesc,
                    LetterMode.perRound => l.letterModePerRoundDesc,
                  }),
                  dense: true,
                ),
            ],
          ),
        ),
        if (setup.letterMode == LetterMode.perRound) ...[
          Text('${l.miniRoundDuration}: ${l.seconds(setup.miniRoundSeconds)}'),
          Slider(
            value: setup.miniRoundSeconds.toDouble(),
            min: 5,
            max: 60,
            divisions: 11,
            label: l.seconds(setup.miniRoundSeconds),
            onChanged: (v) => n.update((x) => x.copyWith(miniRoundSeconds: v.round())),
          ),
        ],
        SectionHeader(l.selectDuration),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in SinglePlayerConfig.presetDurationsSeconds)
              ChoiceChip(
                label: Text(formatDuration(s)),
                selected: setup.durationSeconds == s,
                onSelected: (_) => n.update((x) => x.copyWith(durationSeconds: s)),
              ),
            ChoiceChip(
              label: Text(custom ? '${l.customDuration}: ${formatDuration(setup.durationSeconds)}' : l.customDuration),
              selected: custom,
              onSelected: (_) => _askCustom(context, n),
            ),
          ],
        ),
        SectionHeader(l.selectDifficulty),
        SegmentedButton<Difficulty>(
          segments: [
            for (final d in Difficulty.values) ButtonSegment(value: d, label: Text(difficultyLabel(context, d))),
          ],
          selected: {setup.difficulty},
          onSelectionChanged: (s) => n.update((x) => x.copyWith(difficulty: s.first)),
        ),
        const SizedBox(height: 6),
        Text(
          l.difficultyDesc('${setup.difficulty.multiplier}', switch (setup.difficulty) {
            Difficulty.easy => l.difficultyEasyDetail,
            Difficulty.normal => l.difficultyNormalDetail,
            Difficulty.hard => l.difficultyHardDetail,
          }),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SectionHeader(l.validationPolicy),
        SegmentedButton<ValidationPolicy>(
          segments: [
            ButtonSegment(value: ValidationPolicy.strict, label: Text(l.policyStrict)),
            ButtonSegment(value: ValidationPolicy.practice, label: Text(l.policyPractice)),
          ],
          selected: {setup.policy},
          onSelectionChanged: (s) => n.update((x) => x.copyWith(policy: s.first)),
        ),
        const SizedBox(height: 6),
        Text(
          setup.policy == ValidationPolicy.strict ? l.policyStrictDesc : l.policyPracticeDesc,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(l.disabledLetters),
          subtitle: Text(l.disabledLettersDesc),
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final letter in alphabet)
                  FilterChip(
                    label: Text(letter),
                    selected: setup.disabledLetters.contains(letter),
                    onSelected: (_) => n.toggleLetter(letter),
                    showCheckmark: false,
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => onStart(setup.copyWith(categoryIds: selected)),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(l.startGame),
        ),
      ],
    );
  }

  Future<void> _askCustom(BuildContext context, SinglePlayerSetupController n) async {
    final l = context.l10n;
    custom.text = '';
    final seconds = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.customDuration),
        content: TextField(
          controller: custom,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(helperText: l.customDurationHint, suffixText: 's'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(custom.text)), child: Text(l.ok)),
        ],
      ),
    );
    if (seconds == null) return;
    if (seconds < SinglePlayerConfig.minDurationSeconds || seconds > SinglePlayerConfig.maxDurationSeconds) {
      if (context.mounted) showSnack(context, l.invalidDuration, error: true);
      return;
    }
    n.update((x) => x.copyWith(durationSeconds: seconds));
  }
}
