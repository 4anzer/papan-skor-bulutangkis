import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../providers/app_providers.dart';
import '../ui/copy.dart';
import 'app_states.dart';

class PlayerPickerSheet extends ConsumerStatefulWidget {
  const PlayerPickerSheet({
    super.key,
    required this.sideAIds,
    required this.sideBIds,
  });

  final List<int?> sideAIds;
  final List<int?> sideBIds;
  static const createPlayer = 'create_player';

  @override
  ConsumerState<PlayerPickerSheet> createState() => _PlayerPickerSheetState();
}

class _PlayerPickerSheetState extends ConsumerState<PlayerPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final panelHeight = MediaQuery.sizeOf(context).height * 0.7;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: panelHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(
                  AppCopy.pickPlayer,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              Expanded(
                child: ref
                    .watch(playersProvider)
                    .when(
                      loading: () => const AppLoadingState(
                        title: AppCopy.playersLoad,
                        heights: [56, 56, 56],
                      ),
                      error: (_, _) => AppErrorState(
                        title: AppCopy.playersError,
                        onRetry: () => ref.invalidate(playersProvider),
                      ),
                      data: (players) => _list(players),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(List<Player> players) {
    if (players.isEmpty) {
      return AppEmptyState(
        title: AppCopy.playersEmpty,
        action: FilledButton(
          key: const ValueKey('picker_add_player_empty'),
          onPressed: () =>
              Navigator.pop(context, PlayerPickerSheet.createPlayer),
          child: const Text(AppCopy.playersAddFull),
        ),
      );
    }
    final shown = players.where((player) {
      return player.name.toLowerCase().contains(_query) ||
          (player.club?.toLowerCase().contains(_query) ?? false);
    }).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            key: const ValueKey('picker_search'),
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: AppCopy.pickSearch,
            ),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? const AppEmptyState(title: AppCopy.playersNoHit)
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: shown.length,
                  itemBuilder: (context, index) {
                    final player = shown[index];
                    final selected = isPlayerPicked(
                      player.id!,
                      sideA: widget.sideAIds,
                      sideB: widget.sideBIds,
                    );
                    return ListTile(
                      key: ValueKey('pick_player_${player.id}'),
                      enabled: !selected,
                      title: Text(player.name),
                      subtitle: Text(
                        selected
                            ? AppCopy.picked
                            : player.club ?? AppCopy.noClub,
                      ),
                      onTap: selected
                          ? null
                          : () => Navigator.pop(context, player),
                    );
                  },
                ),
        ),
        TextButton(
          key: const ValueKey('picker_add_player'),
          onPressed: () =>
              Navigator.pop(context, PlayerPickerSheet.createPlayer),
          child: const Text(AppCopy.playersAddFull),
        ),
      ],
    );
  }
}
