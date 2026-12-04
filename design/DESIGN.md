# Skor Kok — spesifikasi desain

Untuk Kairo. Terjemahkan ke Flutter Material 3, `ThemeData`, tanpa menambah gaya di luar token ini. Widget papan skor menampilkan state. Widget tidak memutuskan aturan main dan tidak menulis angka 21, 30, atau 2.

Aturan pertandingan tetap di `lib/services/badminton_rules.dart` seperti di brief. Dokumen ini hanya mengatur tampilan.

Nama di HP: **Skor Kok**. Satu string, di `android:label` dan judul beranda.

## Arah visual

Papan skor arena: gelap, rata, angka besar, kontras tinggi. Bukan ilustrasi, bukan kartu kaca, bukan gradien.

Yang dipakai:

- Dasar hampir hitam dengan sedikit hijau lapangan (`#0C1210`).
- Angka skor Barlow Condensed, tebal, angka tabular.
- Teks UI Manrope.
- Dua warna sisi yang tetap posisinya: amber untuk Sisi A, cyan untuk Sisi B.
- Tombol aksi utama warna kapur (`#E7F2EC`) dengan teks gelap. Bukan warna sisi, supaya tombol tidak terbaca sebagai tim.

Yang tidak dipakai:

- Emoji.
- Gradien ungu-biru, atau `ColorScheme.fromSeed` (paletnya mudah tersisa ungu).
- Glassmorphism, blur, bayangan bertumpuk.
- Ilustrasi keadaan kosong.
- Kalimat pemasaran.
- Sudut pil di semua kontrol. Radius terbesar untuk kontrol biasa adalah 12. Dialog 16.
- Merah lawan hijau sebagai pembeda tim.

Tema gelap adalah acuan. Tema terang ikut pengaturan sistem (`ThemeMode.system`). Tidak ada layar pengaturan.

## Ikon

Berkas: `design/icon.svg`.

Kok geometris. Bulu kapur `#E7F2EC`, gabus amber `#F0B429`, latar `#0C1210`. Tanpa angka, supaya konstanta aturan tidak tersalin dari ikon.

- Latar full-bleed. Mask adaptive icon yang membulatkan sudut. Jangan dibulatkan lagi di dalam SVG.
- Gambar inti di tengah. Jangan ditambah teks.
- Jendela peluncuran Android `#0C1210`, supaya tidak kedip putih.
- Ikon bertema Android 13 tidak wajib.

## Token warna

Cuci sisi (`wash`) sudah dicampur solid. Jangan pakai opacity di atas latar, hasilnya beda kalau latar berubah.

### Gelap (utama)

| Token | Hex | Pemakaian |
| --- | --- | --- |
| bg | `#0C1210` | Scaffold, papan skor |
| surface | `#141C18` | Kartu, nav |
| surface-2 | `#1C2620` | Isian form, cari |
| surface-3 | `#1E2923` | Dialog |
| line | `#314039` | Garis, outline |
| text | `#F2F5F3` | Teks utama |
| text-muted | `#A9BBB3` | Meta, klub |
| text-dim | `#7E948A` | Nav nonaktif, petunjuk |
| side-a | `#F0B429` | Angka dan tepi Sisi A |
| side-a-ink | `#1A1406` | Teks di atas amber penuh |
| side-a-wash | `#2A2B1A` | Bidang Sisi A |
| side-a-banner | `#3A2E10` | Banner poin penentu Sisi A |
| side-b | `#3EC6E0` | Angka dan tepi Sisi B |
| side-b-ink | `#041418` | Teks di atas cyan penuh |
| side-b-wash | `#182D2C` | Bidang Sisi B |
| side-b-banner | `#0E3038` | Banner poin penentu Sisi B |
| live | `#3DDC97` | Kata "Berlangsung" saja |
| danger | `#FF8A78` | Error, hapus |
| danger-ink | `#2B0B06` | Teks di atas danger penuh |
| chalk | `#E7F2EC` | Tombol utama, ikon aktif |
| chalk-ink | `#121816` | Teks di atas tombol utama |
| scrim | `#000000` 62% | Di belakang dialog |

`surfaceTint` transparan. Jangan biarkan Material meniru primary ke kartu.

### Terang

| Token | Hex | Pemakaian |
| --- | --- | --- |
| bg | `#F4F6F3` | Scaffold |
| surface | `#FFFFFF` | Kartu |
| surface-2 | `#E7EEEA` | Isian |
| line | `#D5DED8` | Garis |
| text | `#121816` | Teks utama |
| text-muted | `#54665E` | Meta |
| side-a | `#8A5A00` | Angka Sisi A |
| side-a-wash | `#FBF3DE` | Bidang Sisi A |
| side-b | `#0C6E82` | Angka Sisi B |
| side-b-wash | `#E6F5F8` | Bidang Sisi B |
| live | `#067647` | Kata "Berlangsung" |
| danger | `#9A3412` | Error. Jangan pakai `#FF8A78` di atas latar terang |
| chalk | `#121816` | Tombol utama |
| chalk-ink | `#F2F5F3` | Teks tombol |

### Kontras yang sudah dihitung

Syarat: teks biasa minimal 4.5:1, angka skor besar minimal 3:1. Semua pasangan di bawah lolos.

