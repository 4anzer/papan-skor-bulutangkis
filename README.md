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

## Tangkapan layar

Tangkapan layar diambil pada emulator Android 11. APK rilis dari revisi kode aplikasi yang sama juga dipasang dan diuji di emulator tersebut.

| Layar | Keterangan |
| --- | --- |
| <img src="app/docs/screenshots/01-beranda.png" width="260"> | **Beranda.** Menampilkan pertandingan terakhir dan tombol untuk memulai pertandingan baru. |
| <img src="app/docs/screenshots/02-daftar-pemain.png" width="260"> | **Daftar pemain.** Pemain bisa ditambah, diubah, atau dihapus dari menu tiap baris. |
| <img src="app/docs/screenshots/04-pengaturan-pertandingan.png" width="260"> | **Pertandingan baru.** Pilih tunggal atau ganda, susunan pemain, dan sisi yang servis pertama. |
| <img src="app/docs/screenshots/05-papan-tunggal.png" width="260"> | **Papan skor tunggal.** Ketuk sisi yang menang reli; skor, sisi servis, dan kotak servis ikut berubah. |
| <img src="app/docs/screenshots/12-papan-ganda.png" width="260"> | **Papan skor ganda.** Nama kedua pemain tampil dan urutan servis mengikuti aturan ganda. |
| <img src="app/docs/screenshots/06-papan-lanskap.png" width="260"> | **Mode lanskap.** Papan skor berputar tanpa kehilangan poin, dengan panel servis dan penerima. |
| <img src="app/docs/screenshots/07-game-selesai-lanskap.png" width="260"> | **Gim selesai.** Ringkasan skor gim dan pilihan lanjut ke gim berikutnya atau batalkan poin terakhir. |
| <img src="app/docs/screenshots/09-hasil.png" width="260"> | **Hasil pertandingan.** Skor tiap gim, poin beruntun terpanjang, dan jalannya reli. |
| <img src="app/docs/screenshots/14-riwayat.png" width="260"> | **Riwayat.** Pertandingan berjalan dan selesai, bisa disaring tunggal atau ganda. |
| <img src="app/docs/screenshots/13-pemain-aktif-ditolak.png" width="260"> | **Penjagaan data.** Pemain yang sedang bertanding tidak bisa dihapus sampai pertandingannya selesai. |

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
- `design` berisi rancangan tampilan dan mockup layar.
- `docs/brief.md` berisi rangkuman soal UAS dan keputusan rancangan.
