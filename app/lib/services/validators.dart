import '../models/match.dart';
import '../models/side.dart';

/// Validator form sebagai fungsi Dart murni: kembalikan null bila valid, atau
/// pesan error siap tampil. Semua teks diambil apa adanya dari tabel microcopy
/// di design/DESIGN.md, supaya layar tidak perlu menyusun kalimat sendiri.
///
/// Catatan: [FormMessages.errNoteChar] adalah satu-satunya pesan yang belum ada
/// di tabel microcopy (tabel hanya punya batas panjang catatan).
class FormMessages {
  const FormMessages._();

  // Pemain.
  static const String errNameEmpty = 'Isi nama pemain.';
  static const String errNameShort = 'Nama minimal 2 karakter.';
  static const String errNameLong = 'Nama maksimal 40 karakter.';
  static const String errNameDigit = 'Nama tidak boleh berisi angka.';
  static const String errNameChar =
      'Nama hanya huruf, spasi, tanda hubung, apostrof, atau titik.';

  // Klub.
  static const String errClubShort = 'Klub minimal 2 karakter.';
  static const String errClubLong = 'Klub maksimal 40 karakter.';
  static const String errClubChar =
      'Klub hanya huruf, spasi, tanda hubung, apostrof, atau titik.';

  // Susunan pertandingan.
  static const String errPickA = 'Pilih pemain sisi A.';
  static const String errPickB = 'Pilih pemain sisi B.';
  static const String errPickA2 = 'Pilih dua pemain untuk sisi A.';
  static const String errPickB2 = 'Pilih dua pemain untuk sisi B.';
  static const String errDup = 'Pemain ini sudah ada di pertandingan.';
  static const String errServe = 'Pilih siapa yang servis duluan.';

  // Turnamen dan catatan.
  static const String errEvent = 'Nama turnamen maksimal 60 karakter.';
  static const String errEventChar =
      'Turnamen hanya huruf, angka, spasi, atau tanda hubung.';
  static const String errNote = 'Catatan maksimal 200 karakter.';
  static const String errNoteChar =
      'Catatan tidak boleh berisi karakter kontrol.';
}

/// Batas panjang bidang form. Dipakai juga oleh
/// `LengthLimitingTextInputFormatter` di layar.
class FormLimits {
  const FormLimits._();

  static const int nameMin = 2;
  static const int nameMax = 40;
  static const int clubMin = 2;
  static const int clubMax = 40;
  static const int tournamentMax = 60;
  static const int notesMax = 200;
}

/// Huruf Latin (termasuk beraksen), tanda hubung, apostrof lurus dan miring,
/// serta titik. Angka dan simbol lain tidak termasuk.
final RegExp _namaToken = RegExp(r"^[A-Za-zÀ-ÖØ-öø-ÿĀ-ɏ.'’\-]+$");

/// Huruf, angka, spasi, dan tanda hubung untuk nama turnamen.
final RegExp _turnamenToken = RegExp(r'^[A-Za-zÀ-ÖØ-öø-ÿĀ-ɏ0-9\-]+$');

final RegExp _angka = RegExp(r'\d');

/// Karakter kontrol, kecuali baris baru yang masih wajar di catatan.
final RegExp _karakterKontrol = RegExp(r'[\x00-\x09\x0B-\x1F\x7F]');

/// Nama pemain: wajib, 2-40 karakter setelah dipangkas, huruf Latin, spasi
/// tunggal, tanda hubung, apostrof, dan titik.
String? validatePlayerName(String? value) {
  final teks = (value ?? '').trim();
  if (teks.isEmpty) return FormMessages.errNameEmpty;
  if (_angka.hasMatch(teks)) return FormMessages.errNameDigit;
  if (!_cocokPolaNama(teks)) return FormMessages.errNameChar;
  if (teks.length < FormLimits.nameMin) return FormMessages.errNameShort;
  if (teks.length > FormLimits.nameMax) return FormMessages.errNameLong;
  return null;
}

/// Klub: opsional, aturannya sama dengan nama pemain. Angka masuk pesan
/// karakter karena tabel microcopy tidak punya pesan angka khusus klub.
String? validateClub(String? value) {
  final teks = (value ?? '').trim();
  if (teks.isEmpty) return null;
  if (!_cocokPolaNama(teks)) return FormMessages.errClubChar;
  if (teks.length < FormLimits.clubMin) return FormMessages.errClubShort;
  if (teks.length > FormLimits.clubMax) return FormMessages.errClubLong;
  return null;
}

/// Nama lain untuk [validateClub], dipakai layar form pemain supaya pasangan
/// validatornya terbaca sejajar dengan [validatePlayerName].
String? validatePlayerClub(String? value) => validateClub(value);

/// Nama turnamen: opsional, maksimal 60 karakter, huruf, angka, spasi, dan
/// tanda hubung.
String? validateTournament(String? value) {
  final teks = (value ?? '').trim();
  if (teks.isEmpty) return null;
  if (teks.length > FormLimits.tournamentMax) return FormMessages.errEvent;
  final bagian = teks.split(' ');
  for (final kata in bagian) {
    if (kata.isEmpty || !_turnamenToken.hasMatch(kata)) {
      return FormMessages.errEventChar;
    }
  }
  return null;
}

/// Catatan: opsional, maksimal 200 karakter, tanpa karakter kontrol.
String? validateNotes(String? value) {
  final teks = (value ?? '').trim();
  if (teks.isEmpty) return null;
  if (teks.length > FormLimits.notesMax) return FormMessages.errNote;
  if (_karakterKontrol.hasMatch(teks)) return FormMessages.errNoteChar;
  return null;
}

/// Susunan pertandingan sebelum tombol "Mulai pertandingan".
/// Slot yang belum terisi diisi null di [sideA] / [sideB].
String? validateMatchSetup({
  required MatchType type,
  required List<int?> sideA,
  required List<int?> sideB,
  Side? firstServer,
}) {
  final a = sideA.whereType<int>().toList();
  final b = sideB.whereType<int>().toList();
  final butuh = type.playersPerSide;

  if (a.length < butuh) {
    return butuh == 1 ? FormMessages.errPickA : FormMessages.errPickA2;
  }
  if (b.length < butuh) {
    return butuh == 1 ? FormMessages.errPickB : FormMessages.errPickB2;
  }

  final semua = [...a, ...b];
  if (semua.toSet().length != semua.length) return FormMessages.errDup;

  if (firstServer == null) return FormMessages.errServe;
  return null;
}

/// Apakah pemain ini sudah dipakai di salah satu slot? Dipakai sheet pemilih
/// untuk mematikan baris dan untuk menolak pilihan ganda lebih awal.
bool isPlayerPicked(
  int playerId, {
  required List<int?> sideA,
  required List<int?> sideB,
}) => sideA.contains(playerId) || sideB.contains(playerId);

bool _cocokPolaNama(String teks) {
  for (final kata in teks.split(' ')) {
    // Kata kosong berarti ada spasi ganda.
    if (kata.isEmpty || !_namaToken.hasMatch(kata)) return false;
  }
  return true;
}
