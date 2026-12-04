import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';
import '../theme/app_theme.dart';
import '../ui/copy.dart';

String sideLabel(Side side) => side == Side.a ? AppCopy.sideA : AppCopy.sideB;

String lineup(Match match, Side side, {String separator = ' · '}) {
  final names = match.namesOf(side);
  return names.isEmpty ? sideLabel(side) : names.join(separator);
}

String winnerLabel(Match match, Side side) {
  return match.type == MatchType.singles
      ? AppCopy.nameWin(lineup(match, side))
      : AppCopy.sideWin(sideLabel(side));
}

class SideMark extends StatelessWidget {
  const SideMark(this.side, {super.key});

  final Side side;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: ScoreColors.of(context).forSide(side).accent,
        borderRadius: BorderRadius.circular(side == Side.a ? 1 : 4),
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    required this.state,
    required this.onOpen,
    this.resume = false,
  });

  final Match match;
  final MatchState state;
  final VoidCallback onOpen;
  final bool resume;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sideColors = ScoreColors.of(context);
    final winner = state.winner;
    final accent = winner == null
        ? sideColors.live
        : sideColors.forSide(winner).accent;
    final status = winner == null ? AppCopy.live : winnerLabel(match, winner);
    final meta = resume
        ? match.type.label
        : [
            match.type.label,
            formatShortDate(match.createdAt.toLocal()),
            formatDuration(matchDuration(match)),
          ].join(' $middleDot ');
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (resume) ...[
            Text(
              status.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: accent,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            meta,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final side in Side.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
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
            ),
          const SizedBox(height: 4),
          if (resume) ...[
            ScorePair(a: state.currentScoreA, b: state.currentScoreB),
            const SizedBox(height: 4),
            Text(
              '${AppCopy.gameN(state.lastGame.number)} $middleDot '
              '${AppCopy.gamesLine(state.gamesWonA, state.gamesWonB)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: ValueKey('continue_match_${match.id}'),
              onPressed: onOpen,
              child: const Text(AppCopy.homeContinue),
            ),
          ] else ...[
            Text(
              formatGameScores(state.games),
              style: AppTheme.scoreStyle.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 8),
            Text(
              status,
              style: theme.textTheme.bodySmall?.copyWith(
                color: winner == null ? sideColors.live : null,
              ),
            ),
          ],
        ],
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (resume)
            content
          else
            InkWell(
              key: ValueKey('open_match_${match.id}'),
              onTap: onOpen,
              child: content,
            ),
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: IgnorePointer(child: ColoredBox(color: accent)),
          ),
        ],
      ),
    );
  }
}

class ScorePair extends StatelessWidget {
  const ScorePair({
    super.key,
    required this.a,
    required this.b,
    this.size = 40,
  });

  final int a;
  final int b;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = ScoreColors.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$a',
            style: TextStyle(color: colors.sideA.accent),
          ),
          const TextSpan(text: enDash),
          TextSpan(
            text: '$b',
            style: TextStyle(color: colors.sideB.accent),
          ),
        ],
      ),
      style: AppTheme.scoreStyle.copyWith(fontSize: size),
    );
  }
}
