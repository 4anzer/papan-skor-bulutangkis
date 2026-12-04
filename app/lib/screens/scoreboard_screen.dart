import 'dart:async';
import 'dart:collection';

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

    final matchResult = ref.watch(matchProvider(matchId));
    return matchResult.when(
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
          : _Scoreboard(
              key: ValueKey(matchId),
              match: match,
              refreshing: matchResult.isLoading,
            ),
    );
  }
}

class _Scoreboard extends ConsumerStatefulWidget {
  const _Scoreboard({super.key, required this.match, required this.refreshing});

  final Match match;
  final bool refreshing;

  @override
  ConsumerState<_Scoreboard> createState() => _ScoreboardState();
}

class _ScoreboardState extends ConsumerState<_Scoreboard> {
  late Match _match = widget.match;
  final _pendingPoints = Queue<Side>();
  Match? _projectedMatch;
  Side? _savingPoint;
  GameScore? _closedGame;
  Side? _flashed;
  bool _undoing = false;
  Timer? _flashTimer;

  bool get _busy => _projectedMatch != null || _undoing;

  @override
  void didUpdateWidget(covariant _Scoreboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_busy && !widget.refreshing && !identical(_match, widget.match)) {
      _match = widget.match;
    }
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _queuePoint(Side winner) {
    if (_undoing) {
      _showScoreMessage(AppCopy.snackPointMissedUndo);
      return;
    }
    final engine = ref.read(matchEngineProvider);
    final projected = _projectedMatch ?? _match;
    final projectedState = engine.stateOf(projected);
    if (_closedGame != null ||
        !projectedState.canAddRally ||
        projectedState.lastGame.number !=
            engine.stateOf(_match).lastGame.number) {
      _showScoreMessage(AppCopy.snackPointMissed);
      return;
    }

    final startSaving = !_busy;
    final animate = !MediaQuery.disableAnimationsOf(context);
    setState(() {
      _projectedMatch = engine.addRally(projected, winner);
      _pendingPoints.addLast(winner);
      _flashed = animate ? winner : null;
    });
    _flashTimer?.cancel();
    if (animate) {
      _flashTimer = Timer(const Duration(milliseconds: 120), () {
        if (mounted) setState(() => _flashed = null);
      });
    }
    if (startSaving) unawaited(_saveChanges());
  }

  void _showScoreMessage(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    showMessage(
      context,
      message,
      duration: duration,
      margin: EdgeInsets.fromLTRB(16, 8, 16, landscape ? 8 : 72),
    );
  }

  void _undoPoint() {
    if (_busy) {
      _showScoreMessage(AppCopy.snackSaveBusy);
      return;
    }
    if (!ref.read(matchEngineProvider).stateOf(_match).canUndo) return;
    setState(() => _undoing = true);
    unawaited(_saveChanges(undo: true));
  }

  void _continueFromOverlay() {
    if (_busy) {
      _showScoreMessage(AppCopy.snackSaveBusy);
      return;
    }
    if (ref.read(matchEngineProvider).stateOf(_match).isFinished) {
      context.pushReplacementNamed(
        AppRoutes.matchDetail,
        pathParameters: {'id': '${_match.id}'},
      );
    } else if (_closedGame != null) {
      setState(() => _closedGame = null);
    }
  }

  Future<void> _saveChanges({bool undo = false}) async {
    try {
      if (undo) await _persistChange(null);
      while (mounted && _pendingPoints.isNotEmpty) {
        final winner = _pendingPoints.removeFirst();
        _savingPoint = winner;
        await _persistChange(winner);
        if (mounted &&
            _pendingPoints.isNotEmpty &&
            (_closedGame != null || _match.isFinished)) {
          _pendingPoints.clear();
          _showScoreMessage(AppCopy.snackPointMissed);
        }
      }
    } catch (_) {
      _pendingPoints.clear();
      if (mounted) {
        _showScoreMessage(
          AppCopy.scoreError,
          duration: const Duration(seconds: 2),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _projectedMatch = null;
          _savingPoint = null;
          _undoing = false;
        });
      }
    }
  }

  Future<void> _persistChange(Side? winner) async {
    final engine = ref.read(matchEngineProvider);
    final before = engine.stateOf(_match);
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
    setState(() {
      _match = saved;
      _closedGame = gameEnded ? after.games[after.games.length - 2] : null;
    });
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
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(matchEngineProvider);
    final savedState = engine.stateOf(_match);
    final projected = _projectedMatch;
    final hasOverlay = _closedGame != null || savedState.isFinished;
    final state = projected == null || hasOverlay
        ? savedState
        : engine.stateOf(projected);
    // Tahan skor game yang baru ditutup sampai poin penentunya tersimpan.
    final game = _closedGame ?? state.games[savedState.lastGame.index];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: PopScope(
        canPop: !hasOverlay && !_busy,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _busy) _showScoreMessage(AppCopy.snackSaveBusy);
        },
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
                      child: wide
                          ? _landscape(state, game)
                          : _portrait(state, game),
                    ),
                    if (hasOverlay)
                      ScoreOverlay(
                        match: _match,
                        state: savedState,
                        closedGame: _closedGame,
                        undo: _busy ? null : _undoPoint,
                        next: _busy ? null : _continueFromOverlay,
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

  Widget _portrait(MatchState state, GameScore game) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(state, game, showStanding: true),
        if (game.index > 0) _playedGames(state.games.take(game.index)),
        if (state.banner case final banner? when !game.isFinished)
          PointBannerView(banner),
        Expanded(child: _zone(state, game, Side.a, wide: false)),
        SizedBox(height: 72, child: Center(child: _undoButton(state))),
        Expanded(child: _zone(state, game, Side.b, wide: false)),
      ],
    );
  }

  Widget _landscape(MatchState state, GameScore game) {
    final serve = game.isFinished ? null : state.serve;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(state, game, showStanding: false),
        if (state.banner case final banner? when !game.isFinished)
          PointBannerView(banner),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _zone(state, game, Side.a, wide: true)),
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
                        if (game.index > 0)
                          _playedGames(state.games.take(game.index)),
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
              Expanded(child: _zone(state, game, Side.b, wide: true)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolbar(
    MatchState state,
    GameScore game, {
    required bool showStanding,
  }) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          AppBackButton(
            onPressed: () {
              if (_busy) {
                _showScoreMessage(AppCopy.snackSaveBusy);
              } else {
                goBack(context, AppRoutes.home);
              }
            },
          ),
          Expanded(
            child: Text(
              '${_match.type.label} $middleDot ${AppCopy.gameN(game.number)}',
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

  Widget _playedGames(Iterable<GameScore> games) {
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

  Widget _zone(
    MatchState state,
    GameScore game,
    Side side, {
    required bool wide,
  }) {
    final serve = game.isFinished ? null : state.serve;
    return ScoreTapZone(
      side: side,
      match: _match,
      score: game.scoreOf(side),
      serve: serve?.server == side ? serve : null,
      wide: wide,
      flashed: side == _flashed,
      saving: side == _savingPoint || _pendingPoints.contains(side),
      onPoint: _closedGame != null || _match.isFinished
          ? null
          : () => _queuePoint(side),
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
          onTap: state.canUndo && !_busy ? _undoPoint : null,
          child: SizedBox(
            width: 160,
            child: OutlinedButton(
              key: const ValueKey('undo_point'),
              onPressed: state.canUndo && !_busy ? _undoPoint : null,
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
