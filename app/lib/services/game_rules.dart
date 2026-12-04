import '../models/side.dart';
import 'badminton_rules.dart';

/// Kotak servis: kanan bila skor server genap, kiri bila ganjil.
enum ServiceCourt {
  kanan,
  kiri;

  String get label => this == ServiceCourt.kanan ? 'Kanan' : 'Kiri';
}

/// Fungsi murni aturan satu game. Semua angka datang dari [BadmintonRules].

/// Apakah game sudah selesai dengan skor [a] dan [b]?
bool isGameOver(
  int a,
  int b, {
  BadmintonRules rules = BadmintonRules.standard,
}) {
  _pastikanTidakNegatif(a, b);
  final tertinggi = a > b ? a : b;
  final terendah = a > b ? b : a;
  if (tertinggi >= rules.maxPoints) return true;
  return tertinggi >= rules.pointsToWin &&
      tertinggi - terendah >= rules.minLead;
}

/// Pemenang game, atau null bila game belum selesai.
Side? gameWinner(
  int a,
  int b, {
  BadmintonRules rules = BadmintonRules.standard,
}) {
  if (a == b) return null;
  if (!isGameOver(a, b, rules: rules)) return null;
  return a > b ? Side.a : Side.b;
}

/// Kotak servis berdasarkan skor sisi yang servis.
ServiceCourt serviceCourt(int serverScore) {
  if (serverScore < 0) {
    throw ArgumentError.value(
      serverScore,
      'serverScore',
      'Tidak boleh negatif',
    );
  }
  return serverScore.isEven ? ServiceCourt.kanan : ServiceCourt.kiri;
}

/// Apakah game penentu (game terakhir) perlu dimainkan?
/// Pada best of 3 ini bernilai true saat kedudukan game 1-1.
bool isDeciderNeeded(
  int gamesA,
  int gamesB, {
  BadmintonRules rules = BadmintonRules.standard,
}) {
  _pastikanTidakNegatif(gamesA, gamesB);
  final butuh = rules.gamesToWin - 1;
  return gamesA == butuh && gamesB == butuh;
}

void _pastikanTidakNegatif(int a, int b) {
  if (a < 0 || b < 0) {
    throw ArgumentError('Skor tidak boleh negatif: $a-$b');
  }
}
