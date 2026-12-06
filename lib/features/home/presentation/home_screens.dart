import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/settings.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/common.dart';
import '../../authentication/data/auth_repository.dart';
import '../../../services/sync/sync_coordinator.dart';
import '../../single_player/presentation/single_player_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(profileProvider).value;
    final settings = ref.watch(settingsProvider);
    final best = ref.watch(personalBestProvider).value;
    final name = profile?.displayName ?? (settings.displayName.isEmpty ? l.guestMode : settings.displayName);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          const ConnectivityBadge(),
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: AvatarBadge(avatar: profile?.avatar ?? settings.avatar, size: 48),
                title: Text(name, style: Theme.of(context).textTheme.titleMedium),
                subtitle: Text(user == null ? l.notSignedIn : (user.isAnonymous ? l.guestMode : (user.email ?? ''))),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/profile'),
              ),
            ),
            const SizedBox(height: 24),
            Center(child: const LetterTile(letter: 'W', size: 110)),
            const SizedBox(height: 12),
            Center(child: Text(l.tagline, style: Theme.of(context).textTheme.titleMedium)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push('/mode'),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l.play),
            ),
            if (best != null) ...[
              const SizedBox(height: 12),
              Center(child: Text('${l.personalBest}: ${best.row.finalScore}')),
            ],
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.7,
              children: [
                _HomeTile(icon: Icons.bar_chart_rounded, label: l.statistics, route: '/stats'),
                _HomeTile(icon: Icons.emoji_events_rounded, label: l.leaderboard, route: '/leaderboard'),
                _HomeTile(icon: Icons.history_rounded, label: l.history, route: '/history'),
                _HomeTile(icon: Icons.category_rounded, label: l.myCategories, route: '/categories'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push(route),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 30),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.titleSmall),
          ],
        ),
      ),
    ),
  );
}

class GameModeScreen extends ConsumerWidget {
  const GameModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final online = ref.watch(isOnlineProvider);
    final configured = ref.watch(supabaseClientProvider) != null;
    final multiplayerFooter = !configured ? l.serverNotConfigured : (!online ? l.requiresInternet : null);
    return Scaffold(
      appBar: AppBar(title: Text(l.chooseMode), actions: const [ConnectivityBadge()]),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GradientCard(
              title: l.multiplayerMode,
              subtitle: l.multiplayerModeDesc,
              icon: Icons.groups_rounded,
              colors: AppTheme.multiplayerGradient,
              enabled: configured && online,
              footer: multiplayerFooter,
              onTap: () {
                if (ref.read(currentUserProvider) == null) {
                  context.push('/login', extra: '/mp');
                } else {
                  context.push('/mp');
                }
              },
            ),
            const SizedBox(height: 18),
            GradientCard(
              title: l.singlePlayerMode,
              subtitle: l.singlePlayerModeDesc,
              icon: Icons.person_rounded,
              colors: AppTheme.singleGradient,
              onTap: () => context.push('/single'),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final vocab = ref.watch(vocabularyProvider).value;
    final pending = ref.watch(pendingSyncProvider).value ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeader(l.appLanguage),
          SegmentedButton<String?>(
            segments: [
              ButtonSegment(value: null, label: Text(l.themeSystem)),
              ButtonSegment(value: 'en', label: Text(l.english)),
              ButtonSegment(value: 'ms', label: Text(l.malay)),
            ],
            selected: {settings.localeCode},
            onSelectionChanged: (s) => notifier.setLocale(s.first),
          ),
          SectionHeader(l.theme),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l.themeSystem),
                icon: const Icon(Icons.brightness_auto),
              ),
              ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight), icon: const Icon(Icons.light_mode)),
              ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark), icon: const Icon(Icons.dark_mode)),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => notifier.setThemeMode(s.first),
          ),
          const SizedBox(height: 12),
          SwitchListTile(title: Text(l.soundEffects), value: settings.soundOn, onChanged: notifier.setSound),
          SwitchListTile(
            title: Text(l.allowPause),
            subtitle: Text(l.allowPauseDesc),
            value: settings.allowPause,
            onChanged: notifier.setAllowPause,
          ),
          SectionHeader(l.dictionary),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: Text(vocab == null ? l.loading : l.dictionaryStatus(vocab.status.version, vocab.status.wordCount)),
              trailing: TextButton(
                onPressed: () async {
                  final updated = await ref.read(syncCoordinatorProvider).checkDictionary();
                  if (context.mounted) showSnack(context, updated ? l.dictionaryUpdated : l.dictionaryUpToDate);
                },
                child: Text(l.checkForUpdates),
              ),
            ),
          ),
          if (pending > 0) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_upload_outlined),
                title: Text(l.pendingUploads(pending)),
                trailing: TextButton(
                  onPressed: () async {
                    await ref.read(syncCoordinatorProvider).syncNow();
                    ref.invalidate(pendingSyncProvider);
                  },
                  child: Text(l.syncNow),
                ),
              ),
            ),
          ],
          SectionHeader(l.about),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text('${l.appTitle} $appVersion'),
              subtitle: Text(l.scoringRulesBody),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  String _avatar = 'fox';
  bool _loaded = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 24) {
      showSnack(context, l.nameInvalid, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      ref.read(settingsProvider.notifier).setIdentity(displayName: name, avatar: _avatar);
      if (ref.read(currentUserProvider) != null) {
        await ref
            .read(authRepositoryProvider)
            .updateProfile(
              displayName: name,
              avatar: _avatar,
              preferredLanguage: context.localeCode == 'ms' ? 'ms' : 'en',
            );
        ref.invalidate(profileProvider);
      }
      if (mounted) showSnack(context, l.profileSaved);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(settingsProvider);
    if (!_loaded && !profile.isLoading) {
      _loaded = true;
      _name.text = profile.value?.displayName ?? settings.displayName;
      _avatar = profile.value?.avatar ?? settings.avatar;
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.profile)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: AvatarBadge(avatar: _avatar, size: 96)),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in avatarEmoji.keys)
                ChoiceChip(
                  label: Text(avatarEmoji[a]!, style: const TextStyle(fontSize: 22)),
                  selected: a == _avatar,
                  onSelected: (_) => setState(() => _avatar = a),
                  tooltip: a,
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            maxLength: 24,
            decoration: InputDecoration(labelText: l.displayName),
          ),
          FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
          const Divider(height: 40),
          if (user == null) ...[
            Text(l.notSignedIn, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => context.push('/login'), child: Text(l.login)),
            TextButton(onPressed: () => context.push('/register'), child: Text(l.register)),
          ] else ...[
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(user.isAnonymous ? l.guestMode : (user.email ?? '')),
              subtitle: user.isAnonymous ? Text(l.guestAccountNote) : null,
            ),
            if (user.isAnonymous) OutlinedButton(onPressed: () => context.push('/register'), child: Text(l.register)),
            TextButton.icon(
              onPressed: () async {
                await ref.read(authRepositoryProvider).signOut();
                if (context.mounted) context.go('/home');
              },
              icon: const Icon(Icons.logout),
              label: Text(l.logout),
            ),
          ],
        ],
      ),
    );
  }
}
