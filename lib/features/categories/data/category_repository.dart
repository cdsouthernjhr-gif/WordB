import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../core/text/word_normalizer.dart';
import '../../../services/database/app_database.dart';

/// Editable data for a custom category.
class CategoryDraft {
  const CategoryDraft({
    required this.nameEn,
    required this.nameMs,
    this.description = '',
    this.visibility = 'private',
    this.wordsEn = const [],
    this.wordsMs = const [],
  });

  final String nameEn;
  final String nameMs;
  final String description;
  final String visibility;
  final List<String> wordsEn;
  final List<String> wordsMs;

  static const maxWords = 2000;

  /// Splits a text area into unique, well-formed words (by match key).
  static List<String> parseWords(String text) {
    final seen = <String>{};
    final out = <String>[];
    for (final line in const LineSplitter().convert(text)) {
      final word = line.trim().replaceAll(RegExp(r'\s+'), ' ');
      final key = matchKey(normalizeWord(word));
      if (word.isEmpty || word.length > 60 || !isWellFormedKey(key) || !seen.add(key)) continue;
      out.add(word);
    }
    return out;
  }

  List<String> get languages => [if (wordsEn.isNotEmpty) 'en', if (wordsMs.isNotEmpty) 'ms'];

  /// Error code, or null when valid.
  String? validate() {
    bool badName(String n) => n.trim().isEmpty || n.trim().length > 40;
    if (badName(nameEn) || badName(nameMs)) return 'name';
    if (description.length > 200) return 'description';
    if (languages.isEmpty) return 'no_words';
    if (wordsEn.length > maxWords || wordsMs.length > maxWords) return 'too_many_words';
    return null;
  }
}

/// Custom categories: stored on the server when signed in and online
/// (server-generated id, RLS: owner only), otherwise on this device only.
class CategoryRepository {
  CategoryRepository(this.db, this.client, this.userId);
  final AppDatabase db;
  final SupabaseClient? client;
  final String? userId;

  bool get canUseServer => client != null && userId != null;

  Future<CategoryRow?> row(String id) =>
      (db.select(db.localCategories)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Map<String, List<String>>> words(String categoryId) async {
    final rows =
        await (db.select(db.localWords)
              ..where((t) => t.categoryId.equals(categoryId) & t.isAlias.equals(false))
              ..orderBy([(t) => OrderingTerm.asc(t.word)]))
            .get();
    return {
      'en': [
        for (final r in rows)
          if (r.language == 'en') r.word,
      ],
      'ms': [
        for (final r in rows)
          if (r.language == 'ms') r.word,
      ],
    };
  }

  /// Creates or updates a category. Returns its id.
  Future<String> save(CategoryDraft draft, {String? id, bool online = true}) async {
    final problem = draft.validate();
    if (problem != null) throw ArgumentError(problem);
    final existing = id == null ? null : await row(id);
    if (existing != null && existing.isDefault) throw StateError('default categories are read-only');

    var categoryId = id;
    var localOnly = existing?.isLocalOnly ?? true;
    if (canUseServer && online && (existing == null || !existing.isLocalOnly)) {
      categoryId = await _saveRemote(draft, id: existing?.id);
      localOnly = false;
    }
    categoryId ??= const Uuid().v4();
    await _saveLocal(categoryId, draft, localOnly: localOnly);
    return categoryId;
  }

  Future<String> _saveRemote(CategoryDraft d, {String? id}) async {
    final c = client!;
    final fields = {
      'name_en': d.nameEn.trim(),
      'name_ms': d.nameMs.trim(),
      'description_en': d.description.trim(),
      'description_ms': d.description.trim(),
      'visibility': d.visibility,
      'languages': d.languages,
    };
    final String categoryId;
    if (id == null) {
      final row = await c.from('categories').insert({...fields, 'owner_id': userId}).select('id').single();
      categoryId = row['id'] as String;
    } else {
      await c.from('categories').update(fields).eq('id', id);
      categoryId = id;
      await c.from('category_words').delete().eq('category_id', id);
    }
    final rows = [
      for (final w in d.wordsEn) {'category_id': categoryId, 'language': 'en', 'word': w, 'canonical': w},
      for (final w in d.wordsMs) {'category_id': categoryId, 'language': 'ms', 'word': w, 'canonical': w},
    ];
    for (var i = 0; i < rows.length; i += 500) {
      await c.from('category_words').insert(rows.sublist(i, (i + 500).clamp(0, rows.length)));
    }
    return categoryId;
  }

  Future<void> _saveLocal(String id, CategoryDraft d, {required bool localOnly}) async {
    await db.transaction(() async {
      await db
          .into(db.localCategories)
          .insertOnConflictUpdate(
            LocalCategoriesCompanion.insert(
              id: id,
              nameEn: d.nameEn.trim(),
              nameMs: d.nameMs.trim(),
              descriptionEn: Value(d.description.trim()),
              descriptionMs: Value(d.description.trim()),
              languagesJson: Value(jsonEncode(d.languages)),
              ownerId: Value(localOnly ? null : userId),
              visibility: Value(d.visibility),
              isLocalOnly: Value(localOnly),
              isDefault: const Value(false),
              updatedAt: Value(DateTime.now()),
            ),
          );
      await (db.delete(db.localWords)..where((t) => t.categoryId.equals(id))).go();
      await db.batch((b) {
        for (final (lang, list) in [('en', d.wordsEn), ('ms', d.wordsMs)]) {
          for (final w in list) {
            b.insert(
              db.localWords,
              LocalWordsCompanion.insert(categoryId: id, language: lang, word: w, canonicalWord: w),
              mode: InsertMode.insertOrIgnore,
            );
          }
        }
      });
    });
  }

  Future<void> setArchived(String id, bool archived, {bool online = true}) async {
    final existing = await row(id);
    if (existing == null || existing.isDefault) return;
    if (!existing.isLocalOnly && canUseServer && online) {
      await client!
          .from('categories')
          .update({'archived_at': archived ? DateTime.now().toUtc().toIso8601String() : null})
          .eq('id', id);
    }
    await (db.update(db.localCategories)..where((t) => t.id.equals(id))).write(
      LocalCategoriesCompanion(archived: Value(archived), updatedAt: Value(DateTime.now())),
    );
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(supabaseClientProvider),
    ref.watch(currentUserProvider)?.id,
  ),
);
