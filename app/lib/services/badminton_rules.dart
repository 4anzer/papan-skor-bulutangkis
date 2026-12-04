/// SATU-SATUNYA tempat angka aturan bulutangkis.
///
/// Mesin skor, statistik, dan tampilan harus membaca dari sini; tidak boleh ada
/// angka 21, 2, 30, atau 3 yang ditulis ulang di berkas lain. Untuk mengubah
/// aturan saat demo (misalnya target poin 21 menjadi 15), ubah nilai
/// [defaultPointsToWin] di bawah lalu jalankan `dart test` / `flutter test`.
class BadmintonRules {
  const BadmintonRules({
    this.pointsToWin = defaultPointsToWin,
    this.minLead = defaultMinLead,
    this.maxPoints = defaultMaxPoints,
    this.gamesToWin = defaultGamesToWin,
  }) : assert(pointsToWin > 0, 'pointsToWin harus lebih dari 0'),
       assert(minLead >= 1, 'minLead minimal 1'),
       assert(
         maxPoints >= pointsToWin,
         'maxPoints tidak boleh lebih kecil dari pointsToWin',
       ),
       assert(gamesToWin >= 1, 'gamesToWin minimal 1');

  /// Poin pertama yang harus dicapai untuk menang game.
  static const int defaultPointsToWin = 21;

  /// Selisih minimal untuk menang game sebelum batas atas tercapai.
  static const int defaultMinLead = 2;

  /// Batas atas poin: pada [defaultMaxPoints] game langsung selesai
  /// walau selisihnya hanya 1 (29-29, poin ke-30 menentukan).
  static const int defaultMaxPoints = 30;

  /// Jumlah game yang harus dimenangkan (2 dari 3 game).
  static const int defaultGamesToWin = 2;

  /// Aturan standar BWF, dipakai sebagai nilai bawaan di seluruh paket.
  static const BadmintonRules standard = BadmintonRules();

  final int pointsToWin;
  final int minLead;
  final int maxPoints;
  final int gamesToWin;

  /// Jumlah game maksimum dalam satu pertandingan (best of 3 -> 3).
  int get maxGames => gamesToWin * 2 - 1;

  BadmintonRules copyWith({
    int? pointsToWin,
    int? minLead,
    int? maxPoints,
    int? gamesToWin,
  }) => BadmintonRules(
    pointsToWin: pointsToWin ?? this.pointsToWin,
    minLead: minLead ?? this.minLead,
    maxPoints: maxPoints ?? this.maxPoints,
    gamesToWin: gamesToWin ?? this.gamesToWin,
  );

  @override
  bool operator ==(Object other) =>
      other is BadmintonRules &&
      other.pointsToWin == pointsToWin &&
      other.minLead == minLead &&
      other.maxPoints == maxPoints &&
      other.gamesToWin == gamesToWin;

  @override
  int get hashCode => Object.hash(pointsToWin, minLead, maxPoints, gamesToWin);

  @override
  String toString() =>
      'BadmintonRules(pointsToWin: $pointsToWin, '
      'minLead: $minLead, maxPoints: $maxPoints, gamesToWin: $gamesToWin)';
}
