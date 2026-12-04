import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../theme/app_theme.dart';
import '../ui/copy.dart';
import 'match_card.dart';

class ScoreTapZone extends StatelessWidget {
  const ScoreTapZone({
    super.key,
    required this.side,
    required this.match,
    required this.score,
    required this.serve,
    required this.wide,
    required this.flashed,
    required this.saving,
    required this.onPoint,
  });

  final Side side;
  final Match match;
  final int score;
  final ServePosition? serve;
  final bool wide;
  final bool flashed;
  final bool saving;
  final VoidCallback? onPoint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ScoreColors.of(context).forSide(side);
    final service = serve;
    final label = sideLabel(side);
    final names = lineup(match, side);
    final services = service == null
        ? ''
        : AppCopy.serveA11y(
            _serverName(match, service),
            service.court.label.toLowerCase(),
            _receiverName(match, service),
          );
    final accessibleNames = lineup(match, side, separator: ' dan ');
    final semantics = [
      if (onPoint != null)
        AppCopy.zoneA11y(label, accessibleNames, score)
      else
        '$label, $accessibleNames, skor $score.',
      if (services.isNotEmpty) services,
    ].join(' ');
    final highlight = Color.alphaBlend(
      theme.colorScheme.onSurface.withValues(alpha: 0.12),
      colors.wash,
    );
    final nameLine = Text(
      names,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium,
    );
    return Semantics(
      identifier: 'score_${side.name}',
      label: semantics,
      button: true,
      enabled: onPoint != null,
      onTap: onPoint,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('score_${side.name}'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onPoint,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 80),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: flashed ? highlight : colors.wash,
            border: Border(
              left: BorderSide(
                color: saving ? theme.colorScheme.primary : colors.accent,
                width: 4,
              ),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SideMark(side),
                  const SizedBox(width: 8),
                  Text(
                    label.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              nameLine,
              if (!wide && service != null)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        const SizedBox(height: 4),
                        ServerLine(match: match, serve: service),
                        const SizedBox(height: 4),
                        CourtPair(serve: service),
                      ],
                    ),
                  ),
                ),
              Expanded(
                flex: 2,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$score',
                      style: AppTheme.scoreStyle.copyWith(
                        fontSize: wide ? 148 : 112,
                        height: 0.85,
                        color: colors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ServerLine extends StatelessWidget {
  const ServerLine({super.key, required this.match, required this.serve});

  final Match match;
  final ServePosition serve;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/shuttle.svg',
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                theme.colorScheme.primary,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '${AppCopy.serve} $middleDot ${_serverName(match, serve)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ],
        ),
        Text(
          '${AppCopy.receive} $middleDot ${_receiverName(match, serve)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: style,
        ),
      ],
    );
  }
}

String _serverName(Match match, ServePosition serve) =>
    match.nameOf(serve.server, serve.serverPlayerIndex) ??
    AppCopy.missingPlayer;

String _receiverName(Match match, ServePosition serve) =>
    match.nameOf(serve.receiver, serve.receiverPlayerIndex) ??
    AppCopy.missingPlayer;

class CourtPair extends StatelessWidget {
  const CourtPair({super.key, required this.serve});

  final ServePosition serve;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        _court(context, ServiceCourt.kanan),
        _court(context, ServiceCourt.kiri),
      ],
    );
  }

  Widget _court(BuildContext context, ServiceCourt court) {
    final side = ScoreColors.of(context).forSide(serve.server);
    final theme = Theme.of(context);
    final selected = serve.court == court;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? side.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: selected ? side.accent : theme.colorScheme.outline,
        ),
      ),
      child: Text(
        court.label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: selected ? side.ink : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

class PointBannerView extends StatelessWidget {
  const PointBannerView(this.banner, {super.key});

  final PointBanner banner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final side = banner.side;
    final colors = side == null ? null : ScoreColors.of(context).forSide(side);
    final label = switch ((banner.isMatchPoint, side)) {
      (true, null) => AppCopy.bannerMatchBoth,
      (true, final side?) => AppCopy.bannerMatch(sideLabel(side)),
      (false, null) => AppCopy.bannerGameBoth,
      (false, final side?) => AppCopy.bannerGame(sideLabel(side)),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: colors?.banner ?? theme.colorScheme.surfaceContainer,
      child: Semantics(
        liveRegion: true,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: colors?.accent),
        ),
      ),
    );
  }
}

class ScoreOverlay extends StatelessWidget {
  const ScoreOverlay({
    super.key,
    required this.match,
    required this.state,
    required this.closedGame,
    required this.undo,
    required this.next,
  });

  final Match match;
  final MatchState state;
  final GameScore? closedGame;
  final VoidCallback? undo;
  final VoidCallback? next;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = closedGame;
    final winner = state.winner;
    final title = winner != null
        ? AppCopy.matchOver
        : AppCopy.gameOver(game!.number);
    return Stack(
      fit: StackFit.expand,
      children: [
        ModalBarrier(dismissible: false, color: theme.colorScheme.scrim),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                label: title,
                explicitChildNodes: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: theme.brightness == Brightness.dark
                              ? 0.45
                              : 0.18,
                        ),
                        blurRadius: 32,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title.toUpperCase(),
                          style: theme.textTheme.labelMedium?.copyWith(
                            letterSpacing: 0.8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        if (winner != null) ...[
                          Text(
                            winnerLabel(match, winner),
                            style: theme.textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          if (match.type == MatchType.doubles)
                            Text(
                              lineup(match, winner),
                              textAlign: TextAlign.center,
                            ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              for (final played in state.games)
                                ScorePair(
                                  a: played.scoreA,
                                  b: played.scoreB,
                                  size: 28,
                                ),
                            ],
                          ),
                        ] else ...[
                          Center(
                            child: ScorePair(
                              a: game!.scoreA,
                              b: game.scoreB,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppCopy.sideLead(
                              sideLabel(game.winner!),
                              state.gamesWonA,
                              state.gamesWonB,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          key: ValueKey(
                            winner == null ? 'next_game' : 'view_result',
                          ),
                          onPressed: next,
                          child: Text(
                            winner == null
                                ? AppCopy.nextGame
                                : AppCopy.seeResult,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          key: const ValueKey('overlay_undo_point'),
                          onPressed: undo,
                          child: const Text(AppCopy.undo),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
