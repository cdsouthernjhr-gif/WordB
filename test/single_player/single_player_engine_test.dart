import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/domain/game_enums.dart';
import 'package:word_battle/core/time/game_clock.dart';
import 'package:word_battle/core/text/word_normalizer.dart';
import 'package:word_battle/features/single_player/domain/single_player_engine.dart';

import '../support/fake_time.dart';
import '../support/test_vocabulary.dart';

void main() {
  final vocab = BundledVocabulary.load();
  late FakeTimeSource clock;

  setUp(() => clock = FakeTimeSource(DateTime(2026, 3, 1, 9)));

  SinglePlayerEngine engine({
    LetterMode mode = LetterMode.fixed,
    CategoryMode categoryMode = CategoryMode.single,
    List<String>? categories,
    int seconds = 60,
    Difficulty difficulty = Difficulty.normal,
    ValidationPolicy policy = ValidationPolicy.strict,
    int miniRound = 20,
    bool pause = false,
    int seed = 42,
  }) {
    final config = SinglePlayerConfig(
      language: GameLanguage.en,
      categoryMode: categoryMode,
      categoryIds: categories ?? [vocab.id('fruits')],
      letterMode: mode,
      duration: Duration(seconds: seconds),
      miniRoundDuration: Duration(seconds: miniRound),
      difficulty: difficulty,
      policy: policy,
      pauseEnabled: pause,
    );
    return SinglePlayerEngine(
      config: config,
      vocabulary: vocab.index,
      letterProfiles: vocab.letterProfiles,
      random: Random(seed),
      timer: GameTimer(
        source: clock,
        duration: config.duration,
        startedAt: clock.now(),
        pauseEnabled: pause,
      ),
    );
  }

  /// Real answers from the bundled vocabulary for [letter] in [categoryId].
  List<String> answersFor(String categoryId, String letter, {int count = 3}) => vocab
      .canonicalWords(categoryId, 'en')
      .where((w) => matchKey(w).startsWith(letter.toLowerCase()))
      .take(count)
      .toList();

  group('fixed letter mode', () {
    test('letter never changes and accepted words must start with it', () {
      final e = engine();
      final letter = e.currentLetter;
      final words = answersFor(vocab.id('fruits'), letter);
      expect(words, isNotEmpty, reason: 'letter engine picks answerable letters');
      for (final w in words) {
        expect(e.submit(w).accepted, isTrue, reason: w);
        expect(e.currentLetter, letter);
      }
      expect(e.confirmedCount, words.length);
      expect(e.letterHistory.length, 1);
    });

    test('duplicates are rejected with zero points, incl. alias and case variants', () {
      final e = engine(categories: [vocab.id('countries')]);
      final w = answersFor(vocab.id('countries'), e.currentLetter, count: 1).first;
      expect(e.submit(w).accepted, isTrue);
      final dup = e.submit('  ${w.toUpperCase()} ');
      expect(dup.answer!.status, AnswerStatus.duplicate);
      expect(dup.answer!.points, 0);
      expect(e.score.finalScore, 13, reason: '1 word x 10 x 1.25 = 12.5 -> 13');
    });

    test('invalid words score zero and are recorded with reasons', () {
      final e = engine();
      final letter = e.currentLetter;
      final wrongLetter = letter == 'Z' ? 'Apple' : 'Zebra';
      expect(e.submit(wrongLetter).answer!.status, AnswerStatus.invalidLetter);
      expect(e.submit('${letter}qqqzzz').answer!.status, AnswerStatus.unknownPendingReview);
      expect(e.submit('$letter!!').answer!.status, AnswerStatus.malformed);
      expect(e.invalidCount, 3);
      expect(e.score.finalScore, 0);
      expect(e.accuracy, 0);
    });

    test('empty submissions are ignored, not counted', () {
      final e = engine();
      expect(e.submit('   ').block, SubmitBlock.empty);
      expect(e.attempts, 0);
    });
  });

  group('random letter per word', () {
    test('a new letter appears after every accepted answer and is enforced', () {
      final e = engine(mode: LetterMode.perWord, categories: [vocab.id('animals')]);
      final used = <String>{};
      for (var i = 0; i < 5; i++) {
        final letter = e.currentLetter;
        final w = answersFor(vocab.id('animals'), letter, count: 50).firstWhere(used.add);
        expect(e.submit(w).accepted, isTrue);
        expect(e.currentLetter, isNot(letter), reason: 'avoids immediate repetition');
      }
      expect(e.letterHistory.length, 6);
    });

    test('rejected answers keep the same letter', () {
      final e = engine(mode: LetterMode.perWord);
      final letter = e.currentLetter;
      e.submit('${letter}qqqq');
      expect(e.currentLetter, letter);
    });
  });

  group('random letter per round', () {
    test('letter changes each mini-round; answers validated against current letter', () {
      final e = engine(mode: LetterMode.perRound, seconds: 60, miniRound: 20, categories: [vocab.id('animals')]);
      final first = e.currentLetter;
      expect(e.miniRoundRemaining, const Duration(seconds: 20));
      clock.advance(const Duration(seconds: 21));
      final second = e.currentLetter;
      expect(second, isNot(first));
      final oldWord = answersFor(vocab.id('animals'), first, count: 1).first;
      expect(e.submit(oldWord).answer!.status, AnswerStatus.invalidLetter);
      clock.advance(const Duration(seconds: 20));
      expect(e.letterHistory.length, 3);
      expect(e.letterHistory[2].start, const Duration(seconds: 40));
    });
  });

  group('durations and expiry', () {
    for (final seconds in SinglePlayerConfig.presetDurationsSeconds) {
      test('$seconds s session stops accepting answers at the deadline', () {
        final e = engine(seconds: seconds);
        final w = answersFor(vocab.id('fruits'), e.currentLetter, count: 1).first;
        clock.advance(Duration(seconds: seconds) - const Duration(milliseconds: 1));
        expect(e.isOver, isFalse);
        clock.advance(const Duration(milliseconds: 1));
        expect(e.isOver, isTrue);
        expect(e.submit(w).block, SubmitBlock.timeUp);
        expect(e.attempts, 0);
      });
    }

    test('custom duration validated', () {
      expect(
        () => engine(seconds: 5),
        throwsArgumentError,
      );
      expect(engine(seconds: 45).timer.duration, const Duration(seconds: 45));
    });
  });

  group('validation policies', () {
    test('practice mode provisionally accepts unknown words, labelled', () {
      final e = engine(policy: ValidationPolicy.practice, difficulty: Difficulty.easy);
      final letter = e.currentLetter;
      final r = e.submit('${letter}qqqzzz');
      expect(r.answer!.status, AnswerStatus.provisional);
      expect(e.provisionalCount, 1);
      expect(e.score.confirmedScore, 0);
      expect(e.score.finalScore, 10);
      expect(e.submit('${letter}qqqzzz').answer!.status, AnswerStatus.duplicate);
    });
  });

  group('pause', () {
    test('answers are blocked while paused', () {
      final e = engine(pause: true);
      expect(e.timer.pause(), isTrue);
      expect(e.submit('anything').block, SubmitBlock.paused);
      e.timer.resume();
      expect(e.submit('${e.currentLetter}qqq').block, SubmitBlock.none);
    });
  });

  group('category modes', () {
    test('random picks one category from the pool', () {
      final pool = [vocab.id('fruits'), vocab.id('animals'), vocab.id('countries')];
      final e = engine(categoryMode: CategoryMode.random, categories: pool);
      expect(e.currentCategoryIds, hasLength(1));
      expect(pool, contains(e.currentCategoryIds.single));
    });

    test('multiple accepts words from any selected category', () {
      final pool = [vocab.id('fruits'), vocab.id('animals')];
      final e = engine(categoryMode: CategoryMode.multiple, categories: pool);
      expect(e.currentCategoryIds, pool);
    });

    test('mixed rotates the category after accepted words', () {
      final pool = [vocab.id('fruits'), vocab.id('animals'), vocab.id('countries'), vocab.id('food')];
      final e = engine(categoryMode: CategoryMode.mixed, categories: pool, mode: LetterMode.perWord);
      final firstCat = e.currentCategoryIds.single;
      final w = answersFor(firstCat, e.currentLetter, count: 1).first;
      expect(e.submit(w).accepted, isTrue);
      expect(e.currentCategoryIds.single, isNot(firstCat));
    });
  });

  test('restoring a session keeps answers and blocks earlier duplicates', () {
    final e = engine();
    final w = answersFor(vocab.id('fruits'), e.currentLetter, count: 1).first;
    e.submit(w);
    clock.advance(const Duration(seconds: 10));
    final restored = SinglePlayerEngine(
      config: e.config,
      vocabulary: vocab.index,
      letterProfiles: vocab.letterProfiles,
      sessionId: e.sessionId,
      restoredSpans: e.letterHistory,
      restoredAnswers: e.answers,
      timer: GameTimer(
        source: clock,
        duration: e.config.duration,
        startedAt: e.timer.startedAt,
        restoredElapsed: e.timer.elapsed,
      ),
    );
    expect(restored.currentLetter, e.currentLetter);
    expect(restored.submit(w).answer!.status, AnswerStatus.duplicate);
    expect(restored.confirmedCount, 1);
  });
}
