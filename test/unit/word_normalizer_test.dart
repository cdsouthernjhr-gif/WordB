import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/text/word_normalizer.dart';

void main() {
  // The same fixture file is asserted against the PostgreSQL implementation in
  // supabase/tests/50_normalization_parity_test.sql, so client and server agree.
  final cases = (jsonDecode(File('test/fixtures/normalization_cases.json').readAsStringSync()) as List)
      .cast<List<dynamic>>();

  group('matchKey (shared fixtures with SQL wb_match_key)', () {
    for (final c in cases) {
      test('key of ${jsonEncode(c[0])}', () => expect(matchKey(c[0] as String), c[1]));
    }
  });

  group('normalizeWord (shared fixtures with SQL wb_normalize)', () {
    for (final c in cases) {
      test('normalized ${jsonEncode(c[0])}', () => expect(normalizeWord(c[0] as String), c[2]));
    }
  });

  group('unicode handling', () {
    test('composed and decomposed forms produce the same key', () {
      expect(matchKey('café'), matchKey('café'));
    });
    test('null and whitespace are empty', () {
      expect(matchKey(null), '');
      expect(normalizeWord('  \t\n '), '');
    });
  });

  group('isWellFormedKey', () {
    test('accepts letters, digits, spaces, ampersand', () {
      expect(isWellFormedKey('m&m'), isTrue);
      expect(isWellFormedKey('7 up'), isFalse, reason: 'must start with a letter');
      expect(isWellFormedKey('abc!'), isFalse);
      expect(isWellFormedKey('a' * 41), isFalse);
      expect(isWellFormedKey('a' * 40), isTrue);
    });
  });
}
