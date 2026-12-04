import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skor_bulutangkis/badminton_core.dart';
import 'package:skor_bulutangkis/data/app_database.dart';
import 'package:skor_bulutangkis/main.dart';
import 'package:skor_bulutangkis/providers/app_providers.dart';
import 'package:skor_bulutangkis/router/app_router.dart';
import 'package:skor_bulutangkis/theme/app_theme.dart';
import 'package:skor_bulutangkis/ui/copy.dart';
import 'package:skor_bulutangkis/widgets/scoreboard_components.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  _testApp(
    'menambah pemain, memulai pertandingan, mencatat dan membatalkan poin',
    (tester, container) async {
      await _until(tester, find.text(AppCopy.homeEmpty));
      await _tap(tester, 'nav_players');
      await _until(tester, find.text(AppCopy.playersEmpty));
      await _tap(tester, 'add_player');
      await _tap(tester, 'save_player');
      expect(find.text(AppCopy.errNameEmpty), findsOneWidget);
      await _typeIn(tester, 'player_name', 'Ayu');
      await _tap(tester, 'save_player');
      await _until(tester, find.text('Ayu'));

      await _tap(tester, 'nav_home');
      await _tap(tester, 'new_match');
      await _tap(tester, 'start_match');
      expect(find.text(AppCopy.errPickA), findsOneWidget);

      await _tap(tester, 'slot_a_1');
      await _tap(tester, 'pick_player_1');
      await _tap(tester, 'slot_b_1');
      await _tap(tester, 'picker_add_player');
      await _typeIn(tester, 'player_name', 'Budi');
      await _tap(tester, 'save_player');
      await _until(tester, find.textContaining('Pemain · Budi'));

      await _tap(tester, 'serve_a');
      await _tap(tester, 'start_match');
      await _until(tester, _key('score_a'));
      final scoreA = find.descendant(
        of: _key('score_a'),
        matching: find.text('0'),
      );
      expect(scoreA, findsOneWidget);

      await _tap(tester, 'score_a');
      await _until(
        tester,
        find.descendant(of: _key('score_a'), matching: find.text('1')),
      );
      await _tap(tester, 'undo_point');
      await _until(tester, scoreA);
      await tester.tap(find.byTooltip(AppCopy.back));
      await tester.pumpAndSettle();
      await _until(tester, _key('continue_match_1'));
    },
  );

  _testApp(
    'membuka rute langsung dan kembali dari halaman yang tidak tersedia',
    (tester, container) async {
      await _until(tester, find.text(AppCopy.homeEmpty));
      final router = container.read(appRouterProvider);

      router.go('/pemain/99');
      await _until(tester, find.text(AppCopy.playersError));
      expect(find.byType(NavigationBar), findsNothing);
      router.go('/pertandingan/99/skor');
      await _until(tester, find.text(AppCopy.notFound));
      expect(find.text(AppCopy.detailLive), findsOneWidget);
      router.go('/pertandingan/99');
      await _until(tester, find.text(AppCopy.notFound));
      expect(find.text(AppCopy.detailTitle), findsOneWidget);

      router.go('/halaman-tidak-ada');
      await _until(tester, find.text(AppCopy.routeNotFound));
      await tester.tap(find.text(AppCopy.homeBack));
      await tester.pumpAndSettle();
      await _tap(tester, 'nav_history');
      await _until(tester, find.text(AppCopy.historyEmpty));
    },
  );

  _testApp(
    'menahan ketukan saat game selesai dan membuka hasil dari lanskap',
    (tester, container) async {
      final router = container.read(appRouterProvider);
      router.go('/pertandingan/1/skor');
      await tester.binding.setSurfaceSize(const Size(844, 390));
      await _until(tester, _key('score_a'));

      await _tap(tester, 'score_a');
      await _until(tester, find.text(AppCopy.bannerGame(AppCopy.sideA)));
      await _tapAcrossBoundary(tester, container);
      await _until(tester, _key('next_game'));
      await tester.tapAt(const Offset(40, 180));
      await tester.pumpAndSettle();
      expect(_key('next_game'), findsOneWidget);

      await _tap(tester, 'overlay_undo_point');
      await _until(tester, find.text(AppCopy.bannerGame(AppCopy.sideA)));
      expect(
        find.descendant(of: _key('score_a'), matching: find.text('1')),
        findsOneWidget,
      );
      await _tap(tester, 'score_a');
      await _tap(tester, 'next_game');
      final nextGame = await container.read(matchRepositoryProvider).find(1);
      expect(nextGame?.rallies, ['A', 'A']);
      await _tap(tester, 'score_a');
      await _until(tester, find.text(AppCopy.bannerMatch(AppCopy.sideA)));
      await _tapAcrossBoundary(tester, container);
      await _tap(tester, 'view_result');
      await _until(tester, find.text('Ayu menang'));
      final finished = await container.read(matchRepositoryProvider).find(1);
      expect(finished?.rallies, ['A', 'A', 'A', 'A']);
      expect(find.text(AppCopy.streak), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(AppCopy.rally),
        120,
        maxScrolls: 6,
      );
      expect(find.text(AppCopy.rally), findsOneWidget);
    },
    engine: const MatchEngine(
      rules: BadmintonRules(
        pointsToWin: 2,
        minLead: 1,
        maxPoints: 3,
        gamesToWin: 2,
      ),
    ),
    seedMatch: true,
  );

  _testApp(
    'ganda menampilkan server dan penerima sesuai rotasi BWF',
    (tester, container) async {
      container.read(appRouterProvider).go('/pertandingan/1/skor');
      await _until(tester, _key('score_a'));

      // Awal game: pemain kotak kanan yang servis, penerimanya pemain kanan lawan.
      expect(find.textContaining('${AppCopy.serve} · Arya'), findsOneWidget);
      expect(find.textContaining('${AppCopy.receive} · Dwi'), findsOneWidget);

      // Sisi servis menang: server tetap Arya, pindah ke kotak kiri, jadi
      // penerimanya pemain kiri lawan.
      await _tap(tester, 'score_a');
      await _until(tester, find.textContaining('${AppCopy.receive} · Yoga'));
      expect(find.textContaining('${AppCopy.serve} · Arya'), findsOneWidget);

      // Sisi penerima menang: servis pindah ke pemain B yang ada di kotak kiri.
      await _tap(tester, 'score_b');
      await _until(tester, find.textContaining('${AppCopy.serve} · Yoga'));
      expect(find.textContaining('${AppCopy.receive} · Arya'), findsOneWidget);
    },
    seedMatch: true,
    doubles: true,
  );

  _testApp(
    'overlay game selesai tetap terbuka setelah layar diputar',
    (tester, container) async {
      container.read(appRouterProvider).go('/pertandingan/1/skor');
      await _until(tester, _key('score_a'));
      await _tap(tester, 'score_a');
      await _tap(tester, 'score_a');
      await _until(tester, _key('next_game'));

      await tester.binding.setSurfaceSize(const Size(844, 390));
      await tester.pumpAndSettle();
      expect(_key('next_game'), findsOneWidget);

      await _tap(tester, 'next_game');
      await _until(tester, _key('score_a'));
      expect(_key('next_game'), findsNothing);
      expect(find.textContaining('${AppCopy.gameN(1)} · 2'), findsOneWidget);
    },
    engine: const MatchEngine(
      rules: BadmintonRules(
        pointsToWin: 2,
        minLead: 1,
        maxPoints: 3,
        gamesToWin: 2,
      ),
    ),
    seedMatch: true,
  );

  _testApp(
    'skor A lalu B langsung 1–1 dan tetap 1–1 setelah SQLite menyimpan',
    (tester, container) async {
      container.read(appRouterProvider).go('/pertandingan/1/skor');
      await _until(tester, _key('score_a'));

      final context = tester.element(_key('score_a'));
      final chalk = Theme.of(context).colorScheme.primary;
      final colors = ScoreColors.of(context);
      BorderSide border(String side) {
        final card = tester.widget<AnimatedContainer>(
          find.descendant(
            of: _key('score_$side'),
            matching: find.byType(AnimatedContainer),
          ),
        );
        return ((card.decoration! as BoxDecoration).border! as Border).left;
      }

      void expectOneAll() {
        expect(_score('a', '1'), findsOneWidget);
        expect(_score('b', '1'), findsOneWidget);
        final court = tester.widget<CourtPair>(
          find.descendant(
            of: _key('score_b'),
            matching: find.byType(CourtPair),
          ),
        );
        expect(court.serve.server, Side.b);
        expect(court.serve.court, ServiceCourt.kiri);
        expect(find.text(AppCopy.bannerGameBoth), findsOneWidget);
      }

      await _withLockedDatabase(container, () async {
        await tester.tap(_key('score_a'));
        await tester.pump();
        expect(_score('a', '1'), findsOneWidget);
        expect(_score('b', '0'), findsOneWidget);
        expect(find.text(AppCopy.bannerGame(AppCopy.sideA)), findsOneWidget);
        expect(border('a'), BorderSide(color: chalk, width: 4));
        expect(border('b').color, colors.sideB.accent);

        await tester.tap(_key('score_b'));
        await tester.pump();
        expectOneAll();
        expect(border('b'), BorderSide(color: chalk, width: 4));
        expect(_enabledUndo(), findsNothing);

        await tester.tap(find.byTooltip(AppCopy.back));
        await tester.pump();
        expect(find.text(AppCopy.snackSaveBusy), findsOneWidget);
        expect(
          tester.widget<SnackBar>(find.byType(SnackBar)).duration,
          const Duration(seconds: 3),
        );
      });
      await _until(tester, _enabledUndo());
      expectOneAll();
      expect(border('a').color, colors.sideA.accent);
      expect(border('b').color, colors.sideB.accent);
      final repository = container.read(matchRepositoryProvider);
      expect((await repository.find(1))?.rallies, ['A', 'B']);

      await _withLockedDatabase(container, () async {
        await tester.tap(_key('undo_point'));
        await tester.pump();
        await tester.tap(_key('score_b'));
        await tester.pumpAndSettle();
        expect(find.text(AppCopy.snackPointMissedUndo), findsOneWidget);
        expectOneAll();
      });
      await _until(tester, _score('b', '0'));
      expect((await repository.find(1))?.rallies, ['A']);
    },
    engine: const MatchEngine(
      rules: BadmintonRules(
        pointsToWin: 2,
        minLead: 1,
        maxPoints: 3,
        gamesToWin: 2,
      ),
    ),
    seedMatch: true,
  );

  _testApp('skor SQLite menggantikan proyeksi saat hasilnya berbeda', (
    tester,
    container,
  ) async {
    container.read(appRouterProvider).go('/pertandingan/1/skor');
    await _until(tester, _key('score_a'));

    final repository = container.read(matchRepositoryProvider);
    final match = (await repository.find(1))!;
    await _withLockedDatabase(
      container,
      () async {
        await tester.tap(_key('score_a'));
        await tester.pump();
        expect(_score('a', '1'), findsOneWidget);
        expect(_score('b', '0'), findsOneWidget);
      },
      beforeRelease: (transaction) async {
        await transaction.update(
          AppDatabase.matchesTable,
          {
            'rallies': match.copyWith(rallies: ['B']).toMap()['rallies'],
          },
          where: 'id = ?',
          whereArgs: [match.id],
        );
      },
    );
    await _until(tester, _enabledUndo());
    expect(_score('a', '1'), findsOneWidget);
    expect(_score('b', '1'), findsOneWidget);
    expect((await repository.find(1))?.rallies, ['B', 'A']);
  }, seedMatch: true);

  _testApp('gagal menyimpan menghapus poin yang belum tersimpan dari layar', (
    tester,
    container,
  ) async {
    container.read(appRouterProvider).go('/pertandingan/1/skor');
    await _until(tester, _key('score_a'));

    final database = await container.read(appDatabaseProvider).database;
    await database.execute("""
      CREATE TRIGGER reject_rally_b BEFORE UPDATE OF rallies
      ON ${AppDatabase.matchesTable} WHEN instr(NEW.rallies, 'B') > 0
      BEGIN
        SELECT RAISE(ABORT, 'test write error');
      END
    """);
    await _withLockedDatabase(container, () async {
      await tester.tap(_key('score_a'));
      await tester.pump();
      await tester.tap(_key('score_b'));
      await tester.pump();
      expect(_score('a', '1'), findsOneWidget);
      expect(_score('b', '1'), findsOneWidget);
      expect(_enabledUndo(), findsNothing);
    });
    await _until(tester, find.text(AppCopy.scoreError));
    expect(_score('a', '1'), findsOneWidget);
    expect(_score('b', '0'), findsOneWidget);
    expect(_enabledUndo(), findsOneWidget);
    final repository = container.read(matchRepositoryProvider);
    expect((await repository.find(1))?.rallies, ['A']);
  }, seedMatch: true);
}

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _score(String side, String points) =>
    find.descendant(of: _key('score_$side'), matching: find.text(points));

