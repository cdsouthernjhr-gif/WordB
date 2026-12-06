import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../../core/domain/game_enums.dart';
import '../../../core/letters/letter_engine.dart';
import '../../../core/scoring/scoring.dart';
import '../../../core/time/game_clock.dart';
import '../../../core/validation/word_validator.dart';
import '../../../core/vocabulary/vocabulary.dart';

/// Player's choices for one single-player session.
class SinglePlayerConfig {
  const SinglePlayerConfig({
    required this.language,
    required this.categoryMode,
    required this.categoryIds,
    required this.letterMode,
    required this.duration,
    required this.difficulty,
    this.miniRoundDuration = const Duration(seconds: 20),
    this.policy = ValidationPolicy.strict,
    this.pauseEnabled = false,
    this.disabledLetters = const {},
  });

  final GameLanguage language;
  final CategoryMode categoryMode;

  /// Selected categories (for random/mixed: the pool to draw from).
  final List<String> categoryIds;
  final LetterMode letterMode;
  final Duration duration;
  final Duration miniRoundDuration;
  final Difficulty difficulty;
  final ValidationPolicy policy;
  final bool pauseEnabled;
  final Set<String> disabledLetters;

  static const List<int> presetDurationsSeconds = [30, 60, 90, 120, 180, 300];
  static const int minDurationSeconds = 10;
  static const int maxDurationSeconds = 3600;

  /// Returns an error code, or null when the configuration is playable.
  String? validate() {
    if (categoryIds.isEmpty) return 'no_category';
    if (categoryMode == CategoryMode.single && categoryIds.length != 1) return 'single_needs_one';
    final s = duration.inSeconds;
    if (s < minDurationSeconds || s > maxDurationSeconds) return 'invalid_duration';
    if (letterMode == LetterMode.perRound &&
        (miniRoundDuration.inSeconds < 5 || miniRoundDuration >= duration)) {
      return 'invalid_mini_round';
    }
    if (disabledLetters.length >= alphabet.length) return 'all_letters_disabled';
    return null;
  }
}

/// One submission attempt in a session.
class SessionAnswer {
  const SessionAnswer({
    required this.id,
    required this.raw,
    required this.normalized,
    required this.identity,
    required this.letter,
    required this.categoryId,
    required this.status,
    required this.points,
    required this.offset,
  });

  final String id;
  final String raw;
  final String normalized;
  final String identity;
  final String letter;
  final String? categoryId;
  final AnswerStatus status;
  final int points;
  final Duration offset;
}

/// A period during which one letter (and category) was active.
class LetterSpan {
  const LetterSpan({required this.letter, required this.categoryIds, required this.start});
  final String letter;
  final List<String> categoryIds;
  final Duration start;
}

enum SubmitBlock { none, timeUp, paused, empty }

class SubmitOutcome {
  const SubmitOutcome._({this.answer, this.block = SubmitBlock.none});
  const SubmitOutcome.blocked(SubmitBlock block) : this._(block: block);
  const SubmitOutcome.recorded(SessionAnswer answer) : this._(answer: answer);

  final SessionAnswer? answer;
  final SubmitBlock block;

  bool get accepted => answer?.status.isAccepted ?? false;
}

/// Standalone single-player engine. Independent from multiplayer scoring.
class SinglePlayerEngine {
  SinglePlayerEngine({
    required this.config,
    required this.vocabulary,
    required this.letterProfiles,
    required this.timer,
    String? sessionId,
    LetterPicker? picker,
    Random? random,
    Uuid? uuid,
    List<LetterSpan>? restoredSpans,
    List<SessionAnswer>? restoredAnswers,
  })  : sessionId = sessionId ?? (uuid ?? const Uuid()).v4(),
        _uuid = uuid ?? const Uuid(),
        _random = random ?? Random.secure(),
        _validator = WordValidator(vocabulary) {
    _picker = picker ?? LetterPicker(random: _random);
    final problem = config.validate();
    if (problem != null) throw ArgumentError('Invalid single player config: $problem');

    if (restoredSpans != null && restoredSpans.isNotEmpty) {
      _spans.addAll(restoredSpans);
      _answers.addAll(restoredAnswers ?? const []);
      for (final a in _answers.where((a) => a.status.isAccepted)) {
        _acceptedIdentities.add(a.identity);
      }
      _roundIndex = timer.elapsed.inMilliseconds ~/ config.miniRoundDuration.inMilliseconds;
    } else {
      final categories = _initialCategories();
      _spans.add(LetterSpan(letter: _pickLetter(categories, null), categoryIds: categories, start: Duration.zero));
    }
  }

  final SinglePlayerConfig config;
  final VocabularyIndex vocabulary;
  final LetterProfiles letterProfiles;
  final GameTimer timer;
  final String sessionId;

  final Uuid _uuid;
  final Random _random;
  final WordValidator _validator;
  late final LetterPicker _picker;

  final List<LetterSpan> _spans = [];
  final List<SessionAnswer> _answers = [];
  final Set<String> _acceptedIdentities = {};
  int _roundIndex = 0;

  // ------------------------------------------------------------------ state
  List<LetterSpan> get letterHistory {
    _advanceRounds();
    return List.unmodifiable(_spans);
  }
  List<SessionAnswer> get answers => List.unmodifiable(_answers);

  String get currentLetter {
    _advanceRounds();
    return _spans.last.letter;
  }

  List<String> get currentCategoryIds {
    _advanceRounds();
    return _spans.last.categoryIds;
  }

  bool get isOver => timer.isExpired;

