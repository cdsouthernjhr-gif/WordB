import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/domain/game_enums.dart';
import 'package:word_battle/core/validation/word_validator.dart';
import 'package:word_battle/features/categories/data/category_repository.dart';
import 'package:word_battle/features/dictionary/data/dictionary_service.dart';
import 'package:word_battle/services/database/app_database.dart';

import 'persistence_and_sync_test.dart' show DiskAssetBundle;

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('parseWords trims, dedupes by match key and drops malformed lines', () {
    expect(CategoryDraft.parseWords('  Nasi Lemak \nnasi lemak\n\n!!!\nRoti   Canai\nNÁSI LEMAK'), [
      'Nasi Lemak',
      'Roti Canai',
    ]);
  });

  test('draft validation', () {
    expect(const CategoryDraft(nameEn: '', nameMs: 'x', wordsEn: ['a']).validate(), 'name');
    expect(const CategoryDraft(nameEn: 'x', nameMs: 'x').validate(), 'no_words');
    expect(const CategoryDraft(nameEn: 'x', nameMs: 'y', wordsMs: ['Kuih']).languages, ['ms']);
  });

  test('offline custom category is local-only and playable after reload', () async {
    final dictionary = DictionaryService(db, bundle: DiskAssetBundle());
    await dictionary.ensureInstalled();
    final repo = CategoryRepository(db, null, null);
    final id = await repo.save(
      const CategoryDraft(
        nameEn: 'Malaysian Food',
        nameMs: 'Makanan Malaysia',
        wordsEn: ['Nasi Lemak', 'Rendang'],
        wordsMs: ['Nasi Lemak', 'Kuih Lapis'],
      ),
    );

    final row = (await repo.row(id))!;
    expect(row.isLocalOnly, isTrue);
    expect(row.ownerId, isNull, reason: 'never offered to multiplayer rooms');
    expect(await repo.words(id), {
      'en': ['Nasi Lemak', 'Rendang'],
      'ms': ['Kuih Lapis', 'Nasi Lemak'],
    });

    final validator = WordValidator(await dictionary.loadIndex());
    final ok = validator.validate(raw: 'rendang', letter: 'R', categoryIds: [id], language: GameLanguage.en);
    expect(ok.status, AnswerStatus.valid);

    // Bundled dictionary re-install keeps custom categories.
    await db.setMeta('dictionary_checksum', 'stale');
    await dictionary.ensureInstalled();
    expect(await repo.row(id), isNotNull);

    await repo.setArchived(id, true);
    final active = await dictionary.categories();
    expect(active.any((c) => c.id == id), isFalse);
  });
}
