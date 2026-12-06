// Builds the bundled offline dictionary and the Supabase seed from the single
// vocabulary source in tool/vocab and tool/config.
//
//   dart run tool/build_vocab.dart
//
// Outputs:
//   assets/dictionaries/vocabulary.json  (offline single player)
//   assets/config/letter_profiles.json   (offline letter engine)
//   supabase/seed.sql                    (server categories, words, config)
//
// Fails (exit 1) on duplicate words or alias collisions inside a category.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import 'package:word_battle/core/text/word_normalizer.dart';

const _namespace = '6f1f9c3e-8b7a-4f43-9b51-2e9a0f6d1c11';

String categoryIdForSlug(String slug) =>
    const Uuid().v5(_namespace, 'wordbattle:category:$slug');

class _Entry {
  _Entry(this.word, this.aliases);
  final String word;
  final List<String> aliases;
}

class _Category {
  final meta = <String, String>{};
  final words = <String, List<_Entry>>{'en': [], 'ms': []};
}

Never _fail(String message) {
  stderr.writeln('build_vocab: $message');
  exit(1);
}

_Category _parse(File file) {
  final cat = _Category();
  var langs = <String>[];
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('#')) {
      final idx = line.indexOf(':');
      if (idx > 0) {
        cat.meta[line.substring(1, idx).trim()] = line.substring(idx + 1).trim();
      }
      continue;
    }
    if (line.startsWith('[') && line.endsWith(']')) {
      langs = line.substring(1, line.length - 1).split(',').map((s) => s.trim()).toList();
      for (final l in langs) {
        if (l != 'en' && l != 'ms') _fail('${file.path}: unknown language $l');
      }
      continue;
    }
    if (langs.isEmpty) _fail('${file.path}: word before a [lang] header: $line');
    final parts = line.split('|').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    for (final l in langs) {
      cat.words[l]!.add(_Entry(parts.first, parts.skip(1).toList()));
    }
  }
  for (final key in ['slug', 'name_en', 'name_ms']) {
    if (!cat.meta.containsKey(key)) _fail('${file.path}: missing "# $key:"');
  }
  // Validate keys and uniqueness per language.
  for (final lang in cat.words.keys) {
    final seen = <String, String>{};
    for (final e in cat.words[lang]!) {
      for (final w in [e.word, ...e.aliases]) {
        final key = matchKey(w);
        if (!isWellFormedKey(key)) _fail('${file.path} [$lang]: malformed "$w" -> "$key"');
        final prev = seen[key];
        if (prev != null) {
          _fail('${file.path} [$lang]: "$w" collides with "$prev" (key "$key")');
        }
        seen[key] = w;
      }
    }
  }
  return cat;
}

String _sql(String s) => "'${s.replaceAll("'", "''")}'";

String _sqlArray(List<String> items) =>
    items.isEmpty ? "'{}'::text[]" : 'array[${items.map(_sql).join(', ')}]::text[]';

List<String> _list(String? csv) =>
    (csv ?? '').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

