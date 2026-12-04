import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../providers/app_providers.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';
import '../ui/copy.dart';
import '../widgets/app_components.dart';
import '../widgets/app_states.dart';
import '../widgets/match_card.dart';

class MatchDetailScreen extends ConsumerWidget {
  const MatchDetailScreen({super.key, required this.matchId});

  final int matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void back() => goBack(context, AppRoutes.history);
    Widget error() => AppScaffold(
      title: AppCopy.detailTitle,
      onBack: back,
      body: AppErrorState(
        title: AppCopy.notFound,
        retryLabel: AppCopy.back,
        onRetry: back,
      ),
    );

    return ref
        .watch(matchProvider(matchId))
        .when(
          loading: () => AppScaffold(
            title: AppCopy.detailTitle,
            onBack: back,
            body: const AppLoadingState(
              title: AppCopy.homeLoad,
              heights: [118, 160, 150],
            ),
          ),
          error: (_, _) => error(),
          data: (match) => match == null
              ? error()
              : _MatchDetail(key: ValueKey(matchId), match: match),
        );
  }
}

class _MatchDetail extends ConsumerStatefulWidget {
  const _MatchDetail({super.key, required this.match});

  final Match match;

  @override
  ConsumerState<_MatchDetail> createState() => _MatchDetailState();
}

class _MatchDetailState extends ConsumerState<_MatchDetail> {
  final _form = GlobalKey<FormState>();
  late final _tournament = TextEditingController(text: widget.match.tournament);
  late final _notes = TextEditingController(text: widget.match.notes);
  bool _busy = false;

  @override
  void dispose() {
    _tournament.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final tournament = _tournament.text.trim();
      final notes = _notes.text.trim();
      await ref
          .read(matchesProvider.notifier)
          .updateDetails(
            widget.match.id!,
            tournament: tournament.isEmpty ? null : tournament,
            notes: notes.isEmpty ? null : notes,
          );
      if (mounted) showMessage(context, AppCopy.snackNote);
    } catch (_) {
      if (mounted) showMessage(context, AppCopy.saveError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final confirmed = await confirmAction(
      context,
      title: AppCopy.deleteMatchTitle,
      message: AppCopy.deleteMatchBody,
      confirmLabel: AppCopy.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(matchesProvider.notifier).delete(widget.match.id!);
      if (mounted) goBack(context, AppRoutes.history);
    } catch (_) {
      if (mounted) showMessage(context, AppCopy.deleteError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final score = ref.watch(matchEngineProvider).stateOf(match);
    final streaks = StreakStats.of(score);
    final theme = Theme.of(context);
    return AppScaffold(
      title: score.isFinished ? AppCopy.detailTitle : AppCopy.detailLive,
      onBack: () => goBack(context, AppRoutes.history),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _summary(match, score),
          const SizedBox(height: 16),
          _panel([
            for (final game in score.games)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppCopy.gameN(game.number)),
                  ScorePair(a: game.scoreA, b: game.scoreB, size: 28),
                ],
              ),
          ]),
          const SizedBox(height: 16),
          _panel([
            Text(AppCopy.streak, style: theme.textTheme.titleMedium),
            _streakRow(streaks.overall),
            for (final (index, game) in score.games.indexed)
              _streakRow(streaks.perGame[index], game: game.number),
          ]),
          const SizedBox(height: 16),
          _panel([
            Text(AppCopy.rally, style: theme.textTheme.titleMedium),
            for (final game in score.games) _rallyStrip(game),
          ]),
          const SizedBox(height: 24),
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppField(
                  key: const ValueKey('detail_tournament'),
                  controller: _tournament,
                  label: AppCopy.fieldEvent,
                  hint: AppCopy.hintEvent,
                  validator: validateTournament,
                  maxLength: FormLimits.tournamentMax,
                  enabled: !_busy,
                ),
                const SizedBox(height: 16),
                AppField(
                  key: const ValueKey('detail_notes'),
                  controller: _notes,
                  label: AppCopy.fieldNote,
                  hint: AppCopy.hintNote,
                  validator: validateNotes,
                  maxLength: FormLimits.notesMax,
                  maxLines: 3,
                  enabled: !_busy,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('save_match_details'),
                  onPressed: _busy ? null : _save,
                  child: const Text(AppCopy.saveNote),
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const ValueKey('delete_match'),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: _busy ? null : _delete,
                  child: const Text(AppCopy.deleteMatch),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary(Match match, MatchState state) {
    final theme = Theme.of(context);
    final winner = state.winner;
    final meta = [
      match.type.label,
      formatLongDate(match.createdAt.toLocal()),
      formatMatchDuration(match),
    ].join(' $middleDot ');
    return _panel([
      if (winner != null) ...[
        Row(
          children: [
            SideMark(winner),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                winnerLabel(match, winner),
                style: theme.textTheme.headlineMedium,
              ),
            ),
          ],
        ),
        if (match.type == MatchType.doubles) Text(lineup(match, winner)),
      ] else
        for (final side in Side.values)
          Row(
            children: [
              SideMark(side),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lineup(match, side),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
      Text(
        meta,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      if (winner == null)
        FilledButton(
          key: const ValueKey('detail_continue'),
          onPressed: () => context.pushNamed(
            AppRoutes.liveMatch,
            pathParameters: {'id': '${match.id}'},
          ),
          child: const Text(AppCopy.homeContinue),
        ),
    ]);
  }

  Widget _panel(List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  Widget _streakRow(StreakSummary summary, {int? game}) {
    return Row(
      children: [
        if (game != null) Expanded(child: Text(AppCopy.gameN(game))),
        for (final side in Side.values)
          Expanded(
            child: Row(
              children: [
                SideMark(side),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${sideLabel(side)} $middleDot ${AppCopy.streakN(summary.of(side))}',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _rallyStrip(GameScore game) {
    final colors = ScoreColors.of(context);
    return Semantics(
      label: AppCopy.rallyA11y(
        game.number,
        game.scoreA,
        game.scoreB,
        game.rallies.length,
      ),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppCopy.gameN(game.number)),
          if (game.rallies.isNotEmpty) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 2,
              runSpacing: 2,
              children: [
                for (final rally in game.rallies)
                  Container(
                    width: 6,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.forSide(Side.parse(rally)).accent,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
