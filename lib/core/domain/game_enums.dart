/// Shared enums for both game modes. `wire` values match the database.
library;

enum GameLanguage {
  en('en'),
  ms('ms');

  const GameLanguage(this.wire);
  final String wire;

  static GameLanguage fromWire(String value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => GameLanguage.en);
}

/// Multiplayer rooms may accept answers in either language.
enum RoomLanguage {
  en('en'),
  ms('ms'),
  mixed('mixed');

  const RoomLanguage(this.wire);
  final String wire;

  static RoomLanguage fromWire(String value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => RoomLanguage.mixed);
}

enum Difficulty {
  easy('easy', 1.0, 8),
  normal('normal', 1.25, 4),
  hard('hard', 1.5, 2);

  const Difficulty(this.wire, this.multiplier, this.minWordsPerLetter);
  final String wire;

  /// Single-player score multiplier.
  final double multiplier;

  /// The letter engine prefers letters with at least this many known answers
  /// in the selected categories (easier games get "richer" letters).
  final int minWordsPerLetter;

  static Difficulty fromWire(String value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => Difficulty.normal);
}

enum LetterMode {
  /// One letter for the whole session.
  fixed('fixed'),

  /// A new letter after every accepted answer.
  perWord('per_word'),

  /// A new letter every mini-round.
  perRound('per_round');

  const LetterMode(this.wire);
  final String wire;

  static LetterMode fromWire(String value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => LetterMode.fixed);
}

enum CategoryMode {
  /// One chosen category.
  single('single'),

  /// Several chosen categories; a word may belong to any of them.
  multiple('multiple'),

  /// The app picks one category at random when the game starts.
  random('random'),

  /// The category rotates randomly whenever the letter changes
  /// (or after each accepted word in fixed-letter mode).
  mixed('mixed');

  const CategoryMode(this.wire);
  final String wire;

  static CategoryMode fromWire(String value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => CategoryMode.single);
}

/// How single player treats words the local dictionary does not know.
enum ValidationPolicy {
  /// Unknown words are rejected.
  strict('strict'),

  /// Unknown words are provisionally accepted and clearly labelled.
  practice('practice');

  const ValidationPolicy(this.wire);
  final String wire;

  static ValidationPolicy fromWire(String value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => ValidationPolicy.strict);
}

enum AnswerStatus {
  valid('valid'),
  provisional('provisional'),
  invalidLetter('invalid_letter'),
  invalidCategory('invalid_category'),
  duplicate('duplicate'),
  unknownPendingReview('unknown_pending_review'),
  empty('empty'),
  malformed('malformed');

  const AnswerStatus(this.wire);
  final String wire;

  bool get isAccepted => this == valid || this == provisional;

  static AnswerStatus fromWire(String value) =>
      values.firstWhere((e) => e.wire == value, orElse: () => AnswerStatus.malformed);
}