  /// Time left in the current mini-round (per-round mode only).
  Duration? get miniRoundRemaining {
    if (config.letterMode != LetterMode.perRound) return null;
    final ms = config.miniRoundDuration.inMilliseconds;
    final left = ms - (timer.elapsed.inMilliseconds % ms);
    final total = timer.remaining.inMilliseconds;
    return Duration(milliseconds: min(left, total));
  }

  List<String> get startingLetters => letterHistory.map((s) => s.letter).toList();

  int countOf(AnswerStatus status) => _answers.where((a) => a.status == status).length;
  int get confirmedCount => countOf(AnswerStatus.valid);
  int get provisionalCount => countOf(AnswerStatus.provisional);
  int get duplicateCount => countOf(AnswerStatus.duplicate);
  int get invalidCount => _answers.length - confirmedCount - provisionalCount - duplicateCount;
  int get attempts => _answers.length;

  double get accuracy => attempts == 0 ? 0 : (confirmedCount + provisionalCount) / attempts;

  SinglePlayerScore get score => SinglePlayerScore(
        confirmedWords: confirmedCount,
        provisionalWords: provisionalCount,
        difficulty: config.difficulty,
      );

  // ------------------------------------------------------------- gameplay
  SubmitOutcome submit(String raw) {
    if (timer.isExpired) return const SubmitOutcome.blocked(SubmitBlock.timeUp);
    if (timer.isPaused) return const SubmitOutcome.blocked(SubmitBlock.paused);
    _advanceRounds();
    final span = _spans.last;

    final result = _validator.validate(
      raw: raw,
      letter: span.letter,
      categoryIds: span.categoryIds,
      language: config.language,
    );
    if (result.status == AnswerStatus.empty) return const SubmitOutcome.blocked(SubmitBlock.empty);

    var status = result.status;
    if (status == AnswerStatus.valid || status == AnswerStatus.unknownPendingReview) {
      if (_acceptedIdentities.contains(result.identity)) {
        status = AnswerStatus.duplicate;
      } else if (status == AnswerStatus.unknownPendingReview && config.policy == ValidationPolicy.practice) {
        status = AnswerStatus.provisional;
      }
    }

    final answer = SessionAnswer(
      id: _uuid.v4(),
      raw: raw.length > 80 ? raw.substring(0, 80) : raw,
      normalized: result.normalized,
      identity: result.identity,
      letter: span.letter,
      categoryId: result.categoryId ?? span.categoryIds.firstOrNull,
      status: status,
      points: status.isAccepted ? SinglePlayerScore.pointsPerWord : 0,
      offset: timer.elapsed,
    );
    _answers.add(answer);

    if (status.isAccepted) {
      _acceptedIdentities.add(result.identity);
      if (config.letterMode == LetterMode.perWord) {
        _newSpan(timer.elapsed, rotateCategory: true);
      } else if (config.letterMode == LetterMode.fixed && config.categoryMode == CategoryMode.mixed) {
        _spans.add(LetterSpan(
          letter: span.letter,
          categoryIds: _rotateCategory(span.categoryIds, span.letter),
          start: timer.elapsed,
        ));
      }
    }
    return SubmitOutcome.recorded(answer);
  }

  // -------------------------------------------------------------- letters
  void _advanceRounds() {
    if (config.letterMode != LetterMode.perRound) return;
    final index = timer.elapsed.inMilliseconds ~/ config.miniRoundDuration.inMilliseconds;
    while (_roundIndex < index && !timer.isExpired) {
      _roundIndex++;
      _newSpan(config.miniRoundDuration * _roundIndex, rotateCategory: true);
    }
  }

  void _newSpan(Duration start, {required bool rotateCategory}) {
    final previous = _spans.last;
    final categories = rotateCategory && config.categoryMode == CategoryMode.mixed
        ? _rotateCategory(previous.categoryIds, null)
        : previous.categoryIds;
    _spans.add(LetterSpan(letter: _pickLetter(categories, previous.letter), categoryIds: categories, start: start));
  }

  List<String> _initialCategories() {
    switch (config.categoryMode) {
      case CategoryMode.single:
      case CategoryMode.multiple:
        return List.of(config.categoryIds);
      case CategoryMode.random:
      case CategoryMode.mixed:
        return [config.categoryIds[_random.nextInt(config.categoryIds.length)]];
    }
  }

  /// Picks a different category from the pool, preferring one that can
  /// answer [letter] when the letter is fixed.
  List<String> _rotateCategory(List<String> current, String? letter) {
    var pool = config.categoryIds.where((id) => !current.contains(id)).toList();
    if (letter != null) {
      final answerable =
          pool.where((id) => (vocabulary.letterCounts([id], config.language)[letter] ?? 0) > 0).toList();
      if (answerable.isNotEmpty) pool = answerable;
    }
    if (pool.isEmpty) return current;
    return [pool[_random.nextInt(pool.length)]];
  }

  String _pickLetter(List<String> categoryIds, String? avoid) {
    // In fixed and mixed modes the letter must serve many categories/words.
    final countsFrom = config.categoryMode == CategoryMode.mixed ? config.categoryIds : categoryIds;
    return _picker.pick(
      profile: letterProfiles.profileFor(config.language, config.difficulty),
      avoid: avoid,
      extraDisabled: config.disabledLetters,
      letterCounts: vocabulary.letterCounts(countsFrom, config.language),
      minAnswers: config.letterMode == LetterMode.fixed
          ? config.difficulty.minWordsPerLetter * 2
          : config.difficulty.minWordsPerLetter,
    );
  }
}