| Pasangan | Rasio |
| --- | --- |
| `#F2F5F3` di `#0C1210` | 17.24 |
| `#F2F5F3` di `#141C18` | 15.82 |
| `#A9BBB3` di `#141C18` | 8.64 |
| `#7E948A` di `#141C18` | 5.37 |
| `#F0B429` di `#141C18` | 9.32 |
| `#F0B429` di `#1A1406` | 9.83 |
| `#F0B429` di `#3A2E10` | 7.14 |
| `#3EC6E0` di `#141C18` | 8.57 |
| `#3EC6E0` di `#041418` | 9.26 |
| `#3EC6E0` di `#0E3038` | 6.91 |
| `#FF8A78` di `#141C18` | 7.58 |
| `#E7F2EC` di `#121816` | 15.68 |
| `#3DDC97` di `#0C1210` | 10.71 |
| `#121816` di `#F4F6F3` | 16.54 |
| `#54665E` di `#F4F6F3` | 5.62 |
| `#8A5A00` di `#F4F6F3` | 5.45 |
| `#0C6E82` di `#F4F6F3` | 5.42 |
| `#9A3412` di `#FFFFFF` | 7.31 |
| `#067647` di `#F4F6F3` | 5.24 |
| `#FF8A78` di `#F4F6F3` | 2.11, jangan dipakai |

## Pembeda tim, bukan warna saja

Sisi A selalu di kiri (lanskap) atau di atas (potret). Sisi B selalu di kanan atau di bawah.

- Tepi 4px: amber untuk A, cyan untuk B.
- Penanda kecil: A kotak 8px sudut 1px, B lingkaran 8px.
- Label teks "Sisi A" dan "Sisi B" selalu ada di papan skor.
- Angka skor memakai warna sisi. Label kecil di bawah 18px tetap warna `text`, bukan warna sisi.
- Hijau "berlangsung" tidak boleh menjadi satu-satunya tanda. Selalu ada kata **Berlangsung**. Hijau dan amber bisa tertukar bagi pengguna buta warna merah-hijau.

## Tipografi

Unduh dari Google Fonts, simpan di `assets/fonts/`, sertakan berkas lisensi OFL. Jangan andalkan paket unduh saat runtime.

| Keluarga | Berkas | Berat |
| --- | --- | --- |
| BarlowCondensed | BarlowCondensed-Bold.ttf | 700 |
| Manrope | Manrope-Medium.ttf | 500 |
| Manrope | Manrope-SemiBold.ttf | 600 |
| Manrope | Manrope-Bold.ttf | 700 |

```yaml
fonts:
  - family: BarlowCondensed
    fonts:
      - asset: assets/fonts/BarlowCondensed-Bold.ttf
        weight: 700
  - family: Manrope
    fonts:
      - asset: assets/fonts/Manrope-Medium.ttf
        weight: 500
      - asset: assets/fonts/Manrope-SemiBold.ttf
        weight: 600
      - asset: assets/fonts/Manrope-Bold.ttf
        weight: 700
```

| Peran | Font | Ukuran | Berat | Tinggi baris |
| --- | --- | --- | --- | --- |
| Skor potret | BarlowCondensed | 112 | 700 | 0.85 |
| Skor lanskap | BarlowCondensed | 148 | 700 | 0.85 |
| Skor di kartu | BarlowCondensed | 40 | 700 | 0.9 |
| Skor akhir di dialog | BarlowCondensed | 28 | 700 | 1 |
| Judul layar | Manrope | 20 | 700 | 1.3 |
| Teks | Manrope | 16 | 500 | 1.35 |
| Sekunder | Manrope | 14 | 500 | 1.35 |
| Kicker | Manrope | 12 | 600 | 1.2, jarak huruf 0.8 |
| Tombol | Manrope | 16 | 600 | 1.2 |
| Error | Manrope | 13 | 600 | 1.35 |

Angka skor: `FontFeature.tabularFigures()`. Jangan taruh 112 di `displayLarge`, karena style itu dipakai widget lain. Buat style skor sendiri.

Kicker (Berlangsung, Sisi A, nama bagian) huruf kapital dengan jarak huruf. Kalimat biasa tidak dikapital semua.

## Jarak, radius, elevasi

Dasar 4.

| Token | px |
| --- | --- |
| space-1 | 4 |
| space-2 | 8 |
| space-3 | 12 |
| space-4 | 16 |
| space-5 | 24 |
| space-6 | 32 |

| Pemakaian | Radius |
| --- | --- |
| Chip, kotak servis | 6 |
| Tombol, kartu, isian, sheet pemain | 12 |
| Dialog selesai | 16 |
| Bidang ketuk papan skor | 0, full bleed |

| Tingkat | Tampilan |
| --- | --- |
| 0 | Papan skor. Tanpa bayangan |
| 1 | Kartu. Garis 1px `line`. Tanpa bayangan di tema gelap |
| 2 | Nav bawah. Garis atas 1px. Tinggi 64 |
| 3 | Dialog. `surface-3`, bayangan `0 12px 32px rgba(0,0,0,.45)` |

Target sentuh minimal 48x48. Jarak antara zona skor dan tombol Batal poin minimal 12.

## ThemeData

