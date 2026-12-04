import 'map_utils.dart';

/// Penanda "tidak diisi" untuk copyWith, supaya nilai null tetap bisa dikirim
/// secara sengaja (misalnya menghapus nama klub).
const Object _unset = Object();

/// Pemain yang bisa dipilih untuk sebuah pertandingan.
class Player {
  const Player({
    this.id,
    required this.name,
    this.club,
    required this.createdAt,
  });

  /// Membaca satu baris tabel `players`.
  factory Player.fromMap(Map<String, Object?> map) => Player(
    id: parseId(map['id']),
    name: (map['name'] as String?)?.trim() ?? '',
    club: _bersih(map['club'] as String?),
    createdAt: parseTimestamp(map['created_at']) ?? DateTime.now(),
  );

  /// Nama kolom tabel, dipakai juga oleh lapisan database.
  static const List<String> columns = ['id', 'name', 'club', 'created_at'];

  final int? id;
  final String name;
  final String? club;
  final DateTime createdAt;

  /// Baris tabel `players`. Kolom `id` hanya ikut bila sudah ada nilainya,
  /// supaya `insert` membiarkan sqflite yang membuat id.
  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'club': club,
    'created_at': encodeTimestamp(createdAt),
  };

  Player copyWith({
    Object? id = _unset,
    String? name,
    Object? club = _unset,
    DateTime? createdAt,
  }) => Player(
    id: id == _unset ? this.id : id as int?,
    name: name ?? this.name,
    club: club == _unset ? this.club : club as String?,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Player &&
      other.id == id &&
      other.name == name &&
      other.club == club &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, club, createdAt);

  @override
  String toString() => 'Player(id: $id, name: $name, club: $club)';
}

String? _bersih(String? teks) {
  final hasil = teks?.trim();
  return (hasil == null || hasil.isEmpty) ? null : hasil;
}
