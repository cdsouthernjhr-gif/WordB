import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../services/sync/sync_coordinator.dart';
import '../../../shared/widgets/common.dart';

/// After signing in, offers to attach this device's guest results to the
/// account. Only sessions stored on this device can be linked, and they are
/// uploaded as locally recorded (unverified) results.
Future<void> offerGuestLink(BuildContext context, WidgetRef ref) async {
  final user = ref.read(currentUserProvider);
  if (user == null) return;
  final repo = ref.read(sessionRepositoryProvider);
  final count = await repo.guestSessionCount();
  if (count == 0 || !context.mounted) return;
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.linkGuestTitle),
      content: Text(l.linkGuestBody(count)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.no)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.linkGuestAction)),
      ],
    ),
  );
  if (ok != true) return;
  final linked = await repo.linkGuestSessions(user.id);
  ref.read(syncCoordinatorProvider).syncNow();
  if (context.mounted) showSnack(context, l.linkedGames(linked));
}