`useMaterial3: true`. `scaffoldBackgroundColor` = bg. `splashFactory` boleh `InkSparkle` dimatikan di papan skor (kilau mengganggu). `surfaceTint` transparan.

Warna aksi (`colorScheme.primary`) = chalk, bukan amber. Amber dan cyan hanya lewat ekstensi tema, misalnya `ScoreColors`, untuk sisi A dan B. Jangan memakai `colorScheme.tertiary` sebagai warna tim: widget bawaan bisa memakainya tanpa sengaja. Isi tertiary dengan `#A9BBB3`.

Tombol isi: tinggi minimal 48, radius 12, lebar penuh kalau menempel di bawah.

Isian: terisi `surface-2`, radius 12, padding horizontal 14, garis `line`. Fokus: garis chalk 1.5px. Error: garis danger, teks error 13/600. Label di atas bidang, bukan label mengambang.

Nav: `NavigationBar` boleh, indikator bawaan dibuat transparan, diganti garis 16x3 di atas ikon aktif. Tinggi 64. Ikon dan teks, bukan ikon saja.

Dialog: radius 16, latar `surface-3`.

Snack: mengambang, 2 detik, teks singkat dari tabel microcopy. Snack penolakan di papan skor (`snackSaveBusy`, `snackPointMissed`, `snackPointMissedUndo`) 3 detik, karena ada kalimat kedua. Snack baru menggantikan yang masih tampil.

Teks UI lewat `textTheme` dengan keluarga Manrope pada `headlineMedium` 20/700, `titleMedium` 16/600, `bodyLarge` 16/500, `bodyMedium` 14/500, `bodySmall` 13/600, `labelLarge` 16/600, `labelMedium` 12/600.

`SystemUiMode.edgeToEdge`. Ikon status bar terang di tema gelap, gelap di tema terang. Papan skor tidak menyembunyikan jam.

Kalau constructor `ColorScheme` menolak field, isi field wajib dengan hex di atas. Jangan ganti ke `fromSeed` lalu dibiarkan.

## Pola status

Urutan: gagal, lalu memuat, lalu isi, lalu kosong.

- Memuat: kerangka berbentuk konten, opak 40% sampai 80%, 900ms. Tanpa spinner di tengah sendirian. Jika pengguna mematikan animasi, kerangka diam. Pembaca layar: kalimat "Memuat …" dari tabel.
- Kosong: satu kalimat dan satu tombol. Tanpa gambar.
- Gagal: satu kalimat dan tombol Coba lagi. Jangan tampilkan teks exception.
- Cari tidak punya keadaan memuat. Saring di perangkat, langsung.

## Navigasi

`go_router`. Tiga cabang dengan nav bawah. Layar fokus tanpa nav.

| id | Jalur | Nav bawah |
| --- | --- | --- |
| home | `/` | ya |
| players | `/pemain` | ya |
| history | `/riwayat` | ya |
| player_form | `/pemain/baru`, `/pemain/:id` | tidak |
| match_setup | `/pertandingan/baru` | tidak |
| scoreboard | `/pertandingan/:id/skor` | tidak |
| match_detail | `/pertandingan/:id` | tidak |

```mermaid
flowchart TD
  home[home]
  players[players]
  history[history]
  form[player_form]
  setup[match_setup]
  board[scoreboard]
  detail[match_detail]
  home --> players
  home --> history
  home --> setup
  home --> board
  players --> form
  setup --> form
  setup --> board
  history --> detail
  board --> detail
  detail --> board
```

Kembali dari papan skor tidak menanyakan apa-apa. Poin sudah tersimpan. Kembali dari setup yang masih bersih langsung keluar. Kalau sudah ada isian, tanya dulu (teks di tabel, id `discardTitle`).

## Layar

Data contoh di mockup bukan isi database. Nama contoh: Made Arya Putra dan Putu Agus Wirawan (Sisi A), Ketut Dwi Santika dan Komang Yoga Pratama (Sisi B).

### home

Jalur `/`. Mockup: `design/screens/home.html`, keadaan ada pertandingan berjalan dan satu hasil terakhir.

Isi, dari atas:

1. Judul "Skor Kok".
2. Kartu pertandingan berjalan, kalau ada. Satu kartu per pertandingan, yang terbaru di atas. Kata Berlangsung, jenis, nama, skor game ini 40px, "Game 2 · kedudukan 1–0", tombol Lanjutkan. Garis kiri 3px warna `live`.
3. Bagian "Terakhir" hanya jika ada pertandingan selesai. Kartu ringkas: jenis, tanggal pendek, durasi, dua nama dengan penanda bentuk, deretan skor, "{nama} menang". Garis kiri 3px warna pemenang.
4. Tombol menempel "Pertandingan baru", di atas nav.

Navigasi: Lanjutkan ke scoreboard. Kartu terakhir ke match_detail. Pertandingan baru ke match_setup. Nav ke players dan history.

| Keadaan | Tampilan |
| --- | --- |
| Isi | Seperti mockup |
| Kosong | "Belum ada pertandingan." Tombol Pertandingan baru tetap ada. Bagian Terakhir disembunyikan |
| Hanya berlangsung | Tanpa judul Terakhir |
| Memuat | Kerangka satu kartu tinggi. Pembaca layar: Memuat pertandingan. |
| Gagal | "Pertandingan tidak bisa dimuat." dan Coba lagi |

