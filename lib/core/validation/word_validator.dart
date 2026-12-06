import '../domain/game_enums.dart';
import '../text/word_normalizer.dart';
import '../vocabulary/vocabulary.dart';

/// Structured outcome of validating one answer.
class ValidationResult {
  const ValidationResult({
    required this.status,
    required this.raw,
    required this.normalized,
    required this.key,
    this.canonicalKey,
    this.categoryId,
  });

  final AnswerStatus status;
  final String raw;

  /// Display form (case folded, whitespace collapsed).
  final String normalized;

  /// Comparison key.
  final String key;

  /// Canonical key after alias resolution (used for duplicate detection).
  final String? canonicalKey;

  /// Category the word was matched in (for multi-category games).
  final String? categoryId;

  /// The key duplicates are detected on.
  String get identity => canonicalKey ?? key;
}

/// Shared validation pipeline (both modes):
///  1-4. trim, unicode cleanup, case folding, whitespace collapse ([matchKey])
///  5. allowed characters                      -> malformed
///  6. starting letter                         -> invalid_letter
///  7-8. category vocabulary + alias resolution -> valid
///       known word from another category       -> invalid_category
///       otherwise                              -> unknown_pending_review
///  9. duplicates are detected by the caller (session or round), using
///     [ValidationResult.identity].
///
/// A generic dictionary match never proves category membership: only the
/// curated category vocabulary can make an answer [AnswerStatus.valid].
class WordValidator {
  const WordValidator(this.vocabulary);

  final VocabularyIndex vocabulary;

  ValidationResult validate({
    required String raw,
    required String letter,
    required List<String> categoryIds,
    GameLanguage? language,
  }) {
    final normalized = normalizeWord(raw);
    final key = matchKey(raw);
    ValidationResult result(AnswerStatus status, {String? canonical, String? categoryId}) => ValidationResult(
          status: status,
          raw: raw,
          normalized: normalized,
          key: key,
          canonicalKey: canonical,
          categoryId: categoryId,
        );

    if (key.isEmpty) return result(AnswerStatus.empty);
    if (!isWellFormedKey(key)) return result(AnswerStatus.malformed);
    if (key[0] != letter.toLowerCase()) return result(AnswerStatus.invalidLetter);

    for (final id in categoryIds) {
      final canonical = vocabulary.lookup(id, key, language: language);
      if (canonical != null) {
        return result(AnswerStatus.valid, canonical: canonical, categoryId: id);
      }
    }

    final elsewhere = vocabulary.categoriesContaining(key);
    if (elsewhere.isNotEmpty && !elsewhere.any(categoryIds.contains)) {
      return result(AnswerStatus.invalidCategory, categoryId: categoryIds.firstOrNull);
    }
    return result(AnswerStatus.unknownPendingReview, categoryId: categoryIds.firstOrNull);
  }
}
