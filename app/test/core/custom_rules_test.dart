import 'package:skor_bulutangkis/badminton_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantu_uji.dart';

/// Membuktikan semua angka aturan hanya tinggal di [BadmintonRules]:
/// mengganti aturan di satu tempat langsung mengubah perilaku mesin skor.
void main() {
  const rules15 = BadmintonRules(pointsToWin: 15);
  const engine15 = MatchEngine(rules: rules15);

  test('target poin 15: 15-13 selesai, 15-14 belum', () {
    expect(isGameOver(15, 13, rules: rules15), isTrue);
    expect(isGameOver(15, 14, rules: rules15), isFalse);
    expect(isGameOver(14, 12, rules: rules15), isFalse);
    expect(gameWinner(15, 13, rules: rules15), Side.a);
  });

  test('mesin skor memakai aturan 15 poin', () {
    final state = engine15.compute(
      type: MatchType.singles,
      firstServer: Side.a,
      rallies: ralliesForScore(15, 13),
    );

    expect(state.games.first.winner, Side.a);
    expect(state.games.first.scoreA, 15);
    expect(state.gamesWonA, 1);
    expect(state.isFinished, isFalse);
    expect(state.rules.pointsToWin, 15);
  });

  test('pertandingan 15 poin selesai setelah dua game', () {
    final match = finishedMatch(engine: engine15);

    expect(match.status, MatchStatus.finished);
    expect(match.winner, Side.a);
    expect(engine15.stateOf(match).games.map((g) => g.scoreA), [15, 15]);
  });

  test('batas atas poin bisa diganti', () {
    const rules = BadmintonRules(pointsToWin: 15, maxPoints: 21);

    expect(isGameOver(21, 20, rules: rules), isTrue);
    expect(isGameOver(20, 19, rules: rules), isFalse);
  });

  test('best of 1: satu game langsung menutup pertandingan', () {
    const engine = MatchEngine(rules: BadmintonRules(gamesToWin: 1));

    final state = engine.compute(
      type: MatchType.singles,
      firstServer: Side.a,
      rallies: ralliesForScore(21, 19),
    );

    expect(state.isFinished, isTrue);
    expect(state.winner, Side.a);
    expect(state.rules.maxGames, 1);
    expect(isDeciderNeeded(0, 0, rules: state.rules), isTrue);
  });

  test('aturan yang tidak masuk akal ditolak', () {
    var batas = 10;
    expect(
      () => BadmintonRules(maxPoints: batas),
      throwsA(isA<AssertionError>()),
    );
    batas = 0;
    expect(
      () => BadmintonRules(pointsToWin: batas),
      throwsA(isA<AssertionError>()),
    );
  });

  test('copyWith aturan dan maxGames', () {
    expect(BadmintonRules.standard.maxGames, 3);
    expect(rules15.copyWith(gamesToWin: 3).maxGames, 5);
    expect(rules15.copyWith(pointsToWin: 21), BadmintonRules.standard);
  });
}