Boleh lebih dari satu pertandingan berjalan. Jangan diblokir.

### players

Jalur `/pemain`. Mockup: `design/screens/players.html`.

App bar: judul Pemain, aksi teks "Tambah" di kanan (bukan ikon tanpa teks).

Cari: "Cari nama atau klub". Tampil hanya jika ada minimal satu pemain. Saring nama dan klub, tidak peka kapital, contains.

Baris minimal 64 tinggi: nama 16/600, klub 13 muted, atau "Tanpa klub". Tombol menu 48px, label pembaca layar "Menu {nama}".

Menu: Ubah, Hapus. Geser kanan membuka form ubah dan baris tidak ikut terhapus (`confirmDismiss` mengembalikan false setelah pindah layar). Geser kiri membuka dialog hapus yang sama. Geseran selesai tidak langsung menghapus.

Urutan nama A–Z, tidak peka kapital.

| Keadaan | Tampilan |
| --- | --- |
| Isi | Daftar |
| Kosong | "Belum ada pemain." Tombol Tambah pemain. Tanpa kolom cari |
| Cari kosong | "Tidak ada yang cocok." |
| Memuat | Empat kerangka baris. "Memuat pemain." |
| Gagal | "Pemain tidak bisa dimuat." dan Coba lagi |

Hapus: dialog `deletePlayerTitle`. Jika pemain ada di pertandingan yang masih berjalan, jangan hapus. Dialog `deleteBlockedTitle`, satu tombol Mengerti.

Nama di riwayat tidak boleh hilang. Simpan salinan nama pada pertandingan.

### player_form

Jalur `/pemain/baru` dan `/pemain/:id`. Mockup: `design/screens/player_form.html` (tambah, nama terlalu pendek, error sudah tampil).

Judul "Pemain baru" atau "Ubah pemain". Tombol kembali.

| Bidang | Aturan |
| --- | --- |
| Nama | Wajib. Setelah trim, 2–40 karakter. Huruf Latin termasuk beraksen, spasi tunggal, tanda hubung, apostrof, titik. Angka ditolak dengan pesan sendiri |
| Klub | Opsional. Kalau diisi, aturan yang sama, 2–40 |

Batasi panjang ketikan dengan `LengthLimitingTextInputFormatter` (40). Validator panjang tetap ada sebagai jaring. Pesan error menggantikan teks bantuan, jangan keduanya sekaligus.

Error tampil saat bidang ditinggal atau saat Simpan, mana yang lebih dulu. Layar yang baru dibuka dan masih kosong tidak langsung merah.

Mode ubah: di bawah, tombol teks "Hapus pemain", dialog yang sama dengan daftar.

Simpan yang lolos kembali ke layar sebelumnya. Snack "Tersimpan." Slot di setup yang membuka form ini terisi pemain yang baru dibuat.

Tidak ada keadaan kosong. Memuat mode ubah: kerangka dua bidang, "Memuat pemain." Gagal atau id tidak ada: "Pemain tidak bisa dimuat." dan Coba lagi.

### match_setup

Jalur `/pertandingan/baru`. Mockup: `design/screens/match_setup.html` (ganda, Sisi A sudah terisi, Sisi B belum, servis A terpilih).

Satu halaman yang bisa digulung, bukan wizard. Tombol "Mulai pertandingan" menempel di bawah.

1. Jenis: Tunggal atau Ganda. Segmen dua tombol. Bawaan Tunggal. Ganti jenis mengosongkan pemain yang tidak muat.
2. Sisi A lalu Sisi B.
   - Tunggal: satu slot "Pemain".
   - Ganda: "Kotak kanan" lalu "Kotak kiri". Bantuan satu baris: "Pada awal tiap game, pemain di kotak kanan berdiri di kanan."
3. Servis pertama. Dua tombol besar. Setelah nama ada: "{nama} servis duluan". Bantuan: "Pemenang rally melakukan servis berikutnya."
4. Turnamen, opsional, maksimal 60. Huruf, angka, spasi, tanda hubung. "Piala 2026" boleh.
5. Catatan, opsional, maksimal 200. Teks bebas tanpa karakter kontrol.

Slot kosong bertuliskan "Pilih pemain" dan membuka sheet, bukan layar baru.

Sheet pilih pemain, tinggi kira-kira 70%:

- Judul "Pilih pemain", cari "Cari pemain".
- Baris yang sudah dipakai di slot mana pun nonaktif, label "Sudah dipilih", tetap di urutan A–Z.
- Nol pemain: "Belum ada pemain." dan Tambah pemain.

| Validasi saat mulai | Pesan |
| --- | --- |
| Tunggal, Sisi A kosong | Pilih pemain sisi A. |
| Tunggal, Sisi B kosong | Pilih pemain sisi B. |
| Ganda, Sisi A belum dua | Pilih dua pemain untuk sisi A. |
| Ganda, Sisi B belum dua | Pilih dua pemain untuk sisi B. |
| Pemain dobel | Pemain ini sudah ada di pertandingan. |
| Servis belum dipilih | Pilih siapa yang servis duluan. |

Cek ganda juga di sheet, jangan hanya saat mulai. Mulai yang lolos membuka scoreboard pertandingan itu.

