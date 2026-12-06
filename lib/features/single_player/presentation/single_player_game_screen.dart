import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/settings.dart';
import '../../../app/theme.dart';
import '../../../core/domain/game_enums.dart';
import '../../../core/time/game_clock.dart';
import '../../../services/database/app_database.dart';
import '../../../services/sync/sync_coordinator.dart';
import '../../../shared/widgets/common.dart';
import '../data/session_repository.dart';
import '../domain/single_player_engine.dart';
import 'single_player_providers.dart';

/// Rebuilds an engine for a session that was interrupted (app closed).
SinglePlayerEngine restoreEngine(
  SessionRow row,
  List<AnswerRow> answers,
  VocabularyBundle bundle, {
  TimeSource? source,
}) {
  final config = SinglePlayerConfig(
    language: GameLanguage.fromWire(row.language),
    categoryMode: CategoryMode.fromWire(row.categoryMode),
    categoryIds: (jsonDecode(row.categoryIdsJson) as List).cast<String>(),
    letterMode: LetterMode.fromWire(row.letterMode),
    duration: Duration(seconds: row.durationSeconds),
    miniRoundDuration: Duration(seconds: row.miniRoundSeconds ?? 20),
    difficulty: Difficulty.fromWire(row.difficulty),
    policy: ValidationPolicy.fromWire(row.validationPolicy),
    pauseEnabled: row.pauseEnabled,
  );
  return SinglePlayerEngine(
    config: config,
    vocabulary: bundle.index,
    letterProfiles: bundle.letterProfiles,
    sessionId: row.id,
    timer: GameTimer(
      source: source ?? SystemTimeSource(),
      duration: config.duration,
      startedAt: row.startedAt,
      restoredElapsed: Duration(milliseconds: row.elapsedMs),
      restoredPaused: Duration(milliseconds: row.pausedMs),
      restoredPauseCount: row.pauseCount,
      pauseEnabled: row.pauseEnabled,
    ),
    restoredSpans: decodeSpans(row.lettersJson),
    restoredAnswers: [
      for (final a in answers)
        SessionAnswer(
          id: a.id,
          raw: a.rawAnswer,
          normalized: a.normalized,
          identity: a.identity,
          letter: a.letter,
          categoryId: a.categoryId,
          status: AnswerStatus.fromWire(a.status),
          points: a.points,
          offset: Duration(milliseconds: a.offsetMs),
        ),
    ],
  );
}

/// Plays one session. [start] is either a new [SinglePlayerConfig] or the id
/// of an interrupted session to resume.
class SinglePlayerGameScreen extends ConsumerStatefulWidget {
  const SinglePlayerGameScreen({super.key, required this.start, this.timeSource});
  final Object? start;
  final TimeSource? timeSource;

  @override
  ConsumerState<SinglePlayerGameScreen> createState() => _SinglePlayerGameScreenState();
}

