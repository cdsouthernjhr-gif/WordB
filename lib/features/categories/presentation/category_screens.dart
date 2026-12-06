import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/domain/game_enums.dart';
import '../../../services/database/app_database.dart';
import '../../../shared/widgets/common.dart';
import '../../single_player/presentation/single_player_setup_screen.dart' show categoryIcon;
import '../data/category_repository.dart';

final _categoryRowsProvider = FutureProvider<List<CategoryRow>>((ref) {
  ref.watch(vocabularyProvider);
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.localCategories)..orderBy([(t) => OrderingTerm.asc(t.nameEn)])).get();
});

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = context.localeCode;
    final bundle = ref.watch(vocabularyProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.categoryManagement)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/categories/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newCategory),
      ),
      body: AsyncView<List<CategoryRow>>(
        value: ref.watch(_categoryRowsProvider),
        builder: (rows) {
          final custom = rows.where((r) => !r.isDefault).toList();
          final defaults = rows.where((r) => r.isDefault).toList();
          int count(String id) =>
              (bundle?.index.wordCount(id, GameLanguage.en) ?? 0) + (bundle?.index.wordCount(id, GameLanguage.ms) ?? 0);
          String name(CategoryRow r) => locale == 'ms' ? r.nameMs : r.nameEn;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
            children: [
              SectionHeader(l.myCategories),
              if (custom.isEmpty) Padding(padding: const EdgeInsets.all(8), child: Text(l.noCustomCategories)),
              for (final r in custom)
                Card(
                  child: ListTile(
                    leading: Icon(categoryIcon(r.icon)),
                    title: Text(
                      name(r),
                      style: r.archived ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
                    ),
                    subtitle: Text(
                      [
                        l.wordsCount(count(r.id)),
                        if (r.isLocalOnly) l.localOnly,
                        if (r.archived) l.archived,
                        r.visibility == 'public' ? l.visibilityPublic : l.visibilityPrivate,
                      ].join(' · '),
                    ),
                    onTap: () => context.push('/categories/${r.id}'),
                    trailing: IconButton(
                      tooltip: r.archived ? l.unarchive : l.archive,
                      icon: Icon(r.archived ? Icons.unarchive_outlined : Icons.archive_outlined),
                      onPressed: () async {
                        try {
                          await ref
                              .read(categoryRepositoryProvider)
                              .setArchived(r.id, !r.archived, online: ref.read(isOnlineProvider));
                          ref.invalidate(vocabularyProvider);
                        } catch (e) {
                          if (context.mounted) showSnack(context, friendlyError(context, e), error: true);
                        }
                      },
                    ),
                  ),
                ),
              SectionHeader(l.defaultCategories),
              for (final r in defaults)
                ListTile(
                  leading: Icon(categoryIcon(r.icon)),
                  title: Text(name(r)),
                  subtitle: Text('${l.wordsCount(count(r.id))} · ${l.defaultReadOnly}'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class CategoryEditorScreen extends ConsumerStatefulWidget {
  const CategoryEditorScreen({super.key, this.categoryId});
  final String? categoryId;
  @override
  ConsumerState<CategoryEditorScreen> createState() => _CategoryEditorScreenState();
}

class _CategoryEditorScreenState extends ConsumerState<CategoryEditorScreen> {
  final _nameEn = TextEditingController();
  final _nameMs = TextEditingController();
  final _description = TextEditingController();
  final _wordsEn = TextEditingController();
  final _wordsMs = TextEditingController();
  String _visibility = 'private';
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.categoryId;
    if (id != null) {
      final repo = ref.read(categoryRepositoryProvider);
      final row = await repo.row(id);
      final words = await repo.words(id);
      if (row != null) {
        _nameEn.text = row.nameEn;
        _nameMs.text = row.nameMs;
        _description.text = row.descriptionEn;
        _visibility = row.visibility;
        _wordsEn.text = words['en']!.join('\n');
        _wordsMs.text = words['ms']!.join('\n');
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [_nameEn, _nameMs, _description, _wordsEn, _wordsMs]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final draft = CategoryDraft(
      nameEn: _nameEn.text,
      nameMs: _nameMs.text.trim().isEmpty ? _nameEn.text : _nameMs.text,
      description: _description.text,
      visibility: _visibility,
      wordsEn: CategoryDraft.parseWords(_wordsEn.text),
      wordsMs: CategoryDraft.parseWords(_wordsMs.text),
    );
    final problem = draft.validate();
    if (problem != null) {
      showSnack(context, problem == 'name' ? l.nameInvalid : l.errorWithCode(problem), error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(categoryRepositoryProvider).save(draft, id: widget.categoryId, online: ref.read(isOnlineProvider));
      ref.invalidate(vocabularyProvider);
      if (mounted) {
        showSnack(context, l.categorySaved);
        context.pop();
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final signedIn = ref.watch(currentUserProvider) != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryId == null ? l.newCategory : l.editCategory),
        actions: [IconButton(onPressed: _busy ? null : _save, icon: const Icon(Icons.check_rounded), tooltip: l.save)],
      ),
      body: _loading
          ? const LoadingView()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!signedIn) Text(l.localOnly, style: Theme.of(context).textTheme.bodySmall),
                TextField(
                  controller: _nameEn,
                  maxLength: 40,
                  decoration: InputDecoration(labelText: l.categoryNameEn),
                ),
                TextField(
                  controller: _nameMs,
                  maxLength: 40,
                  decoration: InputDecoration(labelText: l.categoryNameMs),
                ),
                TextField(
                  controller: _description,
                  maxLength: 200,
                  decoration: InputDecoration(labelText: l.description),
                ),
                if (signedIn) ...[
                  SectionHeader(l.visibility),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'private', label: Text(l.visibilityPrivate)),
                      ButtonSegment(value: 'public', label: Text(l.visibilityPublic)),
                    ],
                    selected: {_visibility},
                    onSelectionChanged: (s) => setState(() => _visibility = s.first),
                  ),
                ],
                SectionHeader('${l.wordList} (${l.english})'),
                TextField(
                  controller: _wordsEn,
                  minLines: 5,
                  maxLines: 12,
                  decoration: InputDecoration(hintText: l.wordListHint, border: const OutlineInputBorder()),
                ),
                SectionHeader('${l.wordList} (${l.malay})'),
                TextField(
                  controller: _wordsMs,
                  minLines: 5,
                  maxLines: 12,
                  decoration: InputDecoration(hintText: l.wordListHint, border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
              ],
            ),
    );
  }
}