Memuat daftar pemain: kerangka di dalam sheet. Gagal: "Pemain tidak bisa dimuat." dan Coba lagi, di dalam sheet.

### scoreboard

Jalur `/pertandingan/:id/skor`. Ini layar utama wasit.

Mockup:

- `design/screens/scoreboard.html` potret 390x844. Ganda, game 2, 20–19, kedudukan 1–0, game lalu 21–16, servis A kotak kanan, banner poin penentu pertandingan.
- `design/screens/scoreboard_landscape.html` lanskap 844x390. Keadaan yang sama. Ukuran ini sengaja beda.
- `design/screens/scoreboard_end.html` overlay pertandingan selesai, skor sudah 21–19 dan 21–16.

Lanskap disarankan saat memimpin pertandingan (jempol kiri Sisi A, jempol kanan Sisi B). Jangan kunci orientasi. Potret tetap lengkap: A di atas, B di bawah.

Potret, dari atas:

1. Bar 56: kembali, "Ganda" atau "Tunggal", "Game 2", kedudukan game dalam Barlow (1–0) dengan warna sisi.
2. Skor game yang sudah selesai, sekunder: "Game 1 · 21–16". Kalau belum ada, baris ini tidak ada.
3. Banner, kalau mesin bilang ada. Tinggi minimal 36, satu baris, tanpa kedip.
4. Zona Sisi A, sisa ruang dibagi dua.
5. Selokan 72: tombol "Batal poin" 48x160, di tengah, di luar zona.
6. Zona Sisi B.

Lanskap: zona A kiri, kolom tengah 120 (kedudukan, skor game lalu, nama servis, kotak, Batal poin), zona B kanan. Angka 148.

Isi zona yang sedang servis: label sisi, nama (satu baris, elipsis), baris "Servis · {nama}" dan "Terima · {nama}", dua kotak Kanan dan Kiri (yang aktif terisi warna sisi, teks ink), angka. Zona lawan: angka, nama, label sisi. Ketuk di mana saja pada zona menambah poin, termasuk pada tulisan servis. Kotak kanan/kiri bukan tombol terpisah.

Tunggal tetap menampilkan Servis, Terima (lawannya), dan kotak kanan/kiri.

Banner, diputuskan di luar widget dari metode mesin (`wouldWinGame`, `wouldWinMatch`), bukan dari `if (skor == 20)`:

1. Kedua sisi menang pertandingan pada poin berikutnya: "Poin penentu pertandingan · kedua sisi".
2. Satu sisi menang pertandingan: "Poin penentu pertandingan · Sisi A" (atau B).
3. Kedua sisi menutup game saja: "Poin penentu game · kedua sisi".
4. Satu sisi menutup game: "Poin penentu game · Sisi A" (atau B).
5. Selain itu, tanpa banner.

Contoh, jangan disalin sebagai angka tetap: 20–19 hanya sisi 20. 20–20 tidak ada. 21–20 sisi 21 (poin berikutnya 22–20). 29–29 keduanya. Kedudukan game 1–0 dan 20–19 untuk yang unggul adalah poin penentu pertandingan, bukan sekadar game.

| Keadaan | Tampilan |
| --- | --- |
| Bermain | Zona aktif, seperti mockup |
| Belum ada poin | Batal poin nonaktif, teks bantuan "Belum ada poin" |
| Game selesai | Overlay. Zona di belakang tidak menerima sentuhan |
| Pertandingan selesai | Overlay lain. Zona mati sampai Batal poin |
| Memuat | Kerangka dua bidang. "Memuat pertandingan." |
| Gagal atau id tidak ada | "Pertandingan tidak ditemukan." dan Kembali |

Overlay game selesai:

- Kicker "Game {n} selesai"
- Skor game, Barlow 28, warna sisi, misalnya 21–16
- "{Sisi} unggul 1–0"
- Tombol utama Lanjut
- Tombol garis Batal poin

Overlay pertandingan selesai:

- Kicker "Pertandingan selesai"
- Tunggal: "{nama} menang". Ganda: "Sisi A menang" lalu nama "Made Arya · Putu Agus"
- Deretan skor game
- Tombol utama Lihat hasil, ke match_detail
- Tombol garis Batal poin. Poin terakhir batal, overlay tutup, pertandingan berjalan lagi

Scrim 62% menyerap sentuhan. Ketuk di luar kartu tidak menambah poin dan tidak menutup overlay. Tutup hanya lewat tombol.

Haptik:

| Peristiwa | HapticFeedback |
| --- | --- |
| Poin masuk | lightImpact |
| Banner poin penentu baru muncul | mediumImpact, sekali, bukan tiap rebuild |
| Game selesai | mediumImpact |
| Pertandingan selesai | heavyImpact |
| Batal poin | selectionClick |

Bidang yang diketuk memutih sedikit 120ms (wash lebih terang), lalu kembali. Tanpa pantulan. Jika animasi sistem mati, cukup ganti warna 80ms atau lewati.

Angka langsung berubah saat ketukan, sebelum simpan selesai. Angka tetap warna penuh. Jangan redupkan, jangan spinner, jangan tulisan di angka. Kedip 120ms sudah cukup sebagai tanda ketukan. Kalau simpan masih berjalan, garis tepi 4px sisi itu boleh menjadi kapur sampai simpan selesai, lalu kembali ke warna sisi. Tanpa kedip berulang.

