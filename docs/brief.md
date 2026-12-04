# Brief: Papan Skor Bulutangkis (UAS Pemrograman Mobile)

Pemilik: I Putu Gde Meindra Guna, NIM 2401020032, kelas TI PAGI1 (Jumat).
Dosen: Ida Bagus Kresna Sudiatmika, S.Kom., M.T. Mata kuliah IF23P1903.
Koordinator: Fairy (otak 1). Arsitektur dan review kode: Youkai (otak 2).
Folder proyek: `C:\Users\Panzer\OpenBot\Shared\uas-badminton\`
Aplikasi Flutter: `app\` (dibuat Fairy dengan `flutter create`). Target: Android (APK release dipasang di HP Master).

## Ide aplikasi (dari soal)
Aplikasi untuk wasit atau penonton mencatat skor pertandingan bulutangkis.

Fitur wajib:
1. Data pemain.
2. Mulai pertandingan tunggal atau ganda.
3. Tambah poin per rally dan tombol batal poin terakhir.
4. Skor game dan pemenang pertandingan.
5. Riwayat pertandingan.

Aturan bisnis:
- Sistem rally point. Game dimenangkan oleh yang lebih dulu mencapai 21 poin dengan selisih minimal 2.
- Jika skor 29-29, poin ke-30 memenangkan game.
- Pertandingan memakai best of 3 game.
- Pemenang rally melakukan servis berikutnya.
- Servis dari kanan jika skor server genap, dari kiri jika ganjil.

Contoh uji (WAJIB jadi unit test):
- 21-19: game selesai. 21-20: belum selesai. 22-20: selesai. 30-29: selesai.
- Skor server 7: servis dari kiri.
- Skor game 1-1: game ketiga dimainkan.

Bonus (dikerjakan): statistik poin beruntun terpanjang.

## Syarat teknis dari dosen (semua wajib)
1. Flutter stable terbaru, Dart 3.
2. Minimal 4 layar yang terhubung dengan navigasi. Kita pakai `go_router`.
3. Kelas model untuk data utama dengan `fromMap` dan `toMap`.
4. Data tersimpan di perangkat. Kita pakai `sqflite`. Data tetap ada setelah app ditutup.
5. CRUD entitas utama: pemain (tambah, lihat, ubah, hapus) dan pertandingan (buat, lihat, ubah catatan/nama turnamen, hapus).
6. Setiap form punya validasi dan pesan error yang jelas.
7. State management: Riverpod (`flutter_riverpod`).
8. Logika dipisah dari tampilan. Folder minimal: `lib/models`, `lib/services`, `lib/screens`, `lib/widgets` (boleh tambah `lib/data` untuk database, `lib/providers`, `lib/router`, `lib/theme`).
9. Aturan bisnis ditulis sebagai kelas Dart biasa tanpa widget, diuji minimal 5 unit test di `test/`. Semua contoh uji di atas wajib ada.
10. Tampilan untuk data kosong, sedang memuat, dan error.
11. `flutter analyze` tanpa error (targetnya juga tanpa warning).

Yang dikumpulkan: repo GitHub, README.md (nama, NIM, judul, cara menjalankan, minimal 4 screenshot), APK release, video demo 3 sampai 5 menit.

Saat demo, dosen akan minta mengubah satu aturan kecil saat itu juga (misalnya target poin 21 jadi 15) lalu menjalankan ulang unit test. Jadi SEMUA angka aturan harus ada di SATU tempat: `lib/services/badminton_rules.dart` (kelas `BadmintonRules` dengan konstanta `pointsToWin = 21`, `minLead = 2`, `maxPoints = 30`, `gamesToWin = 2`). Mesin skor membaca dari sana, tidak ada angka 21/30 tertulis di tempat lain.

## Keputusan desain domain
- Skor disimpan sebagai daftar rally (`'A'` atau `'B'` per rally, berurutan). Skor game, skor pertandingan, server, dan sisi servis selalu DIHITUNG ULANG dari daftar rally. Batal poin terakhir = hapus rally terakhir. Ini membuat undo selalu benar, termasuk undo yang melewati batas game.
- Rally pertama game 1: server ditentukan saat memulai pertandingan (pilih sisi yang servis duluan). Game berikutnya: pemenang game sebelumnya servis duluan.
- Ganda: tampilkan juga NAMA pemain yang servis dan penerima, mengikuti aturan BWF (pemain pindah kotak servis hanya ketika timnya menang rally saat sedang servis). Pada awal tiap game posisi pemain kembali ke susunan awal yang dipilih saat setup: pemain pertama di kotak kanan.
- Setelah pertandingan selesai, rally tidak bisa ditambah lagi, tetapi poin terakhir tetap boleh dibatalkan (pertandingan kembali berjalan).
- Statistik bonus: poin beruntun terpanjang per sisi (dalam satu pertandingan dan per game).

## Bahasa dan gaya
- Seluruh teks UI dalam Bahasa Indonesia yang natural dan singkat.
- JANGAN terlihat seperti "AI slop": tidak ada emoji di UI, tidak ada gradien ungu-biru generik, tidak ada kartu glassmorphism berlebihan, tidak ada teks marketing kosong ("Rasakan pengalaman terbaik..."). Rasanya seperti papan skor arena olahraga sungguhan: angka besar, kontras tinggi, rapi, fungsional.
