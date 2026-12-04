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

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(matchEngineProvider);
    return AppScaffold(
      title: AppCopy.appName,
      body: ref
          .watch(matchesProvider)
          .when(
            loading: () =>
                const AppLoadingState(title: AppCopy.homeLoad, heights: [230]),
            error: (_, _) => AppErrorState(
              title: AppCopy.homeError,
              onRetry: () => ref.invalidate(matchesProvider),
            ),
            data: (matches) {
              if (matches.isEmpty) {
                return const AppEmptyState(title: AppCopy.homeEmpty);
              }
              final active = matches.where((match) => !match.isFinished);
              final finished =
                  matches.where((match) => match.isFinished).toList()..sort(
                    (a, b) => (b.finishedAt ?? b.createdAt).compareTo(
                      a.finishedAt ?? a.createdAt,
                    ),
                  );
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final match in active) ...[
                    MatchCard(
                      match: match,
                      state: engine.stateOf(match),
                      resume: true,
                      onOpen: () => _open(context, match, AppRoutes.liveMatch),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (finished case [final last, ...]) ...[
                    Text(
                      AppCopy.recent,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    MatchCard(
                      match: last,
                      state: engine.stateOf(last),
                      onOpen: () => _open(context, last, AppRoutes.matchDetail),
                    ),
                  ],
                ],
              );
            },
          ),
      footer: FilledButton(
        key: const ValueKey('new_match'),
        onPressed: () => context.pushNamed(AppRoutes.newMatch),
        child: const Text(AppCopy.homeNew),
      ),
    );
  }

  void _open(BuildContext context, Match match, String route) {
    context.pushNamed(route, pathParameters: {'id': '${match.id}'});
  }
}