Snack hanya bila tindakan ditolak, bukan tiap poin yang masuk.

- Undo atau kembali saat simpan masih jalan: `snackSaveBusy`. Tindakan itu belum jalan. Wasit mengulang sendiri.
- Poin ditekan saat hasil poin tadi belum pasti: `snackPointMissed`. Poin ini tidak masuk, bukan mengantri. Wasit menekan lagi hanya kalau poin itu sah, setelah hasil tadi tampil.
- Poin ditekan saat batal poin masih jalan: `snackPointMissedUndo`. Sama, poin tidak masuk. Wasit menekan lagi setelah batal selesai.

Dua snack poin sengaja terpisah. Kalimat pertama sama, supaya jelas poinnya tidak masuk. Kalimat kedua beda, supaya wasit tahu ia menunggu hasil gim atau menunggu batal.

Urutan pembaca layar potret: Kembali, jenis dan nomor game, kedudukan, skor game lalu, banner, zona A, Batal poin, zona B. Satu label per zona, teks visual di dalamnya tidak dibaca dua kali.

- Zona: "Sisi A, Made Arya dan Putu Agus, skor 20. Ketuk untuk tambah poin."
- Jika zona itu yang servis, tambahkan: "Servis Made Arya dari kotak kanan. Penerima Ketut Dwi."
- Batal: "Batal poin terakhir. Poin terakhir untuk Sisi A." Saat nonaktif: "Batal poin. Belum ada poin."

Nama servis pada mockup adalah contoh tampilan. Widget tidak menghitung rotasi ganda. Mesin yang mengirim `servingSide`, `serviceCourt` (kanan jika skor server genap, kiri jika ganjil), `serverName`, `receiverName`.

### match_detail

Jalur `/pertandingan/:id`. Mockup: `design/screens/match_detail.html` (tunggal selesai, tiga game).

Dari atas:

1. Kembali, judul "Hasil". Kalau masih berjalan, judul "Pertandingan" dan tombol Lanjutkan ke scoreboard di bawah pemenang.
2. Blok pemenang: penanda bentuk, "{nama} menang" atau "Sisi A menang", lalu "Tunggal · 2 Des 2026 · 41 mnt".
3. Daftar game: "Game 1" dan skor Barlow.
4. "Beruntun terpanjang": angka per sisi untuk satu pertandingan, lalu satu baris per game. Contoh mockup: pertandingan A 7 dan B 6. Game 1: A 5, B 4. Game 2: A 3, B 6. Game 3: A 7, B 2.
5. "Jalannya poin": per game, batang 6x16, jarak 2, radius 1, warna sisi. Bukan grafik garis. Pembaca layar satu kalimat per game, jangan membacakan tiap batang: "Game 1, 21 lawan 19, 40 reli."
6. Turnamen dan catatan, bisa diubah. Tombol "Simpan catatan". Snack "Catatan disimpan."
7. "Hapus pertandingan", dialog konfirmasi.

Durasi, dibulatkan ke bawah, zona waktu perangkat:

| Selisih | Teks |
| --- | --- |
| Di bawah 1 menit | kurang dari 1 mnt |
| Di bawah 1 jam | 41 mnt |
| 1 jam atau lebih | 1 jam 5 mnt |
| Masih berjalan | Berlangsung · 12 mnt |

Tanggal daftar: "2 Des". Tanggal detail: "2 Des 2026". Bulan: Jan Feb Mar Apr Mei Jun Jul Agu Sep Okt Nov Des. Jam 24 dengan titik, "19.40", hanya jika dipakai. Durasi cukup di kartu.

| Keadaan | Tampilan |
| --- | --- |
| Selesai | Seperti mockup |
| Berlangsung | Tombol Lanjutkan, tanpa kalimat menang |
| Memuat | Kerangka. "Memuat pertandingan." |
| Tidak ada | "Pertandingan tidak ditemukan." dan Kembali |

### history

Jalur `/riwayat`. Mockup: `design/screens/history.html`.

Judul Riwayat. Chip: Semua, Tunggal, Ganda. Semua terpilih bawaan. Chip aktif: isi chalk, teks gelap, radius 6.

Kartu: garis kiri 3px (warna pemenang, atau `live` jika berjalan), jenis, tanggal, durasi, nama dengan penanda, skor, kalimat menang atau kata Berlangsung. Ketuk ke match_detail.

Filter hanya tiga itu. Pertandingan berjalan ikut muncul di Semua dan di chip jenisnya, dengan label Berlangsung.

| Keadaan | Tampilan |
| --- | --- |
| Isi | Kartu |
| Kosong | "Belum ada riwayat." |
| Filter tunggal kosong | "Belum ada pertandingan tunggal." |
| Filter ganda kosong | "Belum ada pertandingan ganda." |
| Memuat | Tiga kerangka kartu. "Memuat riwayat." |
| Gagal | "Riwayat tidak bisa dimuat." dan Coba lagi |

## Microcopy

Satu berkas konstanta, misalnya `lib/ui/copy.dart`. Bukan gen-l10n. Teks di bawah dipakai apa adanya. `{…}` diganti data, jangan ditampilkan.

