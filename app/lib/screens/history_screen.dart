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

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  MatchType? _filter;

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(matchEngineProvider);
    return AppScaffold(
      title: AppCopy.historyTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                _filterChip(null, AppCopy.filterAll),
                for (final type in MatchType.values) ...[
                  const SizedBox(width: 8),
                  _filterChip(type, type.label),
                ],
              ],
            ),
          ),
          Expanded(
            child: ref
                .watch(matchesProvider)
                .when(
                  loading: () => const AppLoadingState(
                    title: AppCopy.historyLoad,
                    heights: [140, 140, 140],
                  ),
                  error: (_, _) => AppErrorState(
                    title: AppCopy.historyError,
                    onRetry: () => ref.invalidate(matchesProvider),
                  ),
                  data: (matches) {
                    final filter = _filter;
                    final shown = filter == null
                        ? matches
                        : matches
                              .where((match) => match.type == filter)
                              .toList();
                    if (shown.isEmpty) {
                      return AppEmptyState(
                        title: switch (filter) {
                          null => AppCopy.historyEmpty,
                          MatchType.singles => AppCopy.historyEmptyS,
                          MatchType.doubles => AppCopy.historyEmptyD,
                        },
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final match = shown[index];
                        return MatchCard(
                          match: match,
                          state: engine.stateOf(match),
                          onOpen: () => context.pushNamed(
                            AppRoutes.matchDetail,
                            pathParameters: {'id': '${match.id}'},
                          ),
                        );
                      },
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(MatchType? type, String label) {
    final colors = Theme.of(context).colorScheme;
    final selected = _filter == type;
    return ChoiceChip(
      key: ValueKey('history_${type?.name ?? 'all'}'),
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? colors.onPrimary : colors.onSurface,
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: colors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      onSelected: (_) => setState(() => _filter = type),
    );
  }
}
