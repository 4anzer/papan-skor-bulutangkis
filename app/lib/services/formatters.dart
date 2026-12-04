import '../models/match.dart';
import 'match_state.dart';

/// Format angka, tanggal, dan durasi sebagai fungsi murni, mengikuti tabel
/// microcopy di design/DESIGN.md. Tidak ada ketergantungan ke Flutter atau
/// paket intl, supaya hasilnya pasti sama di test dan di layar.

/// Tanda pisah en (U+2013) untuk skor, bukan tanda hubung.
const String enDash = '\u2013';

/// Titik tengah (U+00B7) sebagai pemisah meta di kartu.
const String middleDot = '\u00B7';

/// Nama bulan pendek Bahasa Indonesia, index 0 = Januari.
const List<String> monthNamesShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Teks durasi dari tabel microcopy.
const String durUnderText = 'kurang dari 1 mnt';
const String liveText = 'Berlangsung';

/// '21–19'.
String formatScore(int a, int b) => '$a$enDash$b';

/// Skor satu game, memakai tanda pisah en.
String formatGameScore(GameScore game) => formatScore(game.scoreA, game.scoreB);

/// Deretan skor game: '21–19, 16–21, 21–18'.
String formatGameScores(Iterable<GameScore> games) =>
    games.map(formatGameScore).join(', ');

/// Tanggal pendek untuk kartu: '2 Des'.
String formatShortDate(DateTime date) =>
    '${date.day} ${monthNamesShort[date.month - 1]}';

/// Tanggal panjang untuk halaman hasil: '2 Des 2026'.
String formatLongDate(DateTime date) => '${formatShortDate(date)} ${date.year}';

/// Jam 24 dengan titik: '19.40'.
String formatTime24(DateTime date) => '${_dua(date.hour)}.${_dua(date.minute)}';

/// Durasi, selalu dibulatkan ke bawah:
/// 'kurang dari 1 mnt', '41 mnt', atau '1 jam 5 mnt'.
String formatDuration(Duration duration) {
  final menit = duration.isNegative ? 0 : duration.inMinutes;
  if (menit < 1) return durUnderText;
  if (menit < 60) return '$menit mnt';
  return '${menit ~/ 60} jam ${menit % 60} mnt';
}

/// Durasi pertandingan yang masih berjalan: 'Berlangsung · 12 mnt'.
String formatLiveDuration(Duration duration) =>
    '$liveText $middleDot ${formatDuration(duration)}';

/// Lama pertandingan: sampai `finishedAt` bila sudah selesai, atau sampai
/// sekarang bila masih berjalan. Tidak pernah negatif.
Duration matchDuration(Match match, {DateTime? now}) {
  final akhir = match.finishedAt ?? now ?? DateTime.now();
  final selisih = akhir.difference(match.createdAt);
  return selisih.isNegative ? Duration.zero : selisih;
}

/// Teks durasi siap tampil untuk kartu dan halaman hasil: '41 mnt' bila sudah
/// selesai, 'Berlangsung · 12 mnt' bila masih berjalan.
String formatMatchDuration(Match match, {DateTime? now}) {
  final durasi = matchDuration(match, now: now);
  return match.isFinished ? formatDuration(durasi) : formatLiveDuration(durasi);
}

String _dua(int nilai) => nilai.toString().padLeft(2, '0');
