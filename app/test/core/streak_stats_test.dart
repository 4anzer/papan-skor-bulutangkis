import 'package:skor_bulutangkis/badminton_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantu_uji.dart';

void main() {
  const engine = MatchEngine();

  test('poin beruntun terpanjang per sisi dalam satu game', () {
    final state = engine.compute(
      type: MatchType.singles,
      firstServer: Side.a,
      rallies: r('AABABBBA'),
    );
    final statistik = StreakStats.of(state);

    expect(statistik.overall.sideA, 2);
    expect(statistik.overall.sideB, 3);
    expect(statistik.overall.best, Side.b);
    expect(statistik.perGame, hasLength(1));
    expect(statistik.perGame.first.sideB, 3);
  });

  test('beruntun dihitung per game dan untuk seluruh pertandingan', () {
    final state = engine.compute(
      type: MatchType.singles,
      firstServer: Side.a,
      // Game 1 berakhir 21-19 dengan dua poin terakhir milik A,
      // lalu A menambah satu poin lagi di awal game 2.
      rallies: [...ralliesForScore(21, 19), 'A', 'B', 'B', 'B'],
    );
    final statistik = StreakStats.of(state);

    expect(statistik.perGame, hasLength(2));
    expect(statistik.perGame[0].sideA, 2);
    expect(statistik.perGame[1].sideA, 1);
    expect(statistik.perGame[1].sideB, 3);
    // Beruntun keseluruhan boleh melewati batas game: 2 poin terakhir game 1
    // ditambah 1 poin pertama game 2.
    expect(statistik.overall.sideA, 3);
    expect(statistik.overall.sideB, 3);
    expect(statistik.overall.best, isNull);
  });

  test('pertandingan tanpa rally: semua beruntun nol', () {
    final statistik = StreakStats.of(engine.stateOf(matchOf()));

    expect(statistik.overall, const StreakSummary(sideA: 0, sideB: 0));
    expect(statistik.perGame.first.of(Side.a), 0);
  });
}
