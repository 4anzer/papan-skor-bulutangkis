# Keputusan logika tambahan (banner, salinan nama, validator, format)

Lanjutan dari `core_sandbox/DECISIONS.md`, untuk hal yang tidak dijelaskan
eksplisit di DESIGN.md. Semua terkunci oleh unit test di `test/core/`.

## Banner poin penentu

1. `wouldWinGame(side)` memakai skor game berjalan plus satu poin untuk `side`,
   lalu bertanya ke `gameWinner` dengan `BadmintonRules` yang sama. Tidak ada
   angka 20, 21, atau 29 di kode banner.
2. `wouldWinMatch(side)` = `wouldWinGame(side)` dan game yang dimenangkan sisi
   itu plus satu sudah mencapai `rules.gamesToWin`.
3. Prioritas banner: pertandingan dulu, baru game. Jadi saat satu sisi poin
   penentu pertandingan dan sisi lain hanya poin penentu game (misalnya
   kedudukan 1-0 dengan skor 29-29), banner menampilkan **satu sisi** dengan
   teks pertandingan, bukan "kedua sisi".
4. Pertandingan yang sudah selesai tidak punya banner (`banner` null), dan
   `wouldWinGame` selalu false karena tidak ada game berjalan.
5. `PointBanner` memakai `kind` (gamePoint / matchPoint) plus `side` yang null
   berarti kedua sisi, supaya widget bisa memetakannya ke empat teks microcopy
   dengan satu `switch`.

## Salinan nama pemain

6. `sideANames` / `sideBNames` disimpan dengan pemisah `|`, bukan koma, karena
   nama boleh berisi koma. Pemisah yang terbawa di dalam nama diganti spasi
   saat menulis.
7. Kolomnya `TEXT NOT NULL`, jadi daftar kosong ditulis sebagai `''`, bukan
   null.
8. Nama bisa ada walau id pemainnya sudah hilang (pemain dihapus), dan
   sebaliknya. `Match.nameOf(side, index)` mengembalikan null kalau salinan
   namanya tidak ada, supaya layar bisa memakai cadangan sendiri.

## Validator

9. Urutan pesan nama pemain: kosong, lalu angka, lalu karakter, lalu terlalu
    pendek, lalu terlalu panjang. Angka diperiksa lebih dulu supaya "A1" dapat
    pesan angka, bukan pesan "minimal 2 karakter".
10. Klub tidak punya pesan angka di tabel microcopy, jadi angka di klub memakai
    `errClubChar`.
11. "Spasi tunggal" ditegakkan dengan menolak spasi ganda; pesannya
    `errNameChar` / `errClubChar`.
12. Huruf yang diterima adalah huruf Latin termasuk beraksen
    (`A-Z a-z À-Ö Ø-ö ø-ÿ Ā-ɏ`), ditambah tanda hubung, apostrof lurus dan
    miring, serta titik. Huruf non-Latin ditolak sebagai karakter.
13. `validateNotes` menolak karakter kontrol, tetapi **mengizinkan baris baru**.
    Pesannya `FormMessages.errNoteChar` — satu-satunya teks yang belum ada di
    tabel microcopy DESIGN.md, jadi perlu persetujuan Luma. Alternatifnya:
    bersihkan karakter kontrol tanpa pesan error.
14. `validateMatchSetup` memeriksa berurutan: sisi A, sisi B, pemain dobel,
    lalu servis. Slot yang belum terisi dikirim sebagai null, jadi
    `[10, null]` pada ganda tetap kurang satu pemain.
15. `FormLimits` menyimpan batas 2 / 40 / 60 / 200 supaya layar memakai angka
    yang sama dengan validator (`maxLength` di `AppField`).

## Format

16. Durasi dibulatkan ke bawah lewat `Duration.inMinutes`. Tepat 60 menit
    menjadi "1 jam 0 mnt" mengikuti templat `durHour`, bukan "1 jam".
17. Durasi negatif (jam perangkat berubah) dianggap nol, jadi tampil
    "kurang dari 1 mnt", bukan angka minus.
18. `matchDuration` memakai `createdAt` sebagai awal dan `finishedAt` sebagai
    akhir; pertandingan berjalan memakai waktu sekarang, dan `now` bisa
    disuntikkan di test.
19. Pemisah skor adalah tanda pisah en `–` (U+2013) lewat `formatScore`, dan
    pemisah meta adalah titik tengah `·` (U+00B7) lewat `middleDot`.
20. Jam 24 ditulis dua digit dengan titik: `09.05`, `19.40`.
