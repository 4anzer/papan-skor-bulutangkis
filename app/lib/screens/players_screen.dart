import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../providers/app_providers.dart';
import '../router/app_router.dart';
import '../ui/copy.dart';
import '../widgets/app_components.dart';
import '../widgets/app_states.dart';
import '../widgets/player_actions.dart';

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  String _query = '';

  void _add() => context.pushNamed(AppRoutes.newPlayer);

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playersProvider);
    return AppScaffold(
      title: AppCopy.playersTitle,
      actions: [
        TextButton(onPressed: _add, child: const Text(AppCopy.playersAdd)),
        const SizedBox(width: 8),
      ],
      body: players.when(
        loading: () => const AppLoadingState(
          title: AppCopy.playersLoad,
          heights: [64, 64, 64, 64],
        ),
        error: (_, _) => AppErrorState(
          title: AppCopy.playersError,
          onRetry: () => ref.invalidate(playersProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return AppEmptyState(
              title: AppCopy.playersEmpty,
              action: FilledButton(
                key: const ValueKey('add_player'),
                onPressed: _add,
                child: const Text(AppCopy.playersAddFull),
              ),
            );
          }
          final shown = items.where((player) {
            return player.name.toLowerCase().contains(_query) ||
                (player.club?.toLowerCase().contains(_query) ?? false);
          }).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  key: const ValueKey('search_players'),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: AppCopy.playersSearch,
                  ),
                  onChanged: (value) => setState(() {
                    _query = value.trim().toLowerCase();
                  }),
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? const AppEmptyState(title: AppCopy.playersNoHit)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: shown.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) =>
                            _PlayerTile(player: shown[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

enum _PlayerAction { edit, delete }

class _PlayerTile extends ConsumerWidget {
  const _PlayerTile({required this.player});

  final Player player;

  Future<void> _edit(BuildContext context) {
    return context.pushNamed<void>(
      AppRoutes.editPlayer,
      pathParameters: {'id': '${player.id}'},
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey(player.id),
      background: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(Icons.edit_outlined, color: theme.colorScheme.primary),
        ),
      ),
      secondaryBackground: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(Icons.delete_outline, color: theme.colorScheme.error),
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await _edit(context);
        } else {
          await deletePlayer(context, ref, player);
        }
        return false;
      },
      child: ListTile(
        minTileHeight: 64,
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        title: Text(player.name, style: theme.textTheme.titleMedium),
        subtitle: Text(player.club ?? AppCopy.noClub),
        onTap: () => _edit(context),
        trailing: PopupMenuButton<_PlayerAction>(
          key: ValueKey('player_menu_${player.id}'),
          tooltip: AppCopy.menuLabel(player.name),
          icon: const Icon(Icons.more_vert),
          onSelected: (action) {
            switch (action) {
              case _PlayerAction.edit:
                _edit(context);
              case _PlayerAction.delete:
                deletePlayer(context, ref, player);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: _PlayerAction.edit, child: Text(AppCopy.edit)),
            PopupMenuItem(
              value: _PlayerAction.delete,
              child: Text(AppCopy.delete),
            ),
          ],
        ),
      ),
    );
  }
}