| id | Teks |
| --- | --- |
| appName | Skor Kok |
| navHome | Beranda |
| navPlayers | Pemain |
| navHistory | Riwayat |
| homeNew | Pertandingan baru |
| homeContinue | Lanjutkan |
| homeEmpty | Belum ada pertandingan. |
| homeLoad | Memuat pertandingan. |
| homeError | Pertandingan tidak bisa dimuat. |
| recent | Terakhir |
| live | Berlangsung |
| retry | Coba lagi |
| back | Kembali |
| cancel | Batal |
| save | Simpan |
| edit | Ubah |
| delete | Hapus |
| ok | Mengerti |
| snackSaved | Tersimpan. |
| playersTitle | Pemain |
| playersAdd | Tambah |
| playersAddFull | Tambah pemain |
| playersSearch | Cari nama atau klub |
| playersEmpty | Belum ada pemain. |
| playersNoHit | Tidak ada yang cocok. |
| noClub | Tanpa klub |
| playersLoad | Memuat pemain. |
| playersError | Pemain tidak bisa dimuat. |
| menuLabel | Menu {nama} |
| deletePlayerTitle | Hapus pemain? |
| deletePlayerBody | {nama} dihapus dari daftar. Namanya di pertandingan lama tetap ada. |
| deleteBlockedTitle | Pemain sedang bertanding |
| deleteBlockedBody | Selesaikan atau hapus pertandingan yang berjalan dulu. |
| formCreate | Pemain baru |
| formEdit | Ubah pemain |
| fieldName | Nama |
| hintName | Nama yang dipakai di lapangan |
| helpName | 2 sampai 40 karakter. |
| fieldClub | Klub |
| hintClub | Boleh dikosongkan |
| deletePlayer | Hapus pemain |
| errNameEmpty | Isi nama pemain. |
| errNameShort | Nama minimal 2 karakter. |
| errNameLong | Nama maksimal 40 karakter. |
| errNameDigit | Nama tidak boleh berisi angka. |
| errNameChar | Nama hanya huruf, spasi, tanda hubung, apostrof, atau titik. |
| errClubShort | Klub minimal 2 karakter. |
| errClubLong | Klub maksimal 40 karakter. |
| errClubChar | Klub hanya huruf, spasi, tanda hubung, apostrof, atau titik. |
| setupTitle | Pertandingan baru |
| setupKind | Jenis |
| singles | Tunggal |
| doubles | Ganda |
| sideA | Sisi A |
| sideB | Sisi B |
| slotPlayer | Pemain |
| courtRight | Kotak kanan |
| courtLeft | Kotak kiri |
| courtHelp | Pada awal tiap game, pemain di kotak kanan berdiri di kanan. |
| pickPlayer | Pilih pemain |
| pickSearch | Cari pemain |
| picked | Sudah dipilih |
| clearPlayer | Lepas {nama} |
| firstServe | Servis pertama |
| firstServeHelp | Pemenang rally melakukan servis berikutnya. |
| serveFirst | {nama} servis duluan |
| serveSideFirst | {sisi} servis duluan |
| fieldEvent | Turnamen |
| hintEvent | Nama turnamen, kalau ada |
| fieldNote | Catatan |
| hintNote | Catatan wasit, kalau ada |
| startMatch | Mulai pertandingan |
| errPickA | Pilih pemain sisi A. |
| errPickB | Pilih pemain sisi B. |
| errPickA2 | Pilih dua pemain untuk sisi A. |
| errPickB2 | Pilih dua pemain untuk sisi B. |
| errDup | Pemain ini sudah ada di pertandingan. |
| errServe | Pilih siapa yang servis duluan. |
| discardTitle | Buang susunan ini? |
| discardBody | Pilihan pemain belum disimpan. |
| discard | Buang |
| stay | Tetap di sini |
| errEvent | Nama turnamen maksimal 60 karakter. |
| errEventChar | Turnamen hanya huruf, angka, spasi, atau tanda hubung. |
| errNote | Catatan maksimal 200 karakter. |
| gameN | Game {n} |
| gamesLine | kedudukan {a}–{b} |
| bannerGame | Poin penentu game · {sisi} |
| bannerGameBoth | Poin penentu game · kedua sisi |
| bannerMatch | Poin penentu pertandingan · {sisi} |
| bannerMatchBoth | Poin penentu pertandingan · kedua sisi |
| serve | Servis |
| receive | Terima |
| courtR | Kanan |
| courtL | Kiri |
| undo | Batal poin |
| undoNone | Belum ada poin |
| zoneA11y | {sisi}, {nama}, skor {n}. Ketuk untuk tambah poin. |
| serveA11y | Servis {server} dari kotak {kotak}. Penerima {penerima}. |
| undoA11y | Batal poin terakhir. Poin terakhir untuk {sisi}. |
| undoNoneA11y | Batal poin. Belum ada poin. |
| snackSaveBusy | Skor masih disimpan. Coba lagi sebentar. |
| snackPointMissed | Poin tidak masuk. Kalau sah, tekan lagi setelah hasil tadi tampil. |
| snackPointMissedUndo | Poin tidak masuk. Tekan lagi setelah batal selesai. |
| gameOver | Game {n} selesai |
| sideLead | {sisi} unggul {a}–{b} |
| nextGame | Lanjut |
| matchOver | Pertandingan selesai |
| nameWin | {nama} menang |
| sideWin | {sisi} menang |
| seeResult | Lihat hasil |
| detailTitle | Hasil |
| detailLive | Pertandingan |
| notFound | Pertandingan tidak ditemukan. |
| durUnder | kurang dari 1 mnt |
| durMin | {n} mnt |
| durHour | {jam} jam {menit} mnt |
| durLive | Berlangsung · {durasi} |
| streak | Beruntun terpanjang |
| streakN | {n} poin |
| rally | Jalannya poin |
| rallyA11y | Game {n}, {a} lawan {b}, {reli} reli. |
| saveNote | Simpan catatan |
| snackNote | Catatan disimpan. |
| deleteMatch | Hapus pertandingan |
| deleteMatchTitle | Hapus pertandingan? |
| deleteMatchBody | Skor dan catatannya ikut terhapus. |
| historyTitle | Riwayat |
| filterAll | Semua |
| historyEmpty | Belum ada riwayat. |
| historyEmptyS | Belum ada pertandingan tunggal. |
| historyEmptyD | Belum ada pertandingan ganda. |
| historyLoad | Memuat riwayat. |
| historyError | Riwayat tidak bisa dimuat. |

