import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get localeCode => Localizations.localeOf(this).languageCode;
}

/// Maps server error codes (WB_<CODE>) and network errors to friendly text.
String friendlyError(BuildContext context, Object error) {
  final l = context.l10n;
  String? code;
  if (error is PostgrestException) code = error.message;
  if (error is WordBattleException) code = error.code;
  if (error is AuthException) return error.message;
  if (code != null) {
    code = code.startsWith('WB_') ? code.substring(3) : code;
    switch (code) {
      case 'ROOM_FULL':
        return l.err_ROOM_FULL;
      case 'ROOM_NOT_FOUND':
        return l.err_ROOM_NOT_FOUND;
      case 'NOT_HOST':
        return l.err_NOT_HOST;
      case 'NOT_ROOM_MEMBER':
        return l.err_NOT_ROOM_MEMBER;
      case 'PLAYERS_NOT_READY':
        return l.err_PLAYERS_NOT_READY;
      case 'NOT_ENOUGH_PLAYERS':
        return l.err_NOT_ENOUGH_PLAYERS;
      case 'LATE_SUBMISSION':
        return l.err_LATE_SUBMISSION;
      case 'ALREADY_ANSWERED':
        return l.err_ALREADY_ANSWERED;
      case 'ROUND_CLOSED':
        return l.err_ROUND_CLOSED;
      case 'NOT_ELIGIBLE':
        return l.err_NOT_ELIGIBLE;
      case 'RATE_LIMITED':
        return l.err_RATE_LIMITED;
      case 'DISPUTE_WINDOW_CLOSED':
        return l.err_DISPUTE_WINDOW_CLOSED;
      case 'TOO_MANY_DISPUTES':
        return l.err_TOO_MANY_DISPUTES;
      case 'ALREADY_DISPUTED':
        return l.err_ALREADY_DISPUTED;
      case 'DISPUTES_PENDING':
        return l.err_DISPUTES_PENDING;
      case 'KICKED_FROM_ROOM':
        return l.err_KICKED_FROM_ROOM;
      case 'NOT_AUTHENTICATED':
        return l.err_NOT_AUTHENTICATED;
      case 'INVALID_DISPLAY_NAME':
        return l.err_INVALID_DISPLAY_NAME;
    }
    return l.errorWithCode(code);
  }
  return l.errorGeneric;
}

class WordBattleException implements Exception {
  const WordBattleException(this.code);
  final String code;
  @override
  String toString() => 'WordBattleException($code)';
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? AppTheme.danger : null));
}

/// Short sound + haptic cues, gated by the user's setting.
class GameFeedback {
  const GameFeedback._();

  static void success(WidgetRef ref) {
    if (!ref.read(settingsProvider).soundOn) return;
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
  }

  static void error(WidgetRef ref) {
    if (!ref.read(settingsProvider).soundOn) return;
    HapticFeedback.heavyImpact();
  }

  static void tick(WidgetRef ref) {
    if (!ref.read(settingsProvider).soundOn) return;
    HapticFeedback.selectionClick();
  }
}

/// Big animated starting-letter tile. Rolls through letters when it changes.
class LetterTile extends StatefulWidget {
  const LetterTile({super.key, required this.letter, this.size = 140, this.hidden = false});
  final String letter;
  final double size;
  final bool hidden;

  @override
  State<LetterTile> createState() => _LetterTileState();
}

