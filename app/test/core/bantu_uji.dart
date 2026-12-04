import 'package:skor_bulutangkis/badminton_core.dart';

/// 'ABBA' -> ['A','B','B','A'], supaya test enak dibaca.
List<String> r(String teks) => teks.split('');

/// Rangkaian rally yang membuat skor satu game berakhir tepat di [a]-[b].
/// Poin diambil bergantian lebih dulu supaya game tidak selesai lebih awal,
/// lalu sisanya diambil oleh sisi yang skornya lebih tinggi.
List<String> ralliesForScore(int a, int b) {
  final terendah = a < b ? a : b;
  final hasil = <String>[];
  for (var i = 0; i < terendah; i++) {
    hasil.add('A');
    hasil.add('B');
  }
  final sisa = (a - terendah) + (b - terendah);
  final kode = a > b ? 'A' : 'B';
  for (var i = 0; i < sisa; i++) {
    hasil.add(kode);
  }
  return hasil;
}

/// Pertandingan untuk test, dengan id pemain yang gampang dikenali.
Match matchOf({
  MatchType type = MatchType.singles,
  Side firstServer = Side.a,
  List<String> rallies = const [],
  MatchStatus status = MatchStatus.inProgress,
  Side? winner,
  DateTime? finishedAt,
}) => Match(
  id: 1,
  type: type,
  sideA: type == MatchType.singles ? const [10] : const [10, 11],
  sideB: type == MatchType.singles ? const [20] : const [20, 21],
  firstServer: firstServer,
  rallies: rallies,
  status: status,
  winner: winner,
  createdAt: DateTime(2026, 12, 4, 10),
  finishedAt: finishedAt,
);

/// Pertandingan yang sudah selesai 2-0 untuk sisi A (aturan standar).
Match finishedMatch({MatchEngine engine = const MatchEngine()}) {
  final rules = engine.rules;
  final rallies = [
    ...ralliesForScore(rules.pointsToWin, rules.pointsToWin - 2),
    ...ralliesForScore(rules.pointsToWin, rules.pointsToWin - 2),
  ];
  var match = matchOf();
  for (final kode in rallies) {
    match = engine.addRally(
      match,
      Side.parse(kode),
      at: DateTime(2026, 12, 4, 11),
    );
  }
  return match;
}
