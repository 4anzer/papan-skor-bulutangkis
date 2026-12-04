import '../models/side.dart';
import 'match_state.dart';

/// Poin beruntun terpanjang untuk kedua sisi pada satu lingkup
/// (satu game atau seluruh pertandingan).
class StreakSummary {
  const StreakSummary({required this.sideA, required this.sideB});

  final int sideA;
  final int sideB;

  int of(Side side) => side == Side.a ? sideA : sideB;

  /// Sisi dengan beruntun terpanjang, null bila sama panjang.
  Side? get best {
    if (sideA == sideB) return null;
    return sideA > sideB ? Side.a : Side.b;
  }

  @override
  bool operator ==(Object other) =>
      other is StreakSummary && other.sideA == sideA && other.sideB == sideB;

  @override
  int get hashCode => Object.hash(sideA, sideB);

  @override
  String toString() => 'StreakSummary(A: $sideA, B: $sideB)';
}

/// Statistik bonus: poin beruntun terpanjang per sisi, untuk seluruh
/// pertandingan dan untuk tiap game.
class StreakStats {
  const StreakStats({required this.overall, required this.perGame});

  /// Dihitung dari keadaan pertandingan yang sudah dihitung MatchEngine.
  factory StreakStats.of(MatchState state) => StreakStats(
    overall: hitung(state.rallies),
    perGame: List.unmodifiable(state.games.map((game) => hitung(game.rallies))),
  );

  /// Beruntun terpanjang sepanjang pertandingan. Dihitung dari seluruh daftar
  /// rally, jadi beruntun boleh melewati batas game (lihat DECISIONS.md).
  final StreakSummary overall;

  /// Beruntun terpanjang per game, urutannya sama dengan `MatchState.games`.
  final List<StreakSummary> perGame;

  /// Beruntun terpanjang dari satu daftar rally ('A'/'B').
  static StreakSummary hitung(List<String> rallies) {
    var terpanjangA = 0;
    var terpanjangB = 0;
    var berjalan = 0;
    Side? pemilik;

    for (final kode in rallies) {
      final sisi = Side.tryParse(kode);
      if (sisi == null) continue;
      if (sisi == pemilik) {
        berjalan++;
      } else {
        pemilik = sisi;
        berjalan = 1;
      }
      if (sisi == Side.a) {
        if (berjalan > terpanjangA) terpanjangA = berjalan;
      } else {
        if (berjalan > terpanjangB) terpanjangB = berjalan;
      }
    }

    return StreakSummary(sideA: terpanjangA, sideB: terpanjangB);
  }

  @override
  String toString() => 'StreakStats(overall: $overall, game: $perGame)';
}
