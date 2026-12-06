import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/domain/game_enums.dart';
import 'package:word_battle/core/validation/word_validator.dart';

import '../support/test_vocabulary.dart';

void main() {
  final vocab = BundledVocabulary.load();
  final validator = WordValidator(vocab.index);
  final countries = vocab.id('countries');
  final fruits = vocab.id('fruits');

  ValidationResult check(String raw, String letter, List<String> cats, [GameLanguage? lang]) =>
      validator.validate(raw: raw, letter: letter, categoryIds: cats, language: lang);

  test('valid category word', () {
    final r = check('  brazil ', 'B', [countries], GameLanguage.en);
    expect(r.status, AnswerStatus.valid);
    expect(r.canonicalKey, 'brazil');
  });

  test('starting letter is enforced', () {
    expect(check('Brazil', 'C', [countries]).status, AnswerStatus.invalidLetter);
  });

  test('empty and malformed', () {
    expect(check('   ', 'B', [countries]).status, AnswerStatus.empty);
    expect(check('B@d!', 'B', [countries]).status, AnswerStatus.malformed);
  });

  test('known word from another category is invalid_category', () {
    expect(check('Banana', 'B', [countries], GameLanguage.en).status, AnswerStatus.invalidCategory);
  });

  test('unknown word is pending review, never valid', () {
    expect(check('Bzzzzt', 'B', [countries]).status, AnswerStatus.unknownPendingReview);
  });

  test('aliases resolve to the canonical word (duplicate identity)', () {
    final burma = check('Burma', 'B', [countries], GameLanguage.en);
    expect(burma.status, AnswerStatus.valid);
    expect(burma.identity, 'myanmar', reason: 'Burma and Myanmar are the same answer');
    final holland = check('Holland', 'H', [countries], GameLanguage.en);
    expect(holland.status, AnswerStatus.valid);
    expect(holland.identity, 'netherlands');
  });

  test('language filter: Malay word only in Malay list', () {
    expect(check('Jerman', 'J', [countries], GameLanguage.ms).status, AnswerStatus.valid);
    expect(check('Jerman', 'J', [countries], GameLanguage.en).status, isNot(AnswerStatus.valid));
    expect(check('Jerman', 'J', [countries]).status, AnswerStatus.valid, reason: 'mixed accepts any language');
  });

  test('multiple categories: valid in any selected category', () {
    final r = check('Mango', 'M', [countries, fruits], GameLanguage.en);
    expect(r.status, AnswerStatus.valid);
    expect(r.categoryId, fruits);
  });

  test('diacritics and case insensitive', () {
    expect(check('CÔTE D’IVOIRE', 'C', [countries], GameLanguage.en).status, AnswerStatus.valid);
  });
}
