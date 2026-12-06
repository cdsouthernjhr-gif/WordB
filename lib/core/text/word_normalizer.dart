/// Text normalization shared by every game mode.
///
/// MUST stay identical to `wb_normalize` / `wb_match_key` in
/// `supabase/migrations/20261206000002_helpers.sql`. The cross-check test in
/// `test/unit/word_normalizer_test.dart` pins both behaviours to the same
/// fixtures.
library;

/// Precomposed Latin letters folded to their base letter (lowercase forms).
const String _foldFrom =
    'àáâãäåāăąçćĉċčďđèéêëēĕėęěĝğġģĥħìíîïĩīĭįıĵķĺļľŀłñńņňòóôõöøōŏőŕŗřśŝşšţťŧ'
    'ùúûüũūŭůűųŵýÿŷźżž';
const String _foldTo =
    'aaaaaaaaacccccddeeeeeeeeegggghhiiiiiiiiijklllllnnnnooooooooorrrsssstttu'
    'uuuuuuuuuwyyyzzz';

const Set<int> _zeroWidth = {0x200B, 0x200C, 0x200D, 0x2060, 0xFEFF};
const Set<int> _quoteLike = {0x2018, 0x2019, 0x02BC, 0x0060, 0x00B4};
const Set<int> _dashLike = {0x2013, 0x2014, 0x2010, 0x2011};

bool _isUnicodeSpace(int c) =>
    c == 0x20 ||
    c == 0x09 ||
    c == 0x0A ||
    c == 0x0B ||
    c == 0x0C ||
    c == 0x0D ||
    c == 0x00A0 ||
    (c >= 0x2000 && c <= 0x200A) ||
    c == 0x202F ||
    c == 0x205F ||
    c == 0x3000;

bool _isCombiningMark(int c) => c >= 0x0300 && c <= 0x036F;

final Map<int, String> _foldMap = () {
  final from = _foldFrom.runes.toList();
  final to = _foldTo.runes.toList();
  assert(from.length == to.length, 'fold tables must have equal length');
  return {
    for (var i = 0; i < from.length; i++) from[i]: String.fromCharCode(to[i]),
  };
}();

/// Display form: quotes/dashes unified, invisible characters removed,
/// case-folded and whitespace collapsed. Keeps diacritics.
String normalizeWord(String? input) {
  if (input == null || input.isEmpty) return '';
  final buffer = StringBuffer();
  var lastWasSpace = true; // trims leading whitespace
  for (final rune in input.runes) {
    if (_zeroWidth.contains(rune)) continue;
    var c = rune;
    if (_quoteLike.contains(c)) c = 0x27;
    if (_dashLike.contains(c)) c = 0x2D;
    if (c == 0x0130) c = 0x69; // 'İ' -> 'i' (avoid i + combining dot)
    if (_isUnicodeSpace(c)) {
      if (!lastWasSpace) buffer.write(' ');
      lastWasSpace = true;
      continue;
    }
    buffer.write(String.fromCharCode(c).toLowerCase());
    lastWasSpace = false;
  }
  return buffer.toString().trimRight();
}

/// Comparison key: display form with diacritics folded and `-` -> space,
/// `.` and `'` removed. Two answers are "the same word" when keys match.
String matchKey(String? input) {
  final normalized = normalizeWord(input);
  if (normalized.isEmpty) return '';
  final buffer = StringBuffer();
  for (final rune in normalized.runes) {
    if (_isCombiningMark(rune)) continue;
    final folded = _foldMap[rune];
    if (folded != null) {
      buffer.write(folded);
      continue;
    }
    switch (rune) {
      case 0x00DF: // ß
        buffer.write('ss');
      case 0x00E6: // æ
        buffer.write('ae');
      case 0x0153: // œ
        buffer.write('oe');
      case 0x2D: // -
        buffer.write(' ');
      case 0x2E || 0x27: // . '
        break;
      default:
        buffer.writeCharCode(rune);
    }
  }
  return buffer
      .toString()
      .replaceAll(RegExp(r' +'), ' ')
      .trim();
}

final RegExp _allowedKey = RegExp(r'^[a-z][a-z0-9 &]*$');

/// Maximum length of a comparison key.
const int maxAnswerKeyLength = 40;

/// Whether a match key contains only characters a word may contain.
bool isWellFormedKey(String key) =>
    key.length <= maxAnswerKeyLength && _allowedKey.hasMatch(key);
