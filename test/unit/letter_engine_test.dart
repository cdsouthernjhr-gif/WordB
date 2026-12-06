import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/domain/game_enums.dart';
import 'package:word_battle/core/letters/letter_engine.dart';

import '../support/test_vocabulary.dart';

void main() {
  final vocab = BundledVocabulary.load();

  test('disabled letters and zero weights are never drawn', () {
    final picker = LetterPicker(random: Random(1));
    final profile = vocab.letterProfiles.profileFor(GameLanguage.en, Difficulty.easy);
    for (var i = 0; i < 2000; i++) {
      final l = picker.pick(profile: profile, extraDisabled: {'S'});
      expect(['Q', 'U', 'V', 'X', 'Y', 'Z', 'S'], isNot(contains(l)));
    }
  });

  test('weighted selection follows the profile', () {
    final picker = LetterPicker(random: Random(7));
    const profile = LetterProfile(weights: {'A': 9, 'B': 1});
    final counts = <String, int>{};
    for (var i = 0; i < 10000; i++) {
      final l = picker.pick(profile: profile);
      counts[l] = (counts[l] ?? 0) + 1;
    }
    expect(counts.keys.toSet(), {'A', 'B'});
    expect(counts['A']! / 10000, closeTo(0.9, 0.03));
  });

  test('avoids immediate repetition when alternatives exist', () {
    final picker = LetterPicker(random: Random(3));
    const profile = LetterProfile(weights: {'A': 100, 'B': 1});
    for (var i = 0; i < 500; i++) {
      expect(picker.pick(profile: profile, avoid: 'A'), 'B');
    }
    const single = LetterProfile(weights: {'A': 1});
    expect(
      picker.pick(profile: single, avoid: 'A'),
      'A',
      reason: 'no alternative available',
    );
  });

  test('prefers letters the category can answer', () {
    final picker = LetterPicker(random: Random(11));
    final counts = vocab.index.letterCounts([vocab.id('countries')], GameLanguage.en);
    final profile = vocab.letterProfiles.profileFor(GameLanguage.en, Difficulty.hard);
    for (var i = 0; i < 1000; i++) {
      final l = picker.pick(profile: profile, letterCounts: counts, minAnswers: 3);
      expect(counts[l] ?? 0, greaterThanOrEqualTo(3));
    }
  });

  test('profiles are loaded per language and difficulty from config', () {
    expect(vocab.letterProfiles.profileFor(GameLanguage.ms, Difficulty.normal).disabled, contains('Q'));
    expect(vocab.letterProfiles.profileFor(GameLanguage.en, Difficulty.hard).disabled, isEmpty);
  });

  test('all letters disabled falls back safely', () {
    final picker = LetterPicker(random: Random(1));
    final l = picker.pick(
      profile: const LetterProfile(weights: {}),
      extraDisabled: alphabet.toSet(),
    );
    expect(alphabet, contains(l));
  });
}