Pemisah skor di UI adalah tanda pisah en `–` (U+2013), bukan tanda hubung.

## Komponen

| Widget | Catatan |
| --- | --- |
| ScoreTapZone | Satu tombol per sisi. Tanpa tombol lain di dalamnya |
| ServerLine | Teks servis dan terima. Bukan tombol. Ikon kok SVG warna kapur, bukan emoji dan bukan warna sisi |
| CourtPair | Kanan dan Kiri. Yang aktif terisi warna sisi |
| PointBanner | Lima varian di bagian scoreboard. Tanpa animasi berulang |
| ScoreOverlay | Dipakai game selesai dan pertandingan selesai |
| MatchCard | Beranda dan riwayat. Garis kiri 3px plus teks, bukan warna saja |
| PlayerTile | Menu wajib. Geser tambahan, hapus selalu lewat dialog |
| PlayerPickerSheet | Sheet, bukan rute |
| ConfirmDialog | Hapus pemain, hapus pertandingan, buang setup |
| EmptyPane | Satu kalimat, satu tombol |
| ErrorPane | Satu kalimat, Coba lagi |
| LoadingPane | Kerangka |
| RallyStrip | Batang per reli. Semantics digabung per game |

Ikon kok, 24px, `currentColor`:

```svg
<svg viewBox="0 0 24 24">
  <g fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
    <path d="M12 2.5v8"/>
    <path d="M12 3.5 8.5 11"/>
    <path d="M12 3.5 15.5 11"/>
    <path d="M12 4.5 7 10"/>
    <path d="M12 4.5 17 10"/>
  </g>
  <ellipse cx="12" cy="16.2" rx="2.6" ry="3.3" fill="currentColor"/>
</svg>
```

Nav dan kembali digambar garis, bukan emoji. Beranda rumah, Pemain orang, Riwayat jam.

## Keputusan yang sudah diambil

Boleh ditolak sebelum dikode. Tidak ada yang menunggu jawaban untuk mulai.

1. Nama peluncur Skor Kok, bukan Skor Bulutangkis. Lebih muat di bawah ikon. Kalau diganti, ubah `appName` saja.
2. Amber lawan cyan, plus posisi, label, dan bentuk penanda.
3. Tema ikut sistem. Gelap yang dijadikan acuan. Tanpa layar pengaturan.
4. Setup satu halaman. Sheet untuk memilih pemain.
5. Orientasi papan skor bebas. Lanskap tidak dikunci, tapi itulah genggaman yang seimbang.
6. Overlay menahan poin liar saat game atau pertandingan selesai. Lanjut atau Lihat hasil, atau Batal poin.
7. Hapus pemain menyisakan salinan nama di pertandingan lama. Ditolak jika pemain itu masih bertanding.
8. Geser tidak menghapus tanpa dialog. Menu tiga titik wajib, karena geser tidak tersedia di pembaca layar.
9. Riwayat hanya tiga filter. Yang sedang berjalan tetap muncul, dengan kata Berlangsung.
10. Ikon tanpa angka 21.

## Mockup

Buka berkas HTML di browser. Bingkai aplikasi 390x844, kecuali lanskap 844x390. Token di `design/tokens.css`.

| Berkas | Layar | Keadaan |
| --- | --- | --- |
| design/screens/home.html | home | Berlangsung dan satu hasil |
| design/screens/players.html | players | Empat pemain |
| design/screens/player_form.html | player_form | Nama terlalu pendek |
| design/screens/match_setup.html | match_setup | Ganda, Sisi A lengkap |
| design/screens/scoreboard.html | scoreboard | Potret, poin penentu pertandingan |
| design/screens/scoreboard_landscape.html | scoreboard | Lanskap, keadaan yang sama |
| design/screens/scoreboard_end.html | scoreboard | Pertandingan selesai |
| design/screens/match_detail.html | match_detail | Tunggal, tiga game |
| design/screens/history.html | history | Semua, termasuk yang berjalan |

Screenshot README nanti dari aplikasi yang berjalan, bukan dari HTML ini.
