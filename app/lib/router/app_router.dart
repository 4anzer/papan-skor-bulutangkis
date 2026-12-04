import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/history_screen.dart';
import '../screens/home_screen.dart';
import '../screens/match_detail_screen.dart';
import '../screens/match_setup_screen.dart';
import '../screens/player_form_screen.dart';
import '../screens/players_screen.dart';
import '../screens/scoreboard_screen.dart';
import '../ui/copy.dart';
import '../widgets/app_components.dart';
import '../widgets/app_states.dart';

abstract final class AppRoutes {
  static const home = 'home';
  static const players = 'players';
  static const newPlayer = 'newPlayer';
  static const editPlayer = 'editPlayer';
  static const newMatch = 'newMatch';
  static const liveMatch = 'liveMatch';
  static const matchDetail = 'matchDetail';
  static const history = 'history';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    errorBuilder: (context, state) => const _RouteErrorScreen(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _AppNavigation(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pemain',
                name: AppRoutes.players,
                builder: (context, state) => const PlayersScreen(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: 'baru',
                    name: AppRoutes.newPlayer,
                    builder: (context, state) => const PlayerFormScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: ':id',
                    name: AppRoutes.editPlayer,
                    builder: (context, state) {
                      final id = _routeId(state);
                      return id == null
                          ? const _RouteErrorScreen()
                          : PlayerFormScreen(playerId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/riwayat',
                name: AppRoutes.history,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/pertandingan/baru',
        name: AppRoutes.newMatch,
        builder: (context, state) => const MatchSetupScreen(),
      ),
      GoRoute(
        path: '/pertandingan/:id/skor',
        name: AppRoutes.liveMatch,
        builder: (context, state) {
          final id = _routeId(state);
          return id == null
              ? const _RouteErrorScreen()
              : ScoreboardScreen(matchId: id);
        },
      ),
      GoRoute(
        path: '/pertandingan/:id',
        name: AppRoutes.matchDetail,
        builder: (context, state) {
          final id = _routeId(state);
          return id == null
              ? const _RouteErrorScreen()
              : MatchDetailScreen(matchId: id);
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

int? _routeId(GoRouterState state) {
  final id = int.tryParse(state.pathParameters['id'] ?? '');
  return id != null && id > 0 ? id : null;
}

class _AppNavigation extends StatelessWidget {
  const _AppNavigation({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outline)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              key: ValueKey('nav_home'),
              icon: _NavIcon(Icons.home_outlined),
              selectedIcon: _NavIcon(Icons.home_outlined, selected: true),
              label: AppCopy.navHome,
            ),
            NavigationDestination(
              key: ValueKey('nav_players'),
              icon: _NavIcon(Icons.person_outline),
              selectedIcon: _NavIcon(Icons.person_outline, selected: true),
              label: AppCopy.navPlayers,
            ),
            NavigationDestination(
              key: ValueKey('nav_history'),
              icon: _NavIcon(Icons.history),
              selectedIcon: _NavIcon(Icons.history, selected: true),
              label: AppCopy.navHistory,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon(this.icon, {this.selected = false});

  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 4),
        Icon(icon),
      ],
    );
  }
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppCopy.appName,
      body: AppErrorState(
        title: AppCopy.routeNotFound,
        retryLabel: AppCopy.homeBack,
        onRetry: () => context.goNamed(AppRoutes.home),
      ),
    );
  }
}
