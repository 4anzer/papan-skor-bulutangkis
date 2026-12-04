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

class PlayerFormScreen extends ConsumerWidget {
  const PlayerFormScreen({super.key, this.playerId});

  final int? playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = playerId;
    if (id == null) return const _PlayerForm();
    return ref
        .watch(playersProvider)
        .when(
          data: (players) {
            final player = players
                .where((player) => player.id == id)
                .firstOrNull;
            if (player == null) return _status(context, _error(ref));
            return _PlayerForm(key: ValueKey(id), player: player);
          },
          error: (_, _) => _status(context, _error(ref)),
          loading: () => _status(
            context,
            const AppLoadingState(
              title: AppCopy.playersLoad,
              heights: [72, 72],
            ),
          ),
        );
  }

  Widget _error(WidgetRef ref) => AppErrorState(
    title: AppCopy.playersError,
    onRetry: () => ref.invalidate(playersProvider),
  );

  Widget _status(BuildContext context, Widget body) => AppScaffold(
    title: AppCopy.formEdit,
    onBack: () => goBack(context, AppRoutes.players),
    body: body,
  );
}

class _PlayerForm extends ConsumerStatefulWidget {
  const _PlayerForm({super.key, this.player});

  final Player? player;

  @override
  ConsumerState<_PlayerForm> createState() => _PlayerFormState();
}

class _PlayerFormState extends ConsumerState<_PlayerForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.player?.name);
  late final _club = TextEditingController(text: widget.player?.club);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _club.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    final club = _club.text.trim();
    final player = Player(
      id: widget.player?.id,
      name: name,
      club: club.isEmpty ? null : club,
      createdAt: widget.player?.createdAt ?? DateTime.now(),
    );
    setState(() => _saving = true);
    try {
      final saved = await ref.read(playersProvider.notifier).save(player);
      if (!mounted) return;
      showMessage(context, AppCopy.snackSaved);
      if (context.canPop()) {
        context.pop(saved);
      } else {
        context.goNamed(AppRoutes.players);
      }
    } catch (_) {
      if (mounted) showMessage(context, AppCopy.saveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    return AppScaffold(
      title: player == null ? AppCopy.formCreate : AppCopy.formEdit,
      onBack: () => goBack(context, AppRoutes.players),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppField(
              key: const ValueKey('player_name'),
              controller: _name,
              label: AppCopy.fieldName,
              hint: AppCopy.hintName,
              helper: AppCopy.helpName,
              maxLength: FormLimits.nameMax,
              validator: validatePlayerName,
              action: TextInputAction.next,
              enabled: !_saving,
            ),
            const SizedBox(height: 24),
            AppField(
              key: const ValueKey('player_club'),
              controller: _club,
              label: AppCopy.fieldClub,
              hint: AppCopy.hintClub,
              maxLength: FormLimits.clubMax,
              validator: validateClub,
              action: TextInputAction.done,
              enabled: !_saving,
            ),
            if (player != null) ...[
              const SizedBox(height: 24),
              TextButton(
                key: const ValueKey('delete_player'),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: _saving
                    ? null
                    : () async {
                        final deleted = await deletePlayer(
                          context,
                          ref,
                          player,
                        );
                        if (deleted && context.mounted) {
                          goBack(context, AppRoutes.players);
                        }
                      },
                child: const Text(AppCopy.deletePlayer),
              ),
            ],
          ],
        ),
      ),
      footer: FilledButton(
        key: const ValueKey('save_player'),
        onPressed: _saving ? null : _save,
        child: const Text(AppCopy.save),
      ),
    );
  }
}