Finder _enabledUndo() => find.byWidgetPredicate(
  (widget) =>
      widget is OutlinedButton &&
      widget.key == const ValueKey('undo_point') &&
      widget.onPressed != null,
);

Future<void> _tapAcrossBoundary(
  WidgetTester tester,
  ProviderContainer container,
) {
  return _withLockedDatabase(container, () async {
    await tester.tap(_key('score_a'));
    await tester.pump();
    expect(_score('a', '2'), findsOneWidget);
    await tester.tap(_key('score_b'));
    await tester.pump();
    expect(find.text(AppCopy.snackPointMissed), findsOneWidget);
  });
}

Future<void> _withLockedDatabase(
  ProviderContainer container,
  Future<void> Function() run, {
  Future<void> Function(Transaction)? beforeRelease,
}) async {
  final database = await container.read(appDatabaseProvider).database;
  final locked = Completer<void>();
  final release = Completer<void>();
  final transaction = database.transaction((txn) async {
    locked.complete();
    await release.future;
    await beforeRelease?.call(txn);
  });
  try {
    await Future.any<void>([locked.future, transaction]);
    await run();
  } finally {
    release.complete();
    await transaction;
  }
}

void _testApp(
  String description,
  Future<void> Function(WidgetTester, ProviderContainer) run, {
  MatchEngine engine = const MatchEngine(),
  bool seedMatch = false,
  bool doubles = false,
}) {
  testWidgets(description, (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    final database = AppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        matchEngineProvider.overrideWithValue(engine),
      ],
    );
    try {
      if (seedMatch) await _seedMatch(container, doubles: doubles);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BadmintonApp(),
        ),
      );
      await run(tester, container);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      await database.close();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.binding.setSurfaceSize(null);
    }
  });
}

Future<void> _seedMatch(
  ProviderContainer container, {
  bool doubles = false,
}) async {
  final players = container.read(playerRepositoryProvider);
  final now = DateTime(2026, 12, 4);
  Future<int> add(String name) async =>
      (await players.save(Player(name: name, createdAt: now))).id!;

  // Urutan nama ganda: kotak kanan lalu kotak kiri pada awal game.
  final sideA = doubles
      ? [await add('Arya'), await add('Agus')]
      : [await add('Ayu')];
  final sideB = doubles
      ? [await add('Dwi'), await add('Yoga')]
      : [await add('Budi')];
  await container
      .read(matchRepositoryProvider)
      .create(
        Match(
          type: doubles ? MatchType.doubles : MatchType.singles,
          sideA: sideA,
          sideB: sideB,
          firstServer: Side.a,
          createdAt: now,
        ),
      );
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = _key(key);
  await _until(tester, target);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _typeIn(WidgetTester tester, String key, String text) async {
  final field = find.descendant(
    of: _key(key),
    matching: find.byType(TextFormField),
  );
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var frame = 0; frame < 80; frame++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
      return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  expect(finder, findsOneWidget);
}
