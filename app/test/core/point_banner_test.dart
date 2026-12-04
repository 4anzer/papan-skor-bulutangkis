import 'package:flutter_test/flutter_test.dart';
import 'package:skor_bulutangkis/badminton_core.dart';

import 'bantu_uji.dart';

void main() {
  group('contoh banner dari DESIGN.md', () {
    test('20-19: hanya sisi yang berada di 20', () {
      final state = stateWith(a: 20, b: 19);

      expect(state.wouldWinGame(Side.a), isTrue);
      expect(state.wouldWinGame(Side.b), isFalse);
      expect(state.banner, const PointBanner.gamePoint(Side.a));
    });

    test('20-20: tanpa banner', () {
      expect(stateWith(a: 20, b: 20).banner, isNull);
    });

    test('21-20: sisi yang berada di 21, karena poin berikutnya 22-20', () {
      final state = stateWith(a: 21, b: 20);

      expect(state.banner, const PointBanner.gamePoint(Side.a));
    });

    test('29-29: kedua sisi', () {
      final state = stateWith(a: 29, b: 29);

      expect(state.banner, const PointBanner.gamePointBoth());
      expect(state.banner?.isBoth, isTrue);
      expect(state.banner?.isGamePoint, isTrue);
    });

    test('kedudukan game 1-0 dan 20-19: poin penentu pertandingan', () {
      final state = stateWith(finished: const [(21, 16)], a: 20, b: 19);

      expect(state.gamesWonA, 1);
      expect(state.wouldWinMatch(Side.a), isTrue);
      expect(state.banner, const PointBanner.matchPoint(Side.a));
      expect(state.banner?.isMatchPoint, isTrue);
    });
  });

  group('banner lainnya', () {
    test('0-0 di awal game: tanpa banner', () {
      final state = stateWith();

      expect(state.banner, isNull);
      expect(state.wouldWinGame(Side.a), isFalse);
      expect(state.wouldWinMatch(Side.a), isFalse);
    });

    test('poin penentu game belum berarti poin penentu pertandingan', () {
      final state = stateWith(a: 20, b: 19);

      expect(state.wouldWinGame(Side.a), isTrue);
      expect(state.wouldWinMatch(Side.a), isFalse);
    });

    test('pertandingan menang dulu, baru game: 1-0 dan 29-29', () {
      final state = stateWith(finished: const [(21, 16)], a: 29, b: 29);

      // A bisa menutup pertandingan, B baru bisa menutup game.
      expect(state.wouldWinMatch(Side.a), isTrue);
      expect(state.wouldWinMatch(Side.b), isFalse);
      expect(state.wouldWinGame(Side.b), isTrue);
      expect(state.banner, const PointBanner.matchPoint(Side.a));
    });

    test('game penentu 29-29: kedua sisi poin penentu pertandingan', () {
      final state = stateWith(
        finished: const [(21, 16), (18, 21)],
        a: 29,
        b: 29,
      );

      expect(state.isDecider, isTrue);
      expect(state.banner, const PointBanner.matchPointBoth());
    });

    test('pertandingan selesai: tanpa banner', () {
      const engine = MatchEngine();
      final state = engine.stateOf(finishedMatch());

      expect(state.isFinished, isTrue);
      expect(state.banner, isNull);
      expect(state.wouldWinGame(Side.a), isFalse);
      expect(state.wouldWinMatch(Side.a), isFalse);
    });

    test('banner ikut aturan, bukan angka tetap', () {
      const engine = MatchEngine(rules: BadmintonRules(pointsToWin: 15));
      final state = stateWith(a: 14, b: 13, engine: engine);

      expect(state.banner, const PointBanner.gamePoint(Side.a));
      // 14-14 belum poin penentu, 15-14 sudah (poin berikutnya 16-14).
      expect(stateWith(a: 14, b: 14, engine: engine).banner, isNull);
      expect(
        stateWith(a: 15, b: 14, engine: engine).banner,
        const PointBanner.gamePoint(Side.a),
      );
    });

    test('PointBanner membandingkan jenis dan sisi', () {
      expect(
        const PointBanner.gamePoint(Side.a),
        isNot(const PointBanner.matchPoint(Side.a)),
      );
      expect(
        const PointBanner.gamePoint(Side.a),
        isNot(const PointBanner.gamePoint(Side.b)),
      );
      expect(const PointBanner.matchPoint(Side.b).side, Side.b);
      expect(const PointBanner.matchPointBoth().side, isNull);
    });
  });
}
