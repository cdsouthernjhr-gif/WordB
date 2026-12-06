import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Categories cached for offline play: default, server custom and local-only.
@DataClassName('CategoryRow')
class LocalCategories extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text().nullable()();
  TextColumn get nameEn => text()();
  TextColumn get nameMs => text()();
  TextColumn get descriptionEn => text().withDefault(const Constant(''))();
  TextColumn get descriptionMs => text().withDefault(const Constant(''))();
  TextColumn get aliasesJson => text().withDefault(const Constant('[]'))();
  TextColumn get icon => text().withDefault(const Constant('category'))();
  TextColumn get languagesJson => text().withDefault(const Constant('["en","ms"]'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  TextColumn get ownerId => text().nullable()();
  TextColumn get visibility => text().withDefault(const Constant('private'))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Created on this device and not (yet) stored on the server.
  BoolColumn get isLocalOnly => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WordRow')
class LocalWords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get categoryId => text().references(LocalCategories, #id, onDelete: KeyAction.cascade)();
  TextColumn get language => text()();
  TextColumn get word => text()();
  TextColumn get canonicalWord => text()();
  BoolColumn get isAlias => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {categoryId, language, word},
  ];
}

/// Key/value metadata, e.g. installed dictionary version and checksum.
@DataClassName('MetaRow')
class DictionaryMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('SessionRow')
class SpSessions extends Table {
  TextColumn get id => text()();

  /// Signed-in user id, or null for guest play.
  TextColumn get userId => text().nullable()();
  TextColumn get guestId => text()();
  TextColumn get language => text()();
  TextColumn get categoryMode => text()();
  TextColumn get categoryIdsJson => text()();
  TextColumn get letterMode => text()();
  IntColumn get miniRoundSeconds => integer().nullable()();
  IntColumn get durationSeconds => integer()();
  TextColumn get difficulty => text()();
  TextColumn get validationPolicy => text()();
  BoolColumn get pauseEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get lettersJson => text().withDefault(const Constant('[]'))();
  IntColumn get acceptedCount => integer().withDefault(const Constant(0))();
  IntColumn get provisionalCount => integer().withDefault(const Constant(0))();
  IntColumn get invalidCount => integer().withDefault(const Constant(0))();
  IntColumn get duplicateCount => integer().withDefault(const Constant(0))();
  IntColumn get basePoints => integer().withDefault(const Constant(0))();
  RealColumn get multiplier => real()();
  IntColumn get finalScore => integer().withDefault(const Constant(0))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// in_progress | completed
  TextColumn get status => text().withDefault(const Constant('in_progress'))();
  IntColumn get elapsedMs => integer().withDefault(const Constant(0))();
  IntColumn get pausedMs => integer().withDefault(const Constant(0))();
  IntColumn get pauseCount => integer().withDefault(const Constant(0))();

  /// local_unverified | server_rechecked | server_mismatch
  TextColumn get verification => text().withDefault(const Constant('local_unverified'))();
  IntColumn get serverFinalScore => integer().nullable()();

  /// local_only | pending | synced
  TextColumn get syncStatus => text().withDefault(const Constant('local_only'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AnswerRow')
class SpAnswers extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(SpSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get rawAnswer => text()();
  TextColumn get normalized => text()();
  TextColumn get identity => text()();
  TextColumn get letter => text()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get status => text()();
  IntColumn get points => integer()();
  IntColumn get offsetMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Safe retry queue for uploads. One row per entity; retried with backoff.
@DataClassName('SyncQueueRow')
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {entityType, entityId},
  ];
}

@DriftDatabase(tables: [LocalCategories, LocalWords, DictionaryMeta, SpSessions, SpAnswers, SyncQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('CREATE INDEX idx_words_category ON local_words (category_id, language)');
      await customStatement('CREATE INDEX idx_sessions_completed ON sp_sessions (status, completed_at)');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<String?> meta(String key) async =>
      (await (select(dictionaryMeta)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setMeta(String key, String value) =>
      into(dictionaryMeta).insertOnConflictUpdate(MetaRow(key: key, value: value));
}