class _LetterTileState extends State<LetterTile> with SingleTickerProviderStateMixin {
  late final AnimationController _roll = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));
  final _random = Random();
  String _shown = '';

  @override
  void initState() {
    super.initState();
    _shown = widget.letter;
    _roll.addListener(() {
      if (_roll.isAnimating && _roll.value < 0.85) {
        setState(() => _shown = String.fromCharCode(65 + _random.nextInt(26)));
      } else if (_shown != widget.letter) {
        setState(() => _shown = widget.letter);
      }
    });
    _roll.forward(from: 0);
  }

  @override
  void didUpdateWidget(LetterTile old) {
    super.didUpdateWidget(old);
    if (old.letter != widget.letter) _roll.forward(from: 0);
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${context.l10n.startingLetter}: ${widget.hidden ? '?' : widget.letter}',
      child: AnimatedBuilder(
        animation: _roll,
        builder: (context, _) {
          final scale = 1 + 0.12 * sin(_roll.value * pi);
          return Transform.scale(
            scale: scale,
            child: Container(
              width: widget.size,
              height: widget.size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppTheme.letterGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(widget.size * 0.24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.letterGradient.first.withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ExcludeSemantics(
                child: Text(
                  widget.hidden ? '?' : _shown,
                  style: TextStyle(
                    fontSize: widget.size * 0.62,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Large readable countdown ring.
class CountdownRing extends StatelessWidget {
  const CountdownRing({super.key, required this.remaining, required this.total, this.size = 112});
  final Duration remaining;
  final Duration total;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fraction = total.inMilliseconds == 0 ? 0.0 : remaining.inMilliseconds / total.inMilliseconds;
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    final color = fraction > 0.5
        ? AppTheme.success
        : fraction > 0.2
        ? AppTheme.warning
        : AppTheme.danger;
    final label = seconds >= 60 ? '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}' : '$seconds';
    return Semantics(
      label: '${context.l10n.timeLeft}: ${context.l10n.secondsLong(seconds)}',
      liveRegion: seconds <= 10,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: fraction.clamp(0, 1),
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
            Center(
              child: ExcludeSemantics(
                child: Text(
                  label,
                  style: TextStyle(fontSize: size * 0.32, fontWeight: FontWeight.w900, color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConnectivityBadge extends ConsumerWidget {
  const ConnectivityBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider);
    final l = context.l10n;
    return Tooltip(
      message: online ? l.online : l.offline,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Icon(
          online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
          color: online ? AppTheme.success : AppTheme.danger,
          semanticLabel: online ? l.online : l.offline,
        ),
      ),
    );
  }
}

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isOnlineProvider)) return const SizedBox.shrink();
    return Material(
      color: AppTheme.warning.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded),
            const SizedBox(width: 10),
            Expanded(child: Text(message ?? context.l10n.offlineBanner)),
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: AppTheme.danger),
          const SizedBox(height: 12),
          Text(friendlyError(context, error), textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ],
      ),
    ),
  );
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(label: context.l10n.loading, child: const CircularProgressIndicator()),
  );
}

/// Renders an AsyncValue with consistent loading and error states.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.builder, this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () => const LoadingView(),
    error: (e, _) => ErrorView(error: e, onRetry: onRetry),
  );
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.icon, this.color});
  final String label;
  final String value;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) Icon(icon, color: color ?? theme.colorScheme.primary),
            const SizedBox(height: 6),
            Text(value, style: theme.textTheme.titleLarge?.copyWith(color: color)),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Row(
      children: [
        Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
        ?trailing,
      ],
    ),
  );
}

/// A large tappable gradient card, used for mode selection.
class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
    this.enabled = true,
    this.footer,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;
  final bool enabled;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: title,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
            child: InkWell(
              onTap: enabled ? onTap : null,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    Icon(icon, size: 54, color: Colors.white),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.white, height: 1.3)),
                          if (footer != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              footer!,
                              style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({super.key, required this.avatar, this.size = 40, this.online});
  final String avatar;
  final double size;
  final bool? online;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: size / 2,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(avatarEmoji[avatar] ?? '🙂', style: TextStyle(fontSize: size * 0.55)),
        ),
        if (online != null)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: BoxDecoration(
                color: online! ? AppTheme.success : Colors.grey,
                shape: BoxShape.circle,
                border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

String formatDuration(int totalSeconds) {
  final m = totalSeconds ~/ 60;
  final s = totalSeconds % 60;
  if (m == 0) return '${s}s';
  if (s == 0) return '${m}m';
  return '${m}m ${s}s';
}
