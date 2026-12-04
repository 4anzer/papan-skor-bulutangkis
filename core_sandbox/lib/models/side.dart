/// Sisi lapangan. Disimpan ke database sebagai 'A' atau 'B'.
enum Side {
  a('A'),
  b('B');

  const Side(this.code);

  /// Huruf yang dipakai di kolom database dan di daftar rally.
  final String code;

  /// Sisi lawan.
  Side get opponent => this == Side.a ? Side.b : Side.a;

  /// Mengubah 'A'/'B' (huruf besar atau kecil) menjadi [Side].
  /// Mengembalikan null bila teks tidak dikenal.
  static Side? tryParse(Object? value) {
    if (value is Side) return value;
    if (value is! String) return null;
    switch (value.trim().toUpperCase()) {
      case 'A':
        return Side.a;
      case 'B':
        return Side.b;
      default:
        return null;
    }
  }

  /// Seperti [tryParse], tetapi melempar [FormatException] bila tidak dikenal.
  static Side parse(Object? value) {
    final hasil = tryParse(value);
    if (hasil == null) {
      throw FormatException('Sisi harus "A" atau "B"', value);
    }
    return hasil;
  }
}