class _SinglePlayerGameScreenState extends ConsumerState<SinglePlayerGameScreen> with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _focus = FocusNode();
  SinglePlayerEngine? _engine;
  Object? _error;
  Timer? _ticker;
  Timer? _checkpointTimer;
  SubmitOutcome? _last;
  bool _finishing = false;
  String? _shownLetter;
  late final SessionRepository _repo = ref.read(sessionRepositoryProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    try {
      final bundle = await ref.read(vocabularyProvider.future);
      final repo = _repo;
      final start = widget.start;
      SinglePlayerEngine engine;
      if (start is SinglePlayerConfig) {
        engine = SinglePlayerEngine(
          config: start,
          vocabulary: bundle.index,
          letterProfiles: bundle.letterProfiles,
          timer: GameTimer(
            source: widget.timeSource ?? SystemTimeSource(),
            duration: start.duration,
            startedAt: (widget.timeSource ?? SystemTimeSource()).now(),
            pauseEnabled: start.pauseEnabled,
          ),
        );
        final settings = ref.read(settingsProvider);
        await repo.start(engine, guestId: settings.guestId, userId: ref.read(currentUserProvider)?.id);
      } else if (start is String) {
        final row = await repo.session(start);
        if (row == null || row.status != 'in_progress') throw const WordBattleException('SESSION_NOT_FOUND');
        engine = restoreEngine(row, await repo.answersOf(start), bundle, source: widget.timeSource);
      } else {
        throw const WordBattleException('SESSION_NOT_FOUND');
      }
      if (!mounted) return;
      setState(() {
        _engine = engine;
        _shownLetter = engine.currentLetter;
      });
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
      _checkpointTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkpoint());
      _focus.requestFocus();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _tick() {
    final engine = _engine;
    if (engine == null || !mounted) return;
    if (engine.isOver) {
      _finish();
      return;
    }
    final letter = engine.currentLetter;
    if (letter != _shownLetter) {
      _shownLetter = letter;
      GameFeedback.tick(ref);
    }
    setState(() {});
  }

  Future<void> _checkpoint() async {
    final engine = _engine;
    if (engine == null || _finishing) return;
    await _repo.checkpoint(engine);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // Time keeps running in the background (wall clock); save progress.
      _checkpoint();
    } else if (state == AppLifecycleState.resumed) {
      _tick();
    }
  }

  Future<void> _finish() async {
    final engine = _engine;
    if (engine == null || _finishing) return;
    _finishing = true;
    _ticker?.cancel();
    _checkpointTimer?.cancel();
    engine.timer.resume();
    await _repo.complete(engine);
    ref.read(sessionsChangedProvider.notifier).bump();
    // Best effort upload; offline sessions stay queued.
    unawaited(ref.read(syncCoordinatorProvider).syncNow());
    if (mounted) context.pushReplacement('/single/result/${engine.sessionId}');
  }

  void _submit() {
    final engine = _engine;
    if (engine == null) return;
    final outcome = engine.submit(_input.text);
    if (outcome.block == SubmitBlock.timeUp) {
      _finish();
      return;
    }
    if (outcome.block != SubmitBlock.none) return;
    _input.clear();
    _focus.requestFocus();
    outcome.accepted ? GameFeedback.success(ref) : GameFeedback.error(ref);
    setState(() => _last = outcome);
    _checkpoint();
  }

  Future<void> _confirmQuit() async {
    final l = context.l10n;
    final quit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.quitGameTitle),
        content: Text(l.quitGameBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.quit)),
        ],
      ),
    );
    if (quit == true) await _finish();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _checkpointTimer?.cancel();
    final engine = _engine;
    if (engine != null && !_finishing) {
      // Leaving without finishing: keep the session resumable.
      _repo.checkpoint(engine);
    }
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final engine = _engine;
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: _error!),
      );
    }
    if (engine == null) return const Scaffold(body: LoadingView());

    final timer = engine.timer;
    final paused = timer.isPaused;
    final bundle = ref.watch(vocabularyProvider).value;
    final locale = context.localeCode;
    final categoryNames = [for (final id in engine.currentCategoryIds) bundle?.category(id)?.name(locale) ?? '?']
        .join(' · ');
    final miniLeft = engine.miniRoundRemaining;
    final accepted = engine.answers.where((a) => a.status.isAccepted).toList().reversed.toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: _confirmQuit, tooltip: l.quit),
          title: Text('${l.score}: ${engine.score.finalScore}'),
          actions: [
            if (engine.config.pauseEnabled)
              IconButton(
                tooltip: paused ? l.resume : l.pause,
                icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                onPressed: paused
                    ? () => setState(timer.resume)
                    : (timer.canPause ? () => setState(() => timer.pause()) : null),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (engine.config.policy == ValidationPolicy.practice)
                Container(
                  width: double.infinity,
                  color: AppTheme.warning.withValues(alpha: 0.2),
                  padding: const EdgeInsets.all(6),
                  child: Text(l.practiceLabel, textAlign: TextAlign.center),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CountdownRing(remaining: timer.remaining, total: timer.duration, size: 96),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.category, style: Theme.of(context).textTheme.labelMedium),
                          Text(categoryNames, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text('${l.words}: ${engine.confirmedCount + engine.provisionalCount}'),
                          if (miniLeft != null) Text(l.nextLetterIn(miniLeft.inSeconds + 1)),
                        ],
                      ),
                    ),
                    LetterTile(letter: engine.currentLetter, size: 88, hidden: paused),
                  ],
                ),
              ),
              if (paused)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l.paused, style: Theme.of(context).textTheme.headlineSmall),
                        Text(l.pausesLeft(timer.pausePolicy.maxPauses - timer.pauseCount)),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: () => setState(timer.resume), child: Text(l.resume)),
                      ],
                    ),
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    key: const Key('answerField'),
                    controller: _input,
                    focusNode: _focus,
                    maxLength: 60,
                    textInputAction: TextInputAction.send,
                    textCapitalization: TextCapitalization.words,
                    autocorrect: false,
                    enableSuggestions: false,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      hintText: l.typeAWord(engine.currentLetter),
                      counterText: '',
                      suffixIcon: IconButton(
                        key: const Key('submitButton'),
                        icon: const Icon(Icons.send_rounded),
                        onPressed: _submit,
                        tooltip: l.submit,
                      ),
                    ),
                  ),
                ),
                _FeedbackLine(outcome: _last),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: accepted.length,
                    itemBuilder: (context, i) {
                      final a = accepted[i];
                      final provisional = a.status == AnswerStatus.provisional;
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(radius: 14, child: Text(a.letter)),
                        title: Text(a.raw.trim()),
                        subtitle: provisional ? Text(l.provisionalLabel) : null,
                        trailing: Text('+${a.points}'),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackLine extends StatelessWidget {
  const _FeedbackLine({required this.outcome});
  final SubmitOutcome? outcome;

  @override
  Widget build(BuildContext context) {
    final answer = outcome?.answer;
    if (answer == null) return const SizedBox(height: 28);
    final l = context.l10n;
    final word = answer.raw.trim();
    final (text, color) = switch (answer.status) {
      AnswerStatus.valid => (l.feedbackValid(word, answer.points), AppTheme.success),
      AnswerStatus.provisional => (l.feedbackProvisional(word), AppTheme.warning),
      AnswerStatus.duplicate => (l.feedbackDuplicate(word), AppTheme.danger),
      AnswerStatus.invalidLetter => (l.feedbackInvalidLetter(answer.letter), AppTheme.danger),
      AnswerStatus.invalidCategory => (l.feedbackInvalidCategory(word), AppTheme.danger),
      AnswerStatus.unknownPendingReview => (l.feedbackUnknown(word), AppTheme.danger),
      AnswerStatus.empty || AnswerStatus.malformed => (l.feedbackMalformed, AppTheme.danger),
    };
    return SizedBox(
      height: 28,
      child: Center(
        child: Text(
          text,
          key: const Key('feedback'),
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
