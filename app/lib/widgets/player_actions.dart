import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../data/player_repository.dart';
import '../providers/app_providers.dart';
import '../ui/copy.dart';
import 'app_components.dart';

Future<bool> deletePlayer(
  BuildContext context,
  WidgetRef ref,
  Player player,
) async {
  final confirmed = await confirmAction(
    context,
    title: AppCopy.deletePlayerTitle,
    message: AppCopy.deletePlayerBody(player.name),
    confirmLabel: AppCopy.delete,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;
  try {
    await ref.read(playersProvider.notifier).delete(player.id!);
    return true;
  } on PlayerInActiveMatch {
    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppCopy.deleteBlockedTitle),
        content: const Text(AppCopy.deleteBlockedBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(AppCopy.ok),
          ),
        ],
      ),
    );
  } catch (_) {
    if (context.mounted) showMessage(context, AppCopy.deleteError);
  }
  return false;
}
