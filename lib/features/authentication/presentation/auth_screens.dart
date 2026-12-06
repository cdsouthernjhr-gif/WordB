import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/settings.dart';
import '../../../shared/widgets/common.dart';
import '../../single_player/presentation/link_guest_dialog.dart';
import '../data/auth_repository.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.redirectTo});
  final String? redirectTo;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _afterSignIn() async {
    if (!mounted) return;
    await offerGuestLink(context, ref);
    if (mounted) context.go(widget.redirectTo ?? '/home');
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signIn(_email.text, _password.text);
      await _afterSignIn();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _guest() async {
    setState(() => _busy = true);
    try {
      final settings = ref.read(settingsProvider);
      final name = settings.displayName.isEmpty ? context.l10n.guestMode : settings.displayName;
      await ref.read(authRepositoryProvider).signInAsGuest(name);
      await _afterSignIn();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final configured = ref.watch(supabaseClientProvider) != null;
    return Scaffold(
      appBar: AppBar(title: Text(l.login)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (!configured) ...[Text(l.serverNotConfigured, textAlign: TextAlign.center), const SizedBox(height: 16)],
            const OfflineBanner(),
            Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _email,
                      decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.email_outlined)),
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      validator: (v) => _emailPattern.hasMatch(v?.trim() ?? '') ? null : l.invalidEmail,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      decoration: InputDecoration(labelText: l.password, prefixIcon: const Icon(Icons.lock_outline)),
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      validator: (v) => (v ?? '').length >= 8 ? null : l.passwordTooShort,
                      onFieldSubmitted: (_) => _login(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _busy || !configured ? null : _login, child: Text(l.login)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => context.pushReplacement('/register', extra: widget.redirectTo),
              child: Text(l.noAccount),
            ),
            const Divider(height: 32),
            OutlinedButton.icon(
              onPressed: _busy || !configured ? null : _guest,
              icon: const Icon(Icons.person_outline),
              label: Text(l.continueAsGuest),
            ),
            const SizedBox(height: 8),
            Text(l.guestAccountNote, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.redirectTo});
  final String? redirectTo;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name.text = ref.read(settingsProvider).displayName;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final l = context.l10n;
    try {
      ref.read(settingsProvider.notifier).setIdentity(displayName: _name.text.trim());
      final active = await ref.read(authRepositoryProvider).signUp(_email.text, _password.text, _name.text);
      if (!mounted) return;
      if (active) {
        await offerGuestLink(context, ref);
        if (mounted) context.go(widget.redirectTo ?? '/home');
      } else {
        showSnack(context, l.checkEmailToConfirm);
        context.pushReplacement('/login', extra: widget.redirectTo);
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
    final configured = ref.watch(supabaseClientProvider) != null;
    return Scaffold(
      appBar: AppBar(title: Text(l.register)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (!configured) Text(l.serverNotConfigured, textAlign: TextAlign.center),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l.displayName, prefixIcon: const Icon(Icons.badge_outlined)),
                maxLength: 24,
                validator: (v) {
                  final t = v?.trim() ?? '';
                  return t.isEmpty || t.length > 24 ? l.nameInvalid : null;
                },
              ),
              TextFormField(
                controller: _email,
                decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.email_outlined)),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => _emailPattern.hasMatch(v?.trim() ?? '') ? null : l.invalidEmail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(labelText: l.password, prefixIcon: const Icon(Icons.lock_outline)),
                obscureText: true,
                validator: (v) => (v ?? '').length >= 8 ? null : l.passwordTooShort,
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _busy || !configured ? null : _register, child: Text(l.register)),
              TextButton(
                onPressed: () => context.pushReplacement('/login', extra: widget.redirectTo),
                child: Text(l.haveAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
