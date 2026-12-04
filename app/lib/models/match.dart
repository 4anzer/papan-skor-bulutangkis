import 'map_utils.dart';
import 'side.dart';

const Object _unset = Object();

/// Jenis pertandingan.
enum MatchType {
  singles,
  doubles;

  /// Jumlah pemain per sisi: tunggal 1, ganda 2.
  int get playersPerSide => this == MatchType.singles ? 1 : 2;

  /// Label untuk tampilan.
  String get label => this == MatchType.singles ? 'Tunggal' : 'Ganda';

  static MatchType? tryParse(Object? value) {
    if (value is MatchType) return value;
    if (value is! String) return null;
    final teks = value.trim().toLowerCase();
    for (final tipe in MatchType.values) {
      if (tipe.name.toLowerCase() == teks) return tipe;
    }
    return null;
  }
}

/// Status pertandingan. Disimpan ke database sebagai [code] (snake_case).
enum MatchStatus {
  inProgress('in_progress'),
  finished('finished');

  const MatchStatus(this.code);

  /// Nilai kolom `status` di database.
  final String code;

  /// Menerima bentuk database ('in_progress') maupun nama enum ('inProgress').
  static MatchStatus? tryParse(Object? value) {
    if (value is MatchStatus) return value;
    if (value is! String) return null;
    final teks = value.trim().toLowerCase();
    for (final status in MatchStatus.values) {
      if (status.code.toLowerCase() == teks ||
          status.name.toLowerCase() == teks) {
        return status;
      }
    }
    return null;
  }
}

/// Satu pertandingan. Skor tidak disimpan; yang disimpan adalah daftar rally
/// ('A'/'B' berurutan) dan semua skor dihitung ulang oleh MatchEngine.
class Match {
  const Match({
    this.id,
    required this.type,
    required this.sideA,
    required this.sideB,
    this.sideANames = const [],
    this.sideBNames = const [],
    required this.firstServer,
    this.rallies = const [],
    this.status = MatchStatus.inProgress,
    this.winner,
    this.tournament,
    this.notes,
    required this.createdAt,
    this.finishedAt,
  });

  /// Membaca satu baris tabel `matches`.
  factory Match.fromMap(Map<String, Object?> map) => Match(
    id: parseId(map['id']),
    type: MatchType.tryParse(map['type']) ?? MatchType.singles,
    sideA: parsePlayerIds(map['side_a']),
    sideB: parsePlayerIds(map['side_b']),
    sideANames: parseNames(map['side_a_names']),
    sideBNames: parseNames(map['side_b_names']),
    firstServer: Side.tryParse(map['first_server']) ?? Side.a,
    rallies: parseRallies(map['rallies']),
    status: MatchStatus.tryParse(map['status']) ?? MatchStatus.inProgress,
    winner: Side.tryParse(map['winner']),
    tournament: _bersih(map['tournament'] as String?),
    notes: _bersih(map['notes'] as String?),
    createdAt: parseTimestamp(map['created_at']) ?? DateTime.now(),
    finishedAt: parseTimestamp(map['finished_at']),
  );

  /// Nama kolom tabel, dipakai juga oleh lapisan database.
  static const List<String> columns = [
    'id',
    'type',
    'side_a',
    'side_b',
    'side_a_names',
    'side_b_names',
    'first_server',
    'rallies',
    'status',
    'winner',
    'tournament',
    'notes',
    'created_at',
    'finished_at',
  ];

  final int? id;
  final MatchType type;

  /// Id pemain sisi A, urutannya adalah susunan awal (index 0 mulai di kanan).
  final List<int> sideA;
  final List<int> sideB;

  /// Salinan nama pemain saat pertandingan dibuat, urutannya sama dengan
  /// [sideA] dan [sideB]. Riwayat tetap utuh walau pemainnya dihapus.
  final List<String> sideANames;
  final List<String> sideBNames;

  /// Sisi yang servis pada rally pertama game 1.
  final Side firstServer;

  /// Riwayat rally, satu huruf per rally: 'A' atau 'B' sebagai pemenang rally.
  final List<String> rallies;
  final MatchStatus status;
  final Side? winner;
  final String? tournament;
  final String? notes;
  final DateTime createdAt;
  final DateTime? finishedAt;

  bool get isFinished => status == MatchStatus.finished;

  /// Id pemain pada satu sisi.
  List<int> playersOf(Side side) => side == Side.a ? sideA : sideB;

  /// Salinan nama pemain pada satu sisi.
  List<String> namesOf(Side side) => side == Side.a ? sideANames : sideBNames;

  /// Nama satu pemain, atau null bila salinan namanya tidak ada.
  String? nameOf(Side side, int playerIndex) {
    final names = namesOf(side);
    if (playerIndex < 0 || playerIndex >= names.length) return null;
    return names[playerIndex];
  }

  /// Baris tabel `matches`. Kolom `id` hanya ikut bila sudah ada nilainya,
  /// supaya `insert` membiarkan sqflite yang membuat id.
  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'type': type.name,
    'side_a': encodePlayerIds(sideA),
    'side_b': encodePlayerIds(sideB),
    'side_a_names': encodeNames(sideANames),
    'side_b_names': encodeNames(sideBNames),
    'first_server': firstServer.code,
    'rallies': encodeRallies(rallies),
    'status': status.code,
    'winner': winner?.code,
    'tournament': tournament,
    'notes': notes,
    'created_at': encodeTimestamp(createdAt),
    'finished_at': encodeTimestamp(finishedAt),
  };

  Match copyWith({
    Object? id = _unset,
    MatchType? type,
    List<int>? sideA,
    List<int>? sideB,
    List<String>? sideANames,
    List<String>? sideBNames,
    Side? firstServer,
    List<String>? rallies,
    MatchStatus? status,
    Object? winner = _unset,
    Object? tournament = _unset,
    Object? notes = _unset,
    DateTime? createdAt,
    Object? finishedAt = _unset,
  }) => Match(
    id: id == _unset ? this.id : id as int?,
    type: type ?? this.type,
    sideA: sideA ?? this.sideA,
    sideB: sideB ?? this.sideB,
    sideANames: sideANames ?? this.sideANames,
    sideBNames: sideBNames ?? this.sideBNames,
    firstServer: firstServer ?? this.firstServer,
    rallies: rallies ?? this.rallies,
    status: status ?? this.status,
    winner: winner == _unset ? this.winner : winner as Side?,
    tournament: tournament == _unset ? this.tournament : tournament as String?,
    notes: notes == _unset ? this.notes : notes as String?,
    createdAt: createdAt ?? this.createdAt,
    finishedAt: finishedAt == _unset
        ? this.finishedAt
        : finishedAt as DateTime?,
  );

  @override
  String toString() =>
      'Match(id: $id, ${type.name}, rally: ${rallies.length}, '
      '${status.name}, winner: ${winner?.code})';
}

String? _bersih(String? teks) {
  final hasil = teks?.trim();
  return (hasil == null || hasil.isEmpty) ? null : hasil;
}
