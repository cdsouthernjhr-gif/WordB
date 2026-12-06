import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/vocabulary/vocabulary.dart';
import '../../../services/database/app_database.dart';

const String vocabularyAssetPath = 'assets/dictionaries/vocabulary.json';

class DictionaryStatus {
  const DictionaryStatus({required this.version, required this.wordCount, required this.source});
  final int version;
  final int wordCount;

  /// bundled | server
  final String source;
}

/// Installs and updates the local vocabulary used for offline validation.
///
/// * First launch: the bundled asset is imported, so single player works
///   offline immediately.
/// * When online: a newer server dictionary version replaces the default
///   vocabulary in one transaction. Custom categories are never touched.
class DictionaryService {
  DictionaryService(this.db, {AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AppDatabase db;
  final AssetBundle _bundle;

  Future<DictionaryStatus> ensureInstalled() async {
    final raw = await _bundle.loadString(vocabularyAssetPath);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final bundledVersion = data['version'] as int;
    final installed = int.tryParse(await db.meta('dictionary_version') ?? '') ?? 0;
    final checksum = await db.meta('dictionary_checksum');

    if (installed < bundledVersion || (installed == bundledVersion && checksum != data['checksum'])) {
      await _replaceDefaults(
        categories: (data['categories'] as List).cast<Map<String, dynamic>>(),
        version: bundledVersion,
        checksum: data['checksum'] as String,
        source: 'bundled',
      );
    }
    return status();
  }

  Future<DictionaryStatus> status() async {
    final count = db.localWords.id.count();
    final row = await (db.selectOnly(db.localWords)..addColumns([count])).getSingle();
    return DictionaryStatus(
      version: int.tryParse(await db.meta('dictionary_version') ?? '') ?? 0,
      wordCount: row.read(count) ?? 0,
      source: await db.meta('dictionary_source') ?? 'bundled',
    );
  }

  Future<void> _replaceDefaults({
    required List<Map<String, dynamic>> categories,
    required int version,
    required String checksum,
    required String source,
  }) async {
    await db.transaction(() async {
      final defaultIds = await (db.select(
        db.localCategories,
      )..where((t) => t.isDefault.equals(true))).map((r) => r.id).get();
      await (db.delete(db.localWords)..where((t) => t.categoryId.isIn(defaultIds))).go();

      for (final c in categories) {
        final id = c['id'] as String;
        await db
            .into(db.localCategories)
            .insertOnConflictUpdate(
              LocalCategoriesCompanion.insert(
                id: id,
                slug: Value(c['slug'] as String?),
                nameEn: c['name_en'] as String,
                nameMs: c['name_ms'] as String,
                descriptionEn: Value((c['description_en'] as String?) ?? ''),
                descriptionMs: Value((c['description_ms'] as String?) ?? ''),
                aliasesJson: Value(jsonEncode(c['aliases'] ?? const [])),
                icon: Value((c['icon'] as String?) ?? 'category'),
                languagesJson: Value(jsonEncode(c['languages'] ?? const ['en', 'ms'])),
                isDefault: const Value(true),
                visibility: const Value('public'),
              ),
            );
        final words = (c['words'] as Map<String, dynamic>?) ?? const {};
        await db.batch((b) {
          words.forEach((lang, entries) {
            for (final e in (entries as List).cast<List<dynamic>>()) {
              final list = e.cast<String>();
              b.insert(
                db.localWords,
                LocalWordsCompanion.insert(categoryId: id, language: lang, word: list.first, canonicalWord: list.first),
                mode: InsertMode.insertOrIgnore,
              );
              for (final alias in list.skip(1)) {
                b.insert(
                  db.localWords,
                  LocalWordsCompanion.insert(
                    categoryId: id,
                    language: lang,
                    word: alias,
                    canonicalWord: list.first,
                    isAlias: const Value(true),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
              }
            }
          });
        });
      }
      await db.setMeta('dictionary_version', '$version');
      await db.setMeta('dictionary_checksum', checksum);
      await db.setMeta('dictionary_source', source);
    });
  }

  /// Downloads the current server vocabulary when it is newer than the
  /// installed one. Returns true when an update was installed.
  Future<bool> updateFromServer(SupabaseClient client) async {
    final current = await client
        .from('dictionary_versions')
        .select('version, checksum')
        .eq('is_current', true)
        .maybeSingle();
    if (current == null) return false;
    final serverVersion = current['version'] as int;
    final installed = int.tryParse(await db.meta('dictionary_version') ?? '') ?? 0;
    if (serverVersion <= installed) return false;

    final cats =
        (await client
                .from('categories')
                .select('id, slug, name_en, name_ms, description_en, description_ms, aliases, languages, icon')
                .eq('is_default', true)
                .eq('is_active', true))
            .cast<Map<String, dynamic>>();

    final wordsByCategory = <String, Map<String, Map<String, List<String>>>>{};
    const page = 1000;
    for (var from = 0; ; from += page) {
      final rows =
          (await client
                  .from('category_words')
                  .select('category_id, language, word, canonical, is_alias, categories!inner(is_default)')
                  .eq('categories.is_default', true)
                  .order('id')
                  .range(from, from + page - 1))
              .cast<Map<String, dynamic>>();
      for (final r in rows) {
        final byLang = wordsByCategory.putIfAbsent(r['category_id'] as String, () => {});
        final groups = byLang.putIfAbsent(r['language'] as String, () => {});
        // Group aliases under their canonical key; canonical word goes first.
        final key = r['canonical'] as String;
        final group = groups.putIfAbsent(key, () => []);
        if (r['is_alias'] == true) {
          group.add(r['word'] as String);
        } else {
          group.insert(0, r['word'] as String);
        }
      }
      if (rows.length < page) break;
    }

    final categories = [
      for (final c in cats)
        {
          ...c,
          'words': {
            for (final lang in (wordsByCategory[c['id']] ?? const {}).entries)
              lang.key: [
                for (final g in lang.value.values)
                  if (g.isNotEmpty) g,
              ],
          },
        },
    ];
    await _replaceDefaults(
      categories: categories,
      version: serverVersion,
      checksum: current['checksum'] as String,
      source: 'server',
    );
    return true;
  }

  // ---------------------------------------------------------------- reading
  Future<List<WordCategory>> categories({bool includeArchived = false}) async {
    final query = db.select(db.localCategories)
      ..orderBy([(t) => OrderingTerm.desc(t.isDefault), (t) => OrderingTerm.asc(t.nameEn)]);
    if (!includeArchived) query.where((t) => t.archived.equals(false));
    return (await query.get()).map(categoryFromRow).toList();
  }

  Future<VocabularyIndex> loadIndex() async {
    final rows = await db.select(db.localWords).get();
    return VocabularyIndex(
      rows.map(
        (r) => VocabularyEntry(
          categoryId: r.categoryId,
          language: r.language,
          word: r.word,
          canonicalWord: r.canonicalWord,
          isAlias: r.isAlias,
        ),
      ),
    );
  }

  static WordCategory categoryFromRow(CategoryRow r) => WordCategory(
    id: r.id,
    slug: r.slug,
    nameEn: r.nameEn,
    nameMs: r.nameMs,
    descriptionEn: r.descriptionEn,
    descriptionMs: r.descriptionMs,
    aliases: (jsonDecode(r.aliasesJson) as List).cast<String>(),
    icon: r.icon,
    languages: (jsonDecode(r.languagesJson) as List).cast<String>(),
    isDefault: r.isDefault,
    ownerId: r.ownerId,
    visibility: r.visibility,
    archived: r.archived,
  );
}
