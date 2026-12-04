import 'side.dart';

/// Pembantu konversi antara objek Dart dan baris sqflite.
///
/// sqflite hanya menyimpan int, double, String, dan Uint8List, jadi:
/// - daftar id pemain disimpan sebagai '1,2',
/// - daftar rally disimpan sebagai 'ABBA',
/// - tanggal disimpan sebagai teks ISO-8601 dalam UTC.

/// Nilai kolom id: int, teks angka, atau null (baris yang belum disimpan).
int? parseId(Object? value) => _toInt(value);

/// '1,2' -> [1, 2]. Nilai kosong atau bukan angka diabaikan.
List<int> parsePlayerIds(Object? value) {
  if (value is List) {
    return value.whereType<Object>().map(_toInt).whereType<int>().toList();
  }
  if (value is! String) return const [];
  return value
      .split(',')
      .map((bagian) => int.tryParse(bagian.trim()))
      .whereType<int>()
      .toList();
}

/// [1, 2] -> '1,2'.
String encodePlayerIds(Iterable<int> ids) => ids.join(',');

/// Pemisah salinan nama pemain. Bukan koma, karena nama boleh berisi koma.
const String nameSeparator = '|';

/// 'Made Arya|Putu Agus' -> ['Made Arya', 'Putu Agus'].
/// Nama kosong dibuang, spasi di ujung dipangkas.
List<String> parseNames(Object? value) {
  final sumber = switch (value) {
    String teks => teks.split(nameSeparator),
    List<Object?> daftar => daftar.map((e) => e?.toString() ?? '').toList(),
    _ => const <String>[],
  };
  return sumber
      .map((nama) => nama.trim())
      .where((nama) => nama.isNotEmpty)
      .toList();
}

/// ['Made Arya', 'Putu Agus'] -> 'Made Arya|Putu Agus'.
/// Pemisah di dalam nama diganti spasi supaya baris tetap bisa dibaca kembali.
String encodeNames(Iterable<String> names) => names
    .map((nama) => nama.replaceAll(nameSeparator, ' ').trim())
    .where((nama) => nama.isNotEmpty)
    .join(nameSeparator);

/// 'ABBA' atau ['A','B'] -> ['A','B','B','A']. Huruf lain dibuang.
List<String> parseRallies(Object? value) {
  final sumber = switch (value) {
    String teks => teks.split(''),
    List<Object?> daftar => daftar.map((e) => e?.toString() ?? '').toList(),
    _ => const <String>[],
  };
  return sumber
      .map(Side.tryParse)
      .whereType<Side>()
      .map((sisi) => sisi.code)
      .toList();
}

/// ['A','B'] -> 'AB'.
String encodeRallies(Iterable<String> rallies) => rallies.join();

/// Teks ISO-8601 (atau milidetik epoch) -> [DateTime] waktu lokal.
DateTime? parseTimestamp(Object? value) {
  if (value is DateTime) return value;
  if (value is int) {
    return DateTime.fromMillisecondsSinceEpoch(value).toLocal();
  }
  if (value is! String || value.trim().isEmpty) return null;
  return DateTime.tryParse(value.trim())?.toLocal();
}

/// [DateTime] -> teks ISO-8601 UTC, agar urutan teks sama dengan urutan waktu.
String? encodeTimestamp(DateTime? waktu) => waktu?.toUtc().toIso8601String();

int? _toInt(Object? value) => switch (value) {
  int nilai => nilai,
  num nilai => nilai.toInt(),
  String teks => int.tryParse(teks.trim()),
  _ => null,
};
