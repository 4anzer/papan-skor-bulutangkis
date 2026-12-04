import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../providers/app_providers.dart';
import '../router/app_router.dart';
import '../ui/copy.dart';
import '../widgets/app_components.dart';
import '../widgets/app_states.dart';
import '../widgets/match_card.dart';
import '../widgets/scoreboard_components.dart';

class ScoreboardScreen extends ConsumerWidget {
  const ScoreboardScreen({super.key, required this.matchId});

  final int matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void back() => goBack(context, AppRoutes.home);
    Widget error() => AppScaffold(
      title: AppCopy.detailLive,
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
            title: AppCopy.detailLive,
            onBack: back,
            body: const AppLoadingState(
              title: AppCopy.homeLoad,
              heights: [160, 160],
            ),
          ),
          error: (_, _) => error(),
          data: (match) => match == null
              ? error()
              : _Scoreboard(key: ValueKey(matchId), match: match),
        );
  }
}

class _Scoreboard extends ConsumerStatefulWidget {
  const _Scoreboard({super.key, required this.match});

  final Match match;

  @override
  ConsumerState<_Scoreboard> createState() => _ScoreboardState();
}

class _ScoreboardState extends ConsumerState<_Scoreboard> {
  late Match _match = widget.match;
  GameScore? _closedGame;
  Side? _flashed;
  bool _busy = false;
  Timer? _flashTimer;

  @override
  void didUpdateWidget(covariant _Scoreboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.match, widget.match)) _match = widget.match;
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  Future<void> _changeScore(Side? winner) async {
    if (_busy) return;
    final engine = ref.read(matchEngineProvider);
    final before = engine.stateOf(_match);
    if (winner == null
        ? !before.canUndo
        : !before.canAddRally || _closedGame != null) {
      return;
    }
    setState(() => _busy = true);
    try {
      final controller = ref.read(matchesProvider.notifier);
      final saved = winner == null
          ? await controller.undoLast(_match.id!)
          : await controller.addRally(_match.id!, winner);
      if (!mounted) return;

      final after = engine.stateOf(saved);
      final gameEnded =
          winner != null &&
          !after.isFinished &&
          before.lastGame.number != after.lastGame.number;
      final animate = !MediaQuery.disableAnimationsOf(context);
      setState(() {
        _match = saved;
        _closedGame = gameEnded ? after.games[after.games.length - 2] : null;
        _flashed = animate ? winner : null;
      });
      _flashTimer?.cancel();
      if (_flashed != null) {
        _flashTimer = Timer(const Duration(milliseconds: 120), () {
          if (mounted) setState(() => _flashed = null);
        });
      }
      if (winner == null) {
        unawaited(HapticFeedback.selectionClick());
      } else if (after.isFinished) {
        unawaited(HapticFeedback.heavyImpact());
      } else if (gameEnded ||
          (after.banner != null && before.banner != after.banner)) {
        unawaited(HapticFeedback.mediumImpact());
      } else {
        unawaited(HapticFeedback.lightImpact());
      }
    } catch (_) {
      if (mounted) showMessage(context, AppCopy.scoreError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(matchEngineProvider).stateOf(_match);
    final hasOverlay = _closedGame != null || state.isFinished;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: PopScope(
        canPop: !hasOverlay,
        child: Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, bounds) {
                final wide =
                    bounds.maxWidth >= 520 &&
                    bounds.maxWidth > bounds.maxHeight;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(
                      excluding: hasOverlay,
                      child: wide ? _landscape(state) : _portrait(state),
                    ),
                    if (hasOverlay)
                      ScoreOverlay(
                        match: _match,
                        state: state,
                        closedGame: _closedGame,
                        undo: _busy ? null : () => _changeScore(null),
                        next: _busy
                            ? null
                            : () {
                                if (state.isFinished) {
                                  context.pushReplacementNamed(
                                    AppRoutes.matchDetail,
                                    pathParameters: {'id': '${_match.id}'},
                                  );
                                } else {
                                  setState(() => _closedGame = null);
                                }
                              },
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _portrait(MatchState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(state, showStanding: true),
        if (state.games.any((game) => game.isFinished)) _playedGames(state),
        if (state.banner case final banner?) PointBannerView(banner),
        Expanded(child: _zone(state, Side.a, wide: false)),
        SizedBox(height: 72, child: Center(child: _undoButton(state))),
        Expanded(child: _zone(state, Side.b, wide: false)),
      ],
    );
  }

  Widget _landscape(MatchState state) {
    final serve = state.serve;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(state, showStanding: false),
        if (state.banner case final banner?) PointBannerView(banner),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _zone(state, Side.a, wide: true)),
              SizedBox(
                width: 132,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        ScorePair(
                          a: state.gamesWonA,
                          b: state.gamesWonB,
                          size: 34,
                        ),
                        const SizedBox(height: 8),
                        if (state.games.any((game) => game.isFinished))
                          _playedGames(state),
                        if (serve != null) ...[
                          ServerLine(match: _match, serve: serve),
                          const SizedBox(height: 8),
                          CourtPair(serve: serve),
                        ],
                        const SizedBox(height: 12),
                        Divider(height: 1, color: colors.outline),
                        const SizedBox(height: 12),
                        _undoButton(state),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(child: _zone(state, Side.b, wide: true)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolbar(MatchState state, {required bool showStanding}) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          AppBackButton(onPressed: () => goBack(context, AppRoutes.home)),
          Expanded(
            child: Text(
              '${_match.type.label} $middleDot ${AppCopy.gameN(state.lastGame.number)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (showStanding)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ScorePair(
                a: state.gamesWonA,
                b: state.gamesWonB,
                size: 28,
              ),
            ),
        ],
      ),
    );
  }

  Widget _playedGames(MatchState state) {
    final games = state.games.where((game) => game.isFinished);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Text(
        games
            .map(
              (game) =>
                  '${AppCopy.gameN(game.number)} $middleDot ${formatGameScore(game)}',
            )
            .join('  /  '),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  Widget _zone(MatchState state, Side side, {required bool wide}) {
    return ScoreTapZone(
      side: side,
      match: _match,
      score: state.lastGame.scoreOf(side),
      serve: state.serve?.server == side ? state.serve : null,
      wide: wide,
      flashed: side == _flashed,
      onPoint: _busy || _closedGame != null || !state.canAddRally
          ? null
          : () => _changeScore(side),
    );
  }

  Widget _undoButton(MatchState state) {
    final last = state.rallies.lastOrNull;
    final side = Side.tryParse(last);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: side == null
              ? AppCopy.undoNoneA11y
              : AppCopy.undoA11y(sideLabel(side)),
          button: true,
          enabled: state.canUndo && !_busy,
          excludeSemantics: true,
          onTap: state.canUndo && !_busy ? () => _changeScore(null) : null,
          child: SizedBox(
            width: 160,
            child: OutlinedButton(
              key: const ValueKey('undo_point'),
              onPressed: state.canUndo && !_busy
                  ? () => _changeScore(null)
                  : null,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: const Text(AppCopy.undo),
            ),
          ),
        ),
        if (!state.canUndo)
          ExcludeSemantics(
            child: Text(
              AppCopy.undoNone,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
