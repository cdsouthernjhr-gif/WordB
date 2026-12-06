import '../domain/game_enums.dart';
import '../text/word_normalizer.dart';

/// A category as known to the client (default, cached server or custom).
class WordCategory {
  const WordCategory({
    required this.id,
    required this.nameEn,
    required this.nameMs,
    this.slug,
    this.descriptionEn = '',
    this.descriptionMs = '',
    this.aliases = const [],
    this.icon = 'category',
    this.languages = const ['en', 'ms'],
    this.isDefault = true,
    this.ownerId,
    this.visibility = 'public',
    this.archived = false,
  });

  final String id;
  final String? slug;
  final String nameEn;
  final String nameMs;
  final String descriptionEn;
  final String descriptionMs;
  final List<String> aliases;
  final String icon;
  final List<String> languages;
  final bool isDefault;
  final String? ownerId;
  final String visibility;
  final bool archived;

  String name(String localeCode) => localeCode == 'ms' ? nameMs : nameEn;
  String description(String localeCode) => localeCode == 'ms' ? descriptionMs : descriptionEn;
  bool supports(GameLanguage language) => languages.contains(language.wire);
}

/// One vocabulary entry: a canonical word or an alias of it.
class VocabularyEntry {
  const VocabularyEntry({
    required this.categoryId,
    required this.language,
    required this.word,
    required this.canonicalWord,
    this.isAlias = false,
  });

  final String categoryId;
  final String language;
  final String word;
  final String canonicalWord;
  final bool isAlias;
}

/// In-memory lookup structure built from the local database.
///
/// Lookups are by match key (see [matchKey]); aliases resolve to the
/// canonical key so "Burma" and "Myanmar" are the same answer.
class VocabularyIndex {
  VocabularyIndex(Iterable<VocabularyEntry> entries) {
    for (final e in entries) {
      final key = matchKey(e.word);
      if (key.isEmpty) continue;
      final canonical = matchKey(e.canonicalWord);
      final byLang = _index.putIfAbsent(e.categoryId, () => {});
      byLang.putIfAbsent(e.language, () => {})[key] = canonical;
      _display.putIfAbsent(e.categoryId, () => {})[canonical] = e.canonicalWord;
      _allKeys.putIfAbsent(key, () => <String>{}).add(e.categoryId);
      if (!e.isAlias) {
        final counts = _letterCounts.putIfAbsent('${e.categoryId}/${e.language}', () => {});
        final letter = key[0].toUpperCase();
        counts[letter] = (counts[letter] ?? 0) + 1;
      }
    }
  }

  final Map<String, Map<String, Map<String, String>>> _index = {};
  final Map<String, Map<String, String>> _display = {};
  final Map<String, Set<String>> _allKeys = {};
  final Map<String, Map<String, int>> _letterCounts = {};

  bool get isEmpty => _index.isEmpty;

  /// Canonical key for [key] in [categoryId], or null if unknown.
  String? lookup(String categoryId, String key, {GameLanguage? language}) {
    final byLang = _index[categoryId];
    if (byLang == null) return null;
    if (language != null) return byLang[language.wire]?[key];
    for (final words in byLang.values) {
      final hit = words[key];
      if (hit != null) return hit;
    }
    return null;
  }

  /// Display form of a canonical key, e.g. "brunei" -> "Brunei".
  String displayFor(String categoryId, String canonicalKey) =>
      _display[categoryId]?[canonicalKey] ?? canonicalKey;

  /// Categories (by id) that contain [key] in any language.
  Set<String> categoriesContaining(String key) => _allKeys[key] ?? const {};

  /// Number of canonical words per starting letter.
  Map<String, int> letterCounts(Iterable<String> categoryIds, GameLanguage language) {
    final result = <String, int>{};
    for (final id in categoryIds) {
      final counts = _letterCounts['$id/${language.wire}'];
      if (counts == null) continue;
      counts.forEach((l, n) => result[l] = (result[l] ?? 0) + n);
    }
    return result;
  }

  int wordCount(String categoryId, GameLanguage language) =>
      _letterCounts['$categoryId/${language.wire}']?.values.fold<int>(0, (a, b) => a + b) ?? 0;
}
