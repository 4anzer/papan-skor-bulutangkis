import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../providers/app_providers.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';
import '../ui/copy.dart';
import '../widgets/app_components.dart';
import '../widgets/player_picker_sheet.dart';

class MatchSetupScreen extends ConsumerStatefulWidget {
  const MatchSetupScreen({super.key});

  @override
  ConsumerState<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends ConsumerState<MatchSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _tournament = TextEditingController();
  final _notes = TextEditingController();
  final _slots = {
    for (final side in Side.values) side: <Player?>[null, null],
  };
  MatchType _type = MatchType.singles;
  Side? _firstServer;
  String? _selectionError;
  bool _asking = false;
  bool _saving = false;

  bool get _dirty =>
      _type != MatchType.singles ||
      _firstServer != null ||
      _slots.values.expand((side) => side).any((player) => player != null) ||
      _tournament.text.isNotEmpty ||
      _notes.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _tournament.addListener(_refreshDraft);
    _notes.addListener(_refreshDraft);
  }

  void _refreshDraft() => setState(() {});

  @override
  void dispose() {
    _tournament.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _requestBack() async {
    if (_saving || _asking) return;
    if (!_dirty) {
      goBack(context, AppRoutes.home);
      return;
    }
    _asking = true;
    final discard = await confirmAction(
      context,
      title: AppCopy.discardTitle,
      message: AppCopy.discardBody,
      confirmLabel: AppCopy.discard,
      cancelLabel: AppCopy.stay,
    );
    _asking = false;
    if (discard && mounted) goBack(context, AppRoutes.home);
  }

  void _changeType(MatchType type) {
    setState(() {
      _type = type;
      _selectionError = null;
      if (type == MatchType.singles) {
        for (final players in _slots.values) {
          players[1] = null;
        }
      }
    });
  }

  Future<void> _pick(Side side, int index) async {
    FocusScope.of(context).unfocus();
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => PlayerPickerSheet(
        sideAIds: _playerIds(Side.a),
        sideBIds: _playerIds(Side.b),
      ),
    );
    if (!mounted) return;
    final player = switch (result) {
      Player player => player,
      PlayerPickerSheet.createPlayer => await context.pushNamed<Player>(
        AppRoutes.newPlayer,
      ),
      _ => null,
    };
    if (player == null || !mounted) return;
    setState(() {
      _slots[side]![index] = player;
      _selectionError = null;
    });
  }

  Future<void> _start() async {
    if (_saving) return;
    final sideA = _playerIds(Side.a);
    final sideB = _playerIds(Side.b);
    final error = validateMatchSetup(
      type: _type,
      sideA: sideA,
      sideB: sideB,
      firstServer: _firstServer,
    );
    setState(() => _selectionError = error);
    if (!_form.currentState!.validate() || error != null) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final created = await ref
          .read(matchesProvider.notifier)
          .create(
            Match(
              type: _type,
              sideA: sideA.whereType<int>().toList(growable: false),
              sideB: sideB.whereType<int>().toList(growable: false),
              firstServer: _firstServer!,
              tournament: _optional(_tournament),
              notes: _optional(_notes),
              createdAt: DateTime.now(),
            ),
          );
      if (!mounted) return;
      context.pushReplacementNamed(
        AppRoutes.liveMatch,
        pathParameters: {'id': '${created.id}'},
      );
    } catch (_) {
      if (mounted) showMessage(context, AppCopy.saveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<int?> _playerIds(Side side) => _slots[side]!
      .take(_type.playersPerSide)
      .map((player) => player?.id)
      .toList(growable: false);

  String? _optional(TextEditingController field) {
    final value = field.text.trim();
    return value.isEmpty ? null : value;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectionError = _selectionError;
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestBack();
      },
      child: AppScaffold(
        title: AppCopy.setupTitle,
        onBack: _requestBack,
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(AppCopy.setupKind, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<MatchType>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                segments: const [
                  ButtonSegment(
                    value: MatchType.singles,
                    label: Text(AppCopy.singles, key: ValueKey('kind_singles')),
                  ),
                  ButtonSegment(
                    value: MatchType.doubles,
                    label: Text(AppCopy.doubles, key: ValueKey('kind_doubles')),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: _saving
                    ? null
                    : (selected) => _changeType(selected.single),
              ),
              const SizedBox(height: 24),
              _side(Side.a),
              const SizedBox(height: 16),
              _side(Side.b),
              const SizedBox(height: 24),
              Text(AppCopy.firstServe, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _serveButton(Side.a)),
                  const SizedBox(width: 8),
                  Expanded(child: _serveButton(Side.b)),
                ],
              ),
              const SizedBox(height: 8),
              Text(AppCopy.firstServeHelp, style: theme.textTheme.bodySmall),
              const SizedBox(height: 24),
              AppField(
                key: const ValueKey('match_tournament'),
                controller: _tournament,
                label: AppCopy.fieldEvent,
                hint: AppCopy.hintEvent,
                validator: validateTournament,
                maxLength: FormLimits.tournamentMax,
                enabled: !_saving,
              ),
              const SizedBox(height: 16),
              AppField(
                key: const ValueKey('match_notes'),
                controller: _notes,
                label: AppCopy.fieldNote,
                hint: AppCopy.hintNote,
                validator: validateNotes,
                maxLength: FormLimits.notesMax,
                maxLines: 3,
                enabled: !_saving,
              ),
            ],
          ),
        ),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (selectionError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    selectionError,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ),
            FilledButton(
              key: const ValueKey('start_match'),
              onPressed: _saving ? null : _start,
              child: const Text(AppCopy.startMatch),
            ),
          ],
        ),
      ),
    );
  }

  Widget _side(Side side) {
    final theme = Theme.of(context);
    final color = ScoreColors.of(context).forSide(side).accent;
    final singles = _type == MatchType.singles;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  height: 8,
                  width: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(side == Side.a ? 1 : 4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  (side == Side.a ? AppCopy.sideA : AppCopy.sideB)
                      .toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _slot(side, 0, singles ? AppCopy.slotPlayer : AppCopy.courtRight),
            if (!singles) ...[
              const SizedBox(height: 8),
              _slot(side, 1, AppCopy.courtLeft),
              const SizedBox(height: 8),
              Text(AppCopy.courtHelp, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }

  Widget _slot(Side side, int index, String label) {
    final player = _slots[side]![index];
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            key: ValueKey('slot_${side.name}_${index + 1}'),
            style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
            onPressed: _saving ? null : () => _pick(side, index),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    player == null
                        ? '$label · ${AppCopy.pickPlayer}'
                        : '$label · ${player.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.expand_more, size: 18),
              ],
            ),
          ),
        ),
        if (player != null)
          IconButton(
            tooltip: AppCopy.clearPlayer(player.name),
            onPressed: _saving
                ? null
                : () => setState(() {
                    _slots[side]![index] = null;
                    _selectionError = null;
                  }),
            icon: const Icon(Icons.close),
          ),
      ],
    );
  }

  Widget _serveButton(Side side) {
    final selected = side == _firstServer;
    final player = _slots[side]!.first;
    final label = player != null
        ? AppCopy.serveFirst(player.name)
        : AppCopy.serveSideFirst(
            side == Side.a ? AppCopy.sideA : AppCopy.sideB,
          );
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        key: ValueKey('serve_${side.name}'),
        style: selected
            ? OutlinedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              )
            : null,
        onPressed: _saving
            ? null
            : () => setState(() {
                _firstServer = side;
                _selectionError = null;
              }),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
