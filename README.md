# Skor Kok

Skor Kok adalah aplikasi Android untuk mencatat skor pertandingan bulutangkis tunggal dan ganda. Pertandingan yang belum selesai bisa dilanjutkan setelah aplikasi ditutup. Hasil pertandingan dan data pemain disimpan di perangkat.

| Identitas | Keterangan |
| --- | --- |
| Nama | I Putu Gde Meindra Guna |
| NIM | 2401020032 |
| Kelas | TI PAGI1 (Jumat) |
| Tugas | UAS Pemrograman Mobile — Papan Skor Bulutangkis |

## Cara memakai aplikasi

1. Buka **Pemain**, lalu tambahkan minimal dua pemain untuk tunggal atau empat pemain untuk ganda.
2. Dari **Beranda**, pilih **Pertandingan baru**. Pilih jenis pertandingan, susunan pemain, dan sisi yang servis pertama.
3. Tekan tombol poin pada sisi yang menang reli. Papan skor menampilkan sisi dan kotak servis berikutnya. Gunakan **Batal poin** untuk membatalkan poin terakhir.
4. Buka **Riwayat** untuk melihat hasil, skor tiap gim, dan rekor poin beruntun. Nama turnamen dan catatan pertandingan bisa diubah dari detail pertandingan.

## Menjalankan dari kode sumber

Siapkan Flutter stable 3.50.1 dengan Dart 3.14, Android SDK, dan perangkat atau emulator Android. Gunakan `flutter doctor` untuk memeriksa konfigurasi.

```sh
cd app
flutter pub get
flutter devices
flutter run
```

Jalankan analisis dan pengujian dari folder yang sama.

```sh
flutter analyze
flutter test
```

Untuk membuat APK dalam mode rilis, jalankan `flutter build apk --release`. Flutter menaruh hasilnya di `app/build/app/outputs/flutter-apk/app-release.apk` dari akar repo.

## Aturan pertandingan

Satu gim dimainkan sampai 21 poin dengan selisih minimal dua. Pada skor 29–29, sisi yang meraih poin ke-30 menang. Pertandingan dimenangkan oleh sisi yang lebih dulu mendapat dua kemenangan gim. Pemenang reli melakukan servis berikutnya, dari kanan jika skornya genap dan dari kiri jika ganjil.

Nilai aturan ada di [`badminton_rules.dart`](app/lib/services/badminton_rules.dart). Untuk memeriksa skenario dengan target 15 poin, jalankan `flutter test test/core/custom_rules_test.dart` dari folder `app`. Tes aturan standar menguji contoh skor dalam soal UAS.

## Struktur proyek

- `app/lib/models` dan `app/lib/services` berisi model data dan logika perhitungan skor.
- `app/lib/data` dan `app/lib/providers` menangani penyimpanan SQLite dan status aplikasi.
- `app/lib/screens` dan `app/lib/widgets` berisi tampilan Flutter.
- `app/test` berisi pengujian aturan, penyimpanan, dan alur layar.
- `design` berisi rancangan tampilan. `core_sandbox` menyimpan prototipe awal mesin skor. Implementasi yang dipakai aplikasi ada di `app`.
