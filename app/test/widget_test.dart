import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skor_bulutangkis/main.dart';
import 'package:skor_bulutangkis/router/app_router.dart';

void main() {
  testWidgets('switches tabs and returns from full-screen actions', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: BadmintonApp()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada pertandingan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('new_match')));
    await tester.pumpAndSettle();
    expect(find.text('Pertandingan baru'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_players')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pemain'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('add_player')));
    await tester.pumpAndSettle();
    expect(find.text('Tambah pemain'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pemain'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav_history')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat pertandingan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav_home')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pertandingan'), findsOneWidget);
  });

  testWidgets('supports direct routes and recovers from unknown paths', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: BadmintonApp()));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(BadmintonApp));
    final router = ProviderScope.containerOf(context).read(appRouterProvider);

    router.go('/players/1/edit');
    await tester.pumpAndSettle();
    expect(find.text('Ubah pemain'), findsOneWidget);

    router.go('/match/1/live');
    await tester.pumpAndSettle();
    expect(find.text('Papan skor'), findsOneWidget);

    router.go('/match/1');
    await tester.pumpAndSettle();
    expect(find.text('Detail pertandingan'), findsOneWidget);

    router.go('/halaman-tidak-ada');
    await tester.pumpAndSettle();
    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pertandingan'), findsOneWidget);
  });
}