void main() {
  final root = Directory.current.path;
  final version = int.parse(File('$root/tool/vocab/VERSION').readAsStringSync().trim());
  final files = Directory('$root/tool/vocab')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.txt'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final categories = files.map(_parse).toList();
  final profiles = jsonDecode(File('$root/tool/config/letter_profiles.json').readAsStringSync())
      as Map<String, dynamic>
    ..remove('_comment');
  final settings =
      jsonDecode(File('$root/tool/config/game_settings.json').readAsStringSync()) as Map<String, dynamic>;

  // ---------------------------------------------------------------- asset JSON
  var wordCount = 0;
  final catJson = <Map<String, dynamic>>[];
  for (final c in categories) {
    final slug = c.meta['slug']!;
    final languages = c.words.entries.where((e) => e.value.isNotEmpty).map((e) => e.key).toList();
    final words = <String, List<List<String>>>{};
    for (final lang in languages) {
      words[lang] = c.words[lang]!.map((e) => [e.word, ...e.aliases]).toList();
      wordCount += c.words[lang]!.fold(0, (n, e) => n + 1 + e.aliases.length);
    }
    catJson.add({
      'id': categoryIdForSlug(slug),
      'slug': slug,
      'name_en': c.meta['name_en'],
      'name_ms': c.meta['name_ms'],
      'description_en': c.meta['desc_en'] ?? '',
      'description_ms': c.meta['desc_ms'] ?? '',
      'aliases': [..._list(c.meta['aliases_en']), ..._list(c.meta['aliases_ms'])],
      'icon': c.meta['icon'] ?? 'category',
      'languages': languages,
      'words': words,
    });
  }
  final checksum = sha256.convert(utf8.encode(jsonEncode(catJson))).toString();
  final asset = {
    'version': version,
    'checksum': checksum,
    'word_count': wordCount,
    'categories': catJson,
  };
  Directory('$root/assets/dictionaries').createSync(recursive: true);
  Directory('$root/assets/config').createSync(recursive: true);
  File('$root/assets/dictionaries/vocabulary.json').writeAsStringSync(jsonEncode(asset));
  File('$root/assets/config/letter_profiles.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(profiles));

  // ------------------------------------------------------------------ seed.sql
  final sql = StringBuffer()
    ..writeln('-- GENERATED by tool/build_vocab.dart — do not edit by hand.')
    ..writeln('-- Dictionary version $version, $wordCount entries, checksum $checksum')
    ..writeln('-- Idempotent: safe to run repeatedly (supabase db push --include-seed).')
    ..writeln('begin;')
    ..writeln();

  sql.writeln('-- Game settings');
  settings.forEach((key, value) {
    final m = value as Map<String, dynamic>;
    sql.writeln('insert into public.game_settings(key, value, description) values '
        '(${_sql(key)}, ${_sql(jsonEncode(m['value']))}::jsonb, ${_sql(m['description'] as String)}) '
        'on conflict (key) do update set value = excluded.value, description = excluded.description;');
  });

  sql
    ..writeln()
    ..writeln('-- Letter profiles');
  profiles.forEach((lang, byDiff) {
    (byDiff as Map<String, dynamic>).forEach((diff, p) {
      final m = p as Map<String, dynamic>;
      sql.writeln('insert into public.letter_profiles(language, difficulty, weights, disabled_letters) values '
          '(${_sql(lang)}, ${_sql(diff)}, ${_sql(jsonEncode(m['weights']))}::jsonb, '
          '${_sqlArray((m['disabled'] as List).cast<String>())}) '
          'on conflict (language, difficulty) do update set weights = excluded.weights, '
          'disabled_letters = excluded.disabled_letters;');
    });
  });

  sql
    ..writeln()
    ..writeln('-- Default categories');
  for (final c in catJson) {
    sql.writeln('insert into public.categories(id, slug, is_default, visibility, name_en, name_ms, '
        'description_en, description_ms, aliases, languages, icon) values ('
        '${_sql(c['id'] as String)}, ${_sql(c['slug'] as String)}, true, \'public\', '
        '${_sql(c['name_en'] as String)}, ${_sql(c['name_ms'] as String)}, '
        '${_sql(c['description_en'] as String)}, ${_sql(c['description_ms'] as String)}, '
        '${_sqlArray((c['aliases'] as List).cast<String>())}, ${_sqlArray((c['languages'] as List).cast<String>())}, '
        '${_sql(c['icon'] as String)}) on conflict (id) do update set '
        'name_en = excluded.name_en, name_ms = excluded.name_ms, description_en = excluded.description_en, '
        'description_ms = excluded.description_ms, aliases = excluded.aliases, languages = excluded.languages, '
        'icon = excluded.icon, is_active = true, archived_at = null, deleted_at = null;');
  }

  sql
    ..writeln()
    ..writeln('-- Default vocabulary (replaced wholesale for default categories)')
    ..writeln('delete from public.category_words where category_id in '
        '(select id from public.categories where is_default);');
  for (final c in catJson) {
    final id = c['id'] as String;
    final words = c['words'] as Map<String, List<List<String>>>;
    words.forEach((lang, entries) {
      final rows = <String>[];
      for (final e in entries) {
        rows.add("(${_sql(id)}, ${_sql(lang)}, ${_sql(e.first)}, ${_sql(e.first)}, false, $version)");
        for (final alias in e.skip(1)) {
          rows.add("(${_sql(id)}, ${_sql(lang)}, ${_sql(alias)}, ${_sql(e.first)}, true, $version)");
        }
      }
      sql
        ..writeln('insert into public.category_words(category_id, language, word, canonical, is_alias, '
            'dictionary_version) values')
        ..writeln('${rows.join(',\n')};');
    });
  }

  sql
    ..writeln()
    ..writeln('-- Dictionary version')
    ..writeln('update public.dictionary_versions set is_current = false where is_current and version <> $version;')
    ..writeln('insert into public.dictionary_versions(version, word_count, checksum, notes, is_current) values '
        "($version, $wordCount, ${_sql(checksum)}, 'Default curated vocabulary', true) "
        'on conflict (version) do update set word_count = excluded.word_count, checksum = excluded.checksum, '
        'is_current = true;')
    ..writeln()
    ..writeln('commit;');
  File('$root/supabase/seed.sql').writeAsStringSync(sql.toString());

  stdout.writeln('build_vocab: ${catJson.length} categories, $wordCount entries, version $version');
}
