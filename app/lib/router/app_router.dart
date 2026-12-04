import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/route_scaffold.dart';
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
        builder: (context, state, navigationShell) {
          return _AppNavigation(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: AppRoutes.home,
                builder: (context, state) => RouteScaffold(
                  title: 'Beranda',
                  body: AppEmptyState(
                    icon: Icons.scoreboard_outlined,
                    title: 'Belum ada pertandingan',
                    action: FilledButton(
                      key: const ValueKey('new_match'),
                      onPressed: () => context.pushNamed(AppRoutes.newMatch),
                      child: const Text('Mulai pertandingan'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/players',
                name: AppRoutes.players,
                builder: (context, state) => RouteScaffold(
                  title: 'Pemain',
                  body: AppEmptyState(
                    icon: Icons.group_outlined,
                    title: 'Belum ada pemain',
                    action: FilledButton(
                      key: const ValueKey('add_player'),
                      onPressed: () => context.pushNamed(AppRoutes.newPlayer),
                      child: const Text('Tambah pemain'),
                    ),
                  ),
                ),
                routes: [
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: 'new',
                    name: AppRoutes.newPlayer,
                    builder: (context, state) =>
                        const RouteScaffold(title: 'Tambah pemain'),
                  ),
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: ':id/edit',
                    name: AppRoutes.editPlayer,
                    builder: (context, state) =>
                        const RouteScaffold(title: 'Ubah pemain'),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                name: AppRoutes.history,
                builder: (context, state) => const RouteScaffold(
                  title: 'Riwayat',
                  body: AppEmptyState(
                    icon: Icons.history,
                    title: 'Belum ada riwayat pertandingan',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/match/new',
        name: AppRoutes.newMatch,
        builder: (context, state) =>
            const RouteScaffold(title: 'Pertandingan baru'),
      ),
      GoRoute(
        path: '/match/:id/live',
        name: AppRoutes.liveMatch,
        builder: (context, state) => const RouteScaffold(title: 'Papan skor'),
      ),
      GoRoute(
        path: '/match/:id',
        name: AppRoutes.matchDetail,
        builder: (context, state) =>
            const RouteScaffold(title: 'Detail pertandingan'),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _AppNavigation extends StatelessWidget {
  const _AppNavigation({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            key: ValueKey('nav_home'),
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            key: ValueKey('nav_players'),
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group),
            label: 'Pemain',
          ),
          NavigationDestination(
            key: ValueKey('nav_history'),
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen();

  @override
  Widget build(BuildContext context) {
    return RouteScaffold(
      title: 'Papan Skor Bulutangkis',
      body: AppErrorState(
        title: 'Halaman tidak ditemukan',
        retryLabel: 'Kembali ke Beranda',
        onRetry: () => context.goNamed(AppRoutes.home),
      ),
    );
  }
}
