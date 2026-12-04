# Keputusan desain `badminton_core`

Catatan untuk hal yang tidak dijelaskan eksplisit di brief. Semua bisa diubah,
tetapi kalau diubah, ubah juga test yang menguncinya.

## Aturan dan angka

1. **Semua angka aturan hanya di `lib/services/badminton_rules.dart`.** Nilai
   bawaan ada di konstanta statis `defaultPointsToWin`, `defaultMinLead`,
   `defaultMaxPoints`, `defaultGamesToWin`, dipakai sebagai default konstruktor
   `const BadmintonRules(...)`. Saat demo dosen, ubah satu angka di berkas itu
   lalu jalankan ulang test. `test/custom_rules_test.dart` membuktikan mesin
   skor benar-benar membaca dari sana (aturan 15 poin, best of 1, batas atas 21).
2. **Aturan dianggap tidak sah** bila `pointsToWin < 1`, `minLead < 1`,
   `maxPoints < pointsToWin`, atau `gamesToWin < 1`; dijaga dengan `assert`.
3. **`isDeciderNeeded`** berarti "kedua sisi sudah mengumpulkan
   `gamesToWin - 1` game", jadi best of 3 -> true saat 1-1.

## Mesin skor

4. **Satu-satunya sumber kebenaran adalah daftar rally.** Skor game, kedudukan
   game, server, kotak servis, dan pemenang selalu dihitung ulang, jadi undo
   yang melewati batas game otomatis benar.
5. **Rally setelah pertandingan selesai ditolak** dengan
   `MatchFinishedException` (pesan Bahasa Indonesia, siap dipakai di SnackBar).
   `undoLast` tetap boleh dipakai dan membuat pertandingan berjalan lagi:
   `status` kembali `inProgress`, `winner` dan `finishedAt` dikosongkan.
6. **`undoLast` pada pertandingan tanpa rally** melempar
   `NoRallyToUndoException`. Tampilan sebaiknya mematikan tombol lewat
   `MatchState.canUndo` supaya pengguna tidak pernah melihat galat ini.
7. **Baris database yang rusak tidak membuat app crash.** Bila daftar rally
   berisi lebih banyak rally daripada yang mungkin (misalnya hasil edit manual),
   kelebihannya dibuang dan jumlahnya dilaporkan di
   `MatchState.ignoredRallyCount`. Huruf selain A/B di kolom rally juga dibuang
   saat parsing.
8. **`MatchState.games` selalu berisi minimal satu game.** Selama pertandingan
   berjalan, elemen terakhir adalah game yang sedang dimainkan (bisa 0-0);
   setelah pertandingan selesai, daftar hanya berisi game yang sudah selesai dan
   `currentGame` bernilai null.
9. **Game berikutnya diservis pemenang game sebelumnya**, dari kotak kanan
   karena skornya 0.

## Ganda (BWF)

10. **Urutan id pemain adalah susunan awal.** `sideA[0]` adalah pemain yang
    mulai di kotak kanan pada setiap awal game.
11. **Pemain bertukar kotak hanya bila timnya menang rally saat sedang servis.**
    Sisi penerima tidak pernah bertukar. Awal setiap game, kedua sisi kembali ke
    susunan awal.
12. **Penerima adalah pemain lawan di kotak dengan nama yang sama** (kanan
    melawan kanan), karena kotak servis saling diagonal di lapangan.
13. **Tunggal**: `serverPlayerIndex` dan `receiverPlayerIndex` selalu 0, supaya
    tampilan bisa memakai jalur kode yang sama untuk tunggal dan ganda.

## Statistik beruntun

14. **`StreakStats.overall` dihitung dari seluruh daftar rally**, jadi poin
    beruntun boleh melewati batas game. Angka per game tersedia di `perGame`
    yang urutannya sama dengan `MatchState.games`.

## Penyimpanan (sqflite)

15. Kolom memakai `snake_case`: `created_at`, `finished_at`, `side_a`, `side_b`,
    `first_server`. Daftar nama kolom ada di `Player.columns` dan
    `Match.columns`.
16. **Enum disimpan sebagai teks** mengikuti kontrak database Kairo: `type` ->
    `'singles'`/`'doubles'`, `status` -> `'in_progress'`/`'finished'`
    (`MatchStatus.code`), `first_server` dan `winner` -> `'A'`/`'B'`.
    `MatchStatus.tryParse` masih menerima bentuk lama `'inProgress'`.
17. **Daftar disimpan sebagai teks**: id pemain `'1,2'` (tunggal `'10'`),
    rally `'ABBA'`, pertandingan tanpa rally `''`.
18. **Tanggal disimpan sebagai teks ISO-8601 UTC** (`2026-12-04T02:30:00.000Z`)
    supaya `ORDER BY created_at` benar; `fromMap` mengembalikannya ke waktu
    lokal. Angka milidetik epoch juga masih bisa dibaca.
19. **`fromMap` bersifat memaafkan**: nilai kosong jadi null, teks dipangkas,
    nilai enum yang tidak dikenal memakai nilai bawaan yang aman
    (`singles`, `inProgress`, server `A`). Validasi masukan pengguna adalah
    tugas form, bukan model.
20. **`toMap()` tidak menyertakan kolom `id` selama `id` masih null**, jadi
    `insert` dibiarkan membuat id sendiri; setelah data punya id, kolomnya ikut
    sehingga map yang sama bisa dipakai untuk `update`. `fromMap` tetap jalan
    walau kunci `id` tidak ada.

## Saat dipindah ke app Flutter

21. Isi `lib/` dipindah apa adanya; di dalam `lib/` semua import relatif, tidak
    ada import Flutter di `models/` maupun `services/`.
22. Berkas test memakai satu import `package:badminton_core/badminton_core.dart`.
    Setelah dipindah, cukup ganti teks itu dengan nama paket app, misalnya
    `package:uas_badminton/badminton_core.dart` (barrel `lib/badminton_core.dart`
    ikut dipindah), atau ganti ke import per berkas bila barrel tidak dipakai.
23. `analysis_options.yaml` di sini memakai `package:lints/recommended.yaml`;
    app Flutter sebaiknya tetap memakai `flutter_lints`. Kode ini bersih di
    kedua set lint (`strict-casts` dan `strict-raw-types` sudah dinyalakan).
