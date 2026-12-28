# Hayooo: Panduan Handoff Desain ke Flutter

Dokumen ini menjadi acuan implementasi UI Flutter Android dari sistem desain Hayooo (`DESIGN.md`), spesifikasi fitur (`FEATURES.md`), aturan permainan (`GAME_RULES.md`), dan berkas FigCraft v4.1 (`hayooo.figcraft`, 4 halaman, 47 layar).

---

## 1. Token Warna dan Permukaan

Tema utama menggunakan latar gelap `#0A0A0A` di seluruh aplikasi.

### 1.1 Rekonsiliasi Hex Audit v4.1

Audit FigCraft v4.1 menemukan selisih minor pada tiga token permukaan antara `DESIGN.md` dan fill di `hayooo.figcraft`:

| Token | `DESIGN.md` (Kanonis) | Fill FigCraft v4.1 | Keputusan Implementasi |
| :--- | :--- | :--- | :--- |
| `surface` | `#181418` | `#161216` | Gunakan `#181418` |
| `surface-raised` | `#25191F` | `#21191E` | Gunakan `#25191F` |
| `error-container` | `#552535` | `#471E2C` | Gunakan `#552535` |

Flutter wajib memakai **satu set kanonis dari `DESIGN.md`** di kelas `HayoooColors` (`ThemeExtension<HayoooColors>`) agar kode, `assets/manifest.json`, dan `DESIGN.md` tetap sinkron.

### 1.2 Tabel Token Lengkap

| Token | Hex | Pemakaian Utama | Pemetaan Flutter |
| :--- | :--- | :--- | :--- |
| `background` | `#0A0A0A` | Latar utama setiap layar (hingga di balik bilah sistem) | `ColorScheme.surface` / `scaffoldBackgroundColor` |
| `surface` | `#181418` | Kontainer dasar, baris daftar, kartu setup | `HayoooColors.surface` (`surfaceContainerLow`) |
| `surface-raised` | `#25191F` | Kartu/pilihan yang ditekankan, layer belakang kartu | `HayoooColors.surfaceRaised` (`surfaceContainer`) |
| `surface-overlay` | `#31222C` | Bottom sheet, dialog, panel mengambang | `HayoooColors.surfaceOverlay` (`surfaceContainerHigh`) |
| `surface-disabled` | `#141013` | Latar tombol dan kontrol nonaktif (lebih gelap dari `surface` agar jelas mundur) | `HayoooColors.surfaceDisabled` |
| `on-surface` | `#F6F1E7` | Judul, nama pemain, teks utama | `ColorScheme.onSurface` |
| `on-surface-muted` | `#BFB0B8` | Metadata, subjudul, keterangan sekunder | `ColorScheme.onSurfaceVariant` |
| `primary` | `#A94765` | Satu tombol aksi utama per layar | `ColorScheme.primary` |
| `primary-pressed` | `#89324F` | Status ditekan pada tombol utama | `HayoooColors.primaryPressed` |
| `on-primary` | `#FFF9EE` | Teks dan ikon di atas `primary` dan `card-cover` | `ColorScheme.onPrimary` |
| `card-cover` | `#762D44` | Sampul merah anggur kartu rahasia (`secret-sleeve`) | `HayoooColors.cardCover` |
| `card-face` | `#F6F1E7` | Muka kertas krem kartu rahasia (`secret-face`) | `HayoooColors.cardFace` |
| `on-card-face` | `#0A0A0A` | Kata rahasia, label peran, teks di atas `card-face` | `HayoooColors.onCardFace` |
| `rose` | `#CA738B` | Garis ornamen kartu, indikator aktif, aksen Vampire | `HayoooColors.rose` (`secondary`) |
| `amber` | `#E9B949` | Fokus aksesibilitas gelap, sorotan Jester, ikon Premium | `HayoooColors.amber` (`tertiary`) |
| `on-amber` | `#0A0A0A` | Teks di atas `amber` | `HayoooColors.onAmber` |
| `outline` | `#9B818E` | Batas kontrol, input, tombol outlined | `ColorScheme.outline` |
| `divider` | `#3D3037` | Garis pemisah tipis dan ornamen halus | `ColorScheme.outlineVariant` |
| `sheet-top-rim` | `#5C4954` | Garis tepi atas `1 px` pada bottom sheet | `HayoooColors.sheetTopRim` |
| `scrim` | `#000000B3` | Overlay gelap 70% di belakang modal dan sheet | `ColorScheme.scrim` |
| `error-container` | `#552535` | Latar banner/status error | `ColorScheme.errorContainer` |
| `on-error-container` | `#FFB3BE` | Teks/ikon di atas `error-container` | `ColorScheme.onErrorContainer` |
| `success-container` | `#293E37` | Latar status sukses/pembelian selesai | `HayoooColors.successContainer` |
| `on-success-container` | `#A8D7BC` | Teks/ikon di atas `success-container` | `HayoooColors.onSuccessContainer` |
| `warning-container` | `#4F3D26` | Latar peringatan (mis. langganan berakhir) | `HayoooColors.warningContainer` |
| `on-warning-container` | `#F7D889` | Teks/ikon di atas `warning-container` | `HayoooColors.onWarningContainer` |
| `info-container` | `#2C1F2D` | Latar informasi bernuansa plum hangat (mis. pemulihan sesi/langganan) | `HayoooColors.infoContainer` |
| `on-info-container` | `#E4D5EA` | Teks/ikon di atas `info-container` | `HayoooColors.onInfoContainer` |
| `role-mortal` | `#F6F1E7` | Aksen peran Mortal | `HayoooColors.roleMortal` |
| `role-vampire` | `#CA738B` | Aksen peran Vampire | `HayoooColors.roleVampire` |
| `role-phantom` | `#C8BCE9` | Aksen peran Phantom | `HayoooColors.rolePhantom` |
| `role-jester` | `#E9B949` | Aksen peran Jester | `HayoooColors.roleJester` |
| `role-reaper` | `#A7CDD7` | Aksen peran Reaper | `HayoooColors.roleReaper` |

### 1.3 Kontras Terukur (sRGB) dan Fokus

- `on-surface` di atas `background`: `17,59:1`
- `on-surface-muted` di atas `surface-overlay`: `7,25:1`
- `on-primary` di atas `primary`: `5,31:1`
- `on-card-face` di atas `card-face`: `17,59:1`
- `on-amber` di atas `amber`: `10,84:1`
- `outline` di atas `surface-overlay`: `4,24:1`

Target minimum: **4,5:1** untuk semua teks fungsional dan **3,0:1** untuk ikon, batas kontrol, serta indikator bermakna. Garis fokus `2 dp` dengan jarak `2 dp` dari tepi kontrol memakai `amber` (`#E9B949`) di atas permukaan gelap dan `card-cover` (`#762D44`) di atas `card-face` (`#F6F1E7`).

---

## 2. Tipografi dan Variable Font di Flutter

Aplikasi memakai dua variable TTF resmi (tersedia offline beserta lisensi SIL OFL 1.1):
- **Bricolage Grotesque** (`assets/android/res/font-v26/hayooo_bricolage_grotesque.ttf`, axes: `wght 200-800`, `opsz 12-96`, `wdth 75-100`).
- **DM Sans** (`assets/android/res/font-v26/hayooo_dm_sans.ttf`, axes: `wght 100-1000`, `opsz 9-40`).

### 2.1 Aturan Wajib Variable Font di Flutter

Default `hayooo_bricolage_grotesque.ttf` adalah `96pt ExtraBold`. Setiap `TextStyle` Bricolage Grotesque **wajib** menyetel `fontVariations` secara eksplisit (`wght`, `opsz`, dan `wdth: 100`), tidak boleh hanya mengandalkan `FontWeight`. Untuk timer dan skor, selalu sertakan `FontFeature.tabularFigures()` (`tnum`) agar lebar angka tidak bergeser saat menghitung mundur.

Contoh konfigurasi `TextStyle` di Flutter:
```dart
TextStyle(
  fontFamily: 'BricolageGrotesque',
  fontSize: 48,
  height: 52 / 48,
  letterSpacing: -0.025 * 48,
  fontVariations: const [
    FontVariation('wght', 800),
    FontVariation('opsz', 48),
    FontVariation('wdth', 100),
  ],
  fontFeatures: const [FontFeature.ligatures(), FontFeature.kerning()],
)
```

### 2.2 Skala Tipografi 10 Peran

| Gaya | Font | Ukuran / Baris | `wght` | `opsz` | `letterSpacing` | `fontFeatures` | Pemakaian |
| :--- | :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| `wordmark` | Bricolage Grotesque | `52 / 54 sp` | `800` | `96` | `-0.03em` (`-1.56`) | `liga`, `kern` | Wordmark Hayooo di Splash dan Home |
| `secret-word` | Bricolage Grotesque | `48 / 52 sp` | `800` | `48` | `-0.025em` (`-1.20`) | `liga`, `kern` | Kata rahasia terbuka di `P19`, `P20`, `P22` |
| `reveal` | Bricolage Grotesque | `32 / 38 sp` | `800` | `32` | `-0.025em` (`-0.80`) | `liga`, `kern` | Nama peran pengungkapan dan momen menang |
| `headline` | Bricolage Grotesque | `26 / 32 sp` | `700` | `26` | `-0.02em` (`-0.52`) | `liga`, `kern` | Judul Home, hasil ronde, kategori Premium |
| `timer` | DM Sans | `34 / 40 sp` | `700` | `34` | `0em` | `tnum`, `kern` | Hitung mundur timer meja main |
| `title` | DM Sans | `18 / 24 sp` | `700` | `18` | `-0.01em` (`-0.18`) | `kern` | Judul layar dan header kelompok |
| `body` | DM Sans | `15 / 22 sp` | `400` | `15` | `0em` | `kern` | Instruksi, input teks, nama pemain |
| `button` | DM Sans | `15.5 / 20 sp` | `700` | `15.5` | `0em` | `kern` | Label tombol utama dan sekunder |
| `label` | DM Sans | `13.5 / 18 sp` | `600` | `13.5` | `0.01em` (`0.135`) | `kern` | Chip status, badge peran, subjudul ringkas |
| `caption` | DM Sans | `12 / 16 sp` | `500` | `12` | `0.01em` (`0.12`) | `tnum`, `kern` | Metadata pendukung, nomor giliran, jumlah ronde |

### 2.3 Aturan Fallback Kata Rahasia dan Skala Teks Sistem

- Gunakan kapitalisasi kalimat secara konsisten.
- Jika kata atau frasa rahasia terlalu panjang untuk lebar kartu di `48 sp`, turunkan ukuran secara bertahap: `48 sp -> 44 sp -> 36 sp` (dengan `opsz` mengikuti ukuran huruf, atau `lineHeight` proporsional). Kata harus tampil utuh tanpa elipsis.
- Semua teks harus menghormati `MediaQuery.textScaler` (uji pada `1.3x` dan `2.0x`), memperbolehkan wrapping multi-baris, dan menyediakan scroll vertikal bila konten melampaui tinggi layar.

---

## 3. Spasi, Radius, Elevasi, dan Responsivitas

### 3.1 Breakpoint dan Kolom

- **Frame rujukan**: `390 × 844 dp`.
- **Lebar uji wajib**: `320 dp`, `360 dp`, `390 dp`, dan `600+ dp` (tablet/foldable).
- **Margin horizontal layar**: `16 dp` (`< 360 dp`), `24 dp` (`360-599 dp`), `32 dp` (`>= 600 dp`).
- **Tablet / Foldable (`>= 600 dp`)**: pusatkan alur bermain dalam kolom berlebar maksimal `480 dp` (`ConstrainedBox(maxWidth: 480)`).
- **Grid 2 kolom**: hanya untuk item setara (daftar kategori dan pilihan pemain) dengan `gutter: 12 dp`. Jika label panjang tidak muat (misal pada `320 dp` atau skala teks `200%`), otomatis susun menjadi 1 kolom.

### 3.2 Skala Spasi, Ukuran Kontrol, dan Radius

- **Spasi**: `xxs: 4`, `xs: 8`, `sm: 12`, `md: 16`, `lg: 20`, `xl: 24`, `xxl: 32`, `section: 40`, `bottom-bar-inset: 16` (jarak konten terakhir ke bilah aksi bawah).
- **Target sentuh**: minimal `48 × 48 dp` untuk semua tombol kecil, tombol kembali, chip, stepper `−` / `+`, dan pegangan tarik kartu, dengan jarak minimal `8 dp` antartarget berdekatan.
- **Tinggi tombol & input**: tombol utama minimal `56 dp`, tombol outlined minimal `48 dp`, input nama minimal `56 dp` (boleh membesar bila teks membungkus).
- **Radius**: `none: 0`, `xs: 4`, `compact: 8` (chip), `control: 12` (tombol & input), `panel: 16` (panel & kartu informasi), `card: 20` (kartu rahasia), `sheet: 24` (sudut atas bottom sheet), `full: 9999`.

### 3.3 Elevasi dan Sistem Bar (Edge-to-Edge)

- Gunakan hierarki permukaan tonal (`#0A0A0A` -> `#181418` -> `#25191F` -> `#31222C`) daripada shadow berat.
- Kartu bertumpuk memakai pergeseran fisik `8 dp` (`6-12 dp`) dengan satu bayangan lembut pada kartu depan (`BoxShadow(color: Color(0x80000000), offset: Offset(0, 8), blurRadius: 24)`).
- Aktifkan `SystemUiMode.edgeToEdge`. Latar `#0A0A0A` menjangkau area di balik status bar dan navigation bar. Semua konten interaktif, tombol, dan pegangan kartu wajib berada di dalam `SafeArea` (termasuk `viewInsets` papan ketik saat input nama).
- **Catatan mockup**: titik status bar pada frame FigCraft hanyalah placeholder. Di Flutter, gunakan bilah sistem Android asli dengan ikon terang (`Brightness.light` pada `SystemUiOverlayStyle`).
- **Navigasi Kembali Android**: tombol/gestur Back pada layar kartu pribadi (`P17-P22`) harus menutup tampilan sensitif (atau memunculkan dialog konfirmasi keluar ronde) tanpa pernah membuka kartu pemain sebelumnya.

---

## 4. Rencana Salin dan Optimasi Aset

Sumber aset berada di `/home/zsyhrn22/Workspace/Designs/Hayooo/assets/`.

### 4.1 Pemetaan ke Proyek Flutter

1. **Aset Vektor (`flutter_svg`)**:
   Salin seluruh SVG berikut ke folder `assets/` proyek Flutter dan daftarkan di `pubspec.yaml`:
   - `brand/`: `hayooo-lockup.svg`, `hayooo-mark.svg`, `hayooo-wordmark.svg`.
   - `game/roles/`: `mortal.svg`, `vampire.svg`, `phantom.svg`, `jester.svg`, `reaper.svg` (`64×64`).
   - `game/cards/`: `secret-backing.svg`, `secret-face.svg`, `secret-sleeve.svg` (`324×480`).
   - `game/ornaments/`: `pointed-frame.svg` (`324×480`), `result-seal.svg` (`104×104`), `table-orbit.svg` (`324×324`).
   - `icons/categories/`: 10 file SVG (`24×24`, `stroke 2`).
   - `icons/ui/`: 32 file SVG (`24×24`, `stroke 2`).
2. **Font dan Lisensi**:
   Salin `android/res/font-v26/hayooo_bricolage_grotesque.ttf`, `android/res/font-v26/hayooo_dm_sans.ttf`, serta `licenses/bricolage-grotesque-OFL.txt` dan `licenses/dm-sans-OFL.txt` ke `assets/fonts/` dan `assets/licenses/`.
3. **Aset Launcher Native Android (`android/app/src/main/res/`)**:
   Salin langsung tanpa diubah ke `android/app/src/main/res/`:
   - `mipmap-mdpi/` s.d. `mipmap-xxxhdpi/` (ikon legacy PNG `48-192 px`).
   - `mipmap-anydpi-v26/ic_launcher.xml` dan `mipmap-anydpi-v33/ic_launcher.xml`.
   - `drawable/hayooo_launcher_background.xml`, `drawable/hayooo_launcher_foreground.xml`, `drawable/hayooo_launcher_monochrome.xml` (mempertahankan safe zone `scale 0.78`, `translate 11.88`).

### 4.2 Optimasi Ilustrasi Master PNG ke WebP

Kesepuluh file di `illustrations/` (`1024×1024` s.d. `1536×1024`, RGBA transparan) berukuran `0,85-2,6 MB` per file. Untuk menekan ukuran APK/AAB:
- Konversi 9 ilustrasi aktif ke **WebP** (transparan, `-q 85` atau lossless ringan bila artefak woodcut terlihat) dan simpan di `assets/illustrations/*.webp`.
- **`phantom-blank.png` adalah arsip**: jangan ikutkan ke bundle produksi Flutter. Layar `P21` merender slot kosong bergaris putus-putus secara native di atas `secret-face.svg`.

---

## 5. Tabel Pemetaan Rute dan Widget (47 Layar)

| ID | Nama FigCraft | Path `go_router` | Tipe | Aset Kunci | Aksi Utama & Aturan |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `P01` | Splash | `/splash` | Screen | `hayooo-lockup.svg` | Tampil singkat saat inisialisasi sesi lokal, lanjut ke `/` |
| `P02` | Home · Sesi Baru | `/` | Screen | `hayooo-wordmark.svg`, `home-night-table.webp` | CTA utama `Mulai main` (`/setup/players`), tautan `Sesi main`, `Cara bermain`, `Papan skor`, `Premium` |
| `P03` | Home · Sesi Aktif | `/` | Screen | `hayooo-wordmark.svg`, `home-night-table.webp` | CTA utama `Lanjut main`. Nama sesi dan ronde aktif terlihat. Jumlah ronde selesai tampil di menu `Papan skor` saat ronde berakhir |
| Baru | Sesi main | `/sessions` | Screen | `cards.svg`, `add.svg` | Ketuk sesi untuk lanjut. Buat, ubah nama, hapus, dan lihat skor via daftar sesi |
| `P04` | Cara Bermain · Alur | `/how-to-play` | Screen | `how-to-peek.webp`, `hayooo-mark.svg` | Ringkasan alur 1 HP, contoh clue (`Lontong`/`Ketupat`), tab ke `5 Peran` |
| `P05` | Cara Bermain · 5 Peran | `/how-to-play/roles` | Screen | 5 SVG `game/roles/*.svg` | Penjelasan kubu, kondisi menang, dan efek tiap peran |
| `P06` | Tirai Privasi Background | `/privacy-curtain` | Overlay | `hayooo-mark.svg`, `eye-off.svg` | Menutup layar sensitif saat `AppLifecycleState.inactive/paused`; ketuk untuk kembali ke state kartu tertutup |
| `P07` | Setup Pemain | `/setup/players` | Screen | `players.svg`, `add.svg`, `reorder.svg` | Tambah, hapus, ubah nama, atur urutan duduk (min 3). CTA `Lanjut` |
| `P08` | Setup Pemain · Minimal 3 | `/setup/players` | Screen | `remove.svg`, `add.svg` | Hapus pemain tetap aktif. Tombol `Lanjut` tersedia setelah ada minimal tiga pemain. |
| `P09` | Setup Peran · Preset | `/setup/roles` | Screen | 5 SVG `game/roles/*.svg` | **Semua** kontrol peran memakai stepper `− n +` (nol toggle ON/OFF). Mortal dihitung otomatis |
| `P10` | Setup Peran · Error Custom | `/setup/roles` | Screen | 5 SVG `game/roles/*.svg`, `warning.svg` | Stepper membatasi jumlah peran. Keterangan muncul sementara jika susunan tersimpan tidak valid saat pemain memilih `Lanjut`. |
| `P11` | Setup Kategori & Timer | `/setup/category` | Screen | 10 SVG `categories/*.svg`, `timer.svg`, `shuffle.svg` | Pilih 1/banyak kategori terbuka atau `Acak`, pilih timer (`Mati`, `10`, `15`, `20 dtk`). CTA `Mulai ronde` |
| `P12` | Kategori Fallback Premium | `/setup/category` | Screen | `lock.svg`, `info.svg`, 10 `categories/*.svg` | Tampil saat langganan berakhir dan semua kategori pilihan terkunci: otomatis fallback ke `Acak` kategori Gratis |
| `P13` | Paywall Premium | `/premium` | Screen | `premium-deck.webp`, `premium.svg`, `check.svg` | Empat kategori tambahan. Harga mengikuti penawaran Google Play. Tampilkan `Cek harga` bila penawaran belum tersedia. |
| `P14` | Status · Aktif | `/premium/status` | Screen | `premium.svg`, `check.svg` | Status langganan aktif, masa berlaku offline, tombol `Pulihkan` |
| `P15` | Status · Berakhir | `/premium/status` | Screen | `warning.svg`, `restore.svg` | Banner `warning-container`, info ronde berjalan tetap selesai, CTA perpanjang/pulihkan |
| `P16a` | Pulihkan · Memeriksa | `/premium/status` | Screen | `restore.svg` | State loading pada tombol (`Memulihkan langganan...`) dengan lebar tombol tetap |
| `P16b` | Pulihkan · Offline | `/premium/status` | Screen | `offline.svg`, `info.svg` | Pesan `info-container` bahwa verifikasi butuh koneksi internet |
| `P17` | Oper HP · Tertutup | `/round/deal` | Screen | `secret-sleeve.svg`, `secret-backing.svg`, `pass-device.svg` | Nama pemain berikutnya, urutan oper, petunjuk `Tarik ke atas dan tahan` |
| `P18` | Oper HP · Mengintip | `/round/deal` | Screen | `secret-sleeve.svg`, `secret-face.svg`, `secret-backing.svg` | Isi kartu terlihat sesuai bagian yang tersingkap saat sampul ditarik |
| `P19` | Terbuka · Mortal / Vampire | `/round/deal` | Screen | `secret-face.svg`, `secret-sleeve.svg` | Template 3-zona: label netral, kata rahasia (`48 sp`), tanpa label peran. CTA `Tutup dan oper ke <Nama>` |
| `P20` | Terbuka · Reaper | `/round/deal` | Screen | `secret-face.svg`, `reaper.svg` | Kata asli + badge peran `Reaper` + ringkasan aksi. CTA `Tutup dan oper ke <Nama>` |
| `P21` | Terbuka · Phantom | `/round/deal` | Screen | `secret-face.svg`, `phantom.svg` | Template 3-zona terkunci: badge `Phantom`, slot kosong bergaris putus-putus `Tidak ada kata`, teks `Dengar clue pemain lain dulu.` |
| `P22` | Kartu Terakhir · Mulai Main | `/round/deal` | Screen | `secret-face.svg`, `secret-sleeve.svg` | Kartu pemain terakhir terbuka; CTA berubah menjadi `Tutup dan mulai` -> `/round/table` |
| `P23` | Meja Main · Timer Aktif | `/round/table` | Screen | `table-orbit.svg`, `timer.svg`, `pause.svg`, `reset.svg` | Nama mengitari meja burgundy dengan timer clue di tengah. Bingkai amber menandai giliran. Ikon `Pemain berikutnya` memindahkan giliran dan langsung memulai hitung mundur baru bila timer aktif. |
| `P24` | Meja Main · Waktu Habis | `/round/table` | Screen | `table-orbit.svg`, `timer.svg` | Timer `00:00` beraksen peringatan; pemain mengatur kelanjutan di meja |
| `P25` | Meja Main · Timer Mati | `/round/table` | Screen | `first-speaker.svg` | Pemain tetap mengitari meja, dengan logo Hayooo di tengah dan aksi `Pilih yang gugur`. |
| `P26` | Pilih yang Gugur | `/round/eliminate` | Screen | `player-out.svg`, `chevron-right.svg` | Daftar hanya memuat pemain aktif (pemain gugur di bagian `Sudah gugur` dengan coretan) |
| `P27` | Konfirmasi Gugur | `/round/eliminate` | Screen | `player-out.svg` | Nama target dari ronde tersimpan. Pemain bisa mengonfirmasi atau membatalkan pilihan, termasuk setelah aplikasi dibuka kembali |
| `P28` | Reveal · Mortal | `/round/reveal` | Screen | `pointed-frame.svg`, `mortal.svg` | Bingkai memakai proporsi layar muat `324 × 480 dp` dan menyesuaikan teks besar. Tampilkan nama dan peran, dengan kata dan kategori tetap privat. CTA `Lanjut`. |
| `P29` | Reveal · Vampire | `/round/reveal` | Screen | `pointed-frame.svg`, `vampire.svg` | Buka label peran `Vampire` saja. CTA `Lanjut` |
| `P30` | Reveal · Phantom | `/round/reveal` | Screen | `pointed-frame.svg`, `phantom.svg` | Buka label peran `Phantom` saja (gugur langsung tanpa tebakan kata). CTA `Lanjut` |
| `P31` | Reveal · Reaper + Target | `/round/reveal/reaper` | Screen | `reaper-pull.webp`, `reaper.svg` | Reaper gugur dipilih meja, wajib pilih 1 pemain aktif lain untuk ikut gugur |
| `P32` | Konfirmasi Reaper | `/round/reveal/reaper` | Screen | `reaper.svg` | Nama target dipulihkan dari sesi. Konfirmasi dengan `Tarik <Nama>` |
| `P33` | Reveal · Target Ditarik | `/round/reveal/target` | Screen | `pointed-frame.svg`, role SVG | Membuka label peran pemain yang ditarik Reaper |
| `P34` | Jester Ditarik (Gugur Biasa) | `/round/reveal/target` | Screen | `pointed-frame.svg`, `jester.svg` | Jester yang ditarik Reaper gugur biasa (bukan menang); lanjut cek kondisi selesai |
| `P35` | Jester Menang | `/round/reveal/jester-win` | Screen | `jester-win.webp`, `jester.svg` | Jester dipilih meja: permainan langsung berhenti, tampilkan momen menang Jester |
| `P36` | Hasil · Kubu Penyusup | `/round/result` | Screen | `result-seal.svg`, `vampire.svg`, `phantom.svg` | Pemenang Kubu Penyusup, `Kata Asli`, `Kata Mirip`, `Kategori`, peran semua pemain, rincian skor |
| `P37` | Hasil · Kubu Baik (+40) | `/round/result` | Screen | `result-seal.svg`, `mortal.svg`, `reaper.svg` | Pemenang Kubu Baik dengan rincian bonus `Menang bersih (+40)` |
| `P38` | Hasil · Jester Menang | `/round/result` | Screen | `result-seal.svg`, `jester.svg` | Ringkasan hasil akhir saat Jester menang (`+200`) |
| `P39` | Papan Skor Sesi | `/scoreboard` | Screen | `score.svg`, 5 role SVGs | Urutan pemain, total poin (`tnum`), jumlah menang, bonus, jumlah ronde selesai, tie-break. CTA `Main lagi` |
| `P40` | Papan Skor · Kosong | `/scoreboard` | Screen | `score.svg` | Empty state saat belum ada ronde selesai di sesi aktif. CTA `Mulai main` |
| `P41` | Sheet Batalkan Ronde | `/round/deal` atau `/round/table` (Sheet) | Sheet | `warning.svg`, `reset.svg` | Buka lewat **Opsi ronde** jika perlu membatalkan ronde (kata bocor): mempertahankan skor ronde sebelumnya, menyiapkan kata baru |
| `P42` | Sheet Reset Sesi | `/scoreboard` (Sheet) | Sheet | `warning.svg`, `reset.svg` | Konfirmasi hapus seluruh skor sesi dan mulai ulang dari awal |
| `W01` | Menang · Mortal | `/round/win/mortal` | Screen | `mortal-win.webp`, `mortal.svg` | Momen menang Mortal dengan label `Menang bersih +140` |
| `W02` | Menang · Vampire | `/round/win/vampire` | Screen | `vampire-win.webp`, `vampire.svg` | Momen menang Vampire dengan label `Vampire +230 poin` |
| `W03` | Menang · Phantom | `/round/win/phantom` | Screen | `phantom-win.webp`, `phantom.svg` | Momen menang Phantom dengan label `Phantom +300 poin` |
| `W04` | Menang · Reaper | `/round/win/reaper` | Screen | `reaper-win.webp`, `reaper.svg` | Momen menang Reaper dengan label `Reaper +150 · Mortal +100` |

---

## 6. Spesifikasi Interaksi Tarik Kartu Rahasia

Komponen kartu rahasia (`P17-P22`) menggunakan `Stack` dengan rasio kanvas `324 : 480` (`aspectRatio: 0.675`) dan **tidak boleh** memberi latar krem penuh pada viewport di luar kartu.

### 6.1 Susunan Layer (Bawah ke Atas)

1. **`secret-backing.svg` (Paling Bawah)**:
   Dua kartu gelap bertumpuk (`rx: 20`): kartu belakang `#25191F` (`x: 14, y: 17, w: 296, h: 452`) dan kartu tengah `#31222C` (`x: 8, y: 12, w: 302, h: 451`), keduanya bergaris tepi `outline` `#9B818E`.
2. **`secret-face.svg` (Tengah)**:
   Kertas krem `#F6F1E7` (`x: 8, y: 8, w: 308, h: 443, rx: 20`) dengan bingkai dalam `#762D44` (opacity `0.38`, `rx: 13`) dan ornamen sudut.
   - Konten di dalam `secret-face` memakai template 3-zona terkunci: zona atas (badge peran atau label netral), zona tengah berisi petunjuk singkat bila diperlukan, zona bawah berisi kata rahasia `48 sp` atau kotak `Tidak ada kata` untuk Phantom.
3. **`secret-sleeve.svg` (Paling Atas, Dapat Ditarik)**:
   Sampul `#762D44` (`324 × 480`) dengan takik tarik di sisi bawah (`y: 457-475`), lengkung gotik ganda, 6 berlian `rose`, dan siku sudut.
   - Area sentuh di sekitar takik tarik wajib minimal `48 × 48 dp`.

### 6.2 Fisika Tarikan, Ambang, dan Animasi

- **Tarik dan tahan** untuk melihat isi kartu secara bertahap. Susun kata langsung di permukaan kartu dengan tipografi utama. Peran yang memang boleh diketahui ditampilkan dengan ikon dan nama.
- **Ambang tombol oper** adalah 96% dari jarak gerak penutup. Tombol aktif selama penutup ditahan setinggi itu. Turunkan penutup atau lepas jari untuk menonaktifkan tombol dan menyembunyikan isi. Penutup kembali ke posisi awal dalam 140 ms.
- **Oper ke pemain berikutnya** dengan mengetuk tombol sambil menahan penutup. Kartu pemain berikutnya mulai tertutup. Kartu sebelumnya tidak bisa dibuka setelah perangkat dioper.
- **Aksesibilitas** menyediakan aksi semantik untuk membuka atau menutup sampul lewat pembaca layar. Tampilan kartu tidak punya tombol tutup. Isi yang baru tersingkap sebagian dikecualikan dari semantik.

Sesi lokal punya daftar pemain, ronde, dan skor masing-masing. **Lihat skor** dari menu sesi membuka klasemen tanpa memilih sesi itu untuk dimainkan.

---

## 7. Inventaris Komponen dan Aturan Copy

### 7.1 Inventaris Komponen Inti

- **Tombol**:
  - Utama: tinggi `56 dp`, radius `12 dp`, latar `#A94765`, pressed `#89324F`, teks `#FFF9EE` (`15.5 sp` Bold). Saat loading (`P16a`), pertahankan lebar tombol. Saat nonaktif, pakai `#141013` dan tampilkan alasan di dekat kontrol.
  - Sekunder (outlined): tinggi `48 dp`, radius `12 dp`, garis `outline` `#9B818E` (`1 dp`), teks `#F6F1E7`.
  - Tombol teks: area sentuh minimal `48 × 48 dp`.
- **Input Nama (`P07-P08`)**: tinggi minimal `56 dp`, radius `12 dp`, label tetap terlihat, pesan validasi menempel di dekat field, bilah aksi tersusun rapi di atas papan ketik.
- **Stepper Peran (`P09-P10`)**: seluruh kontrol jumlah peran menggunakan stepper `− n +` (tanpa toggle ON/OFF). Tombol `−` dan `+` masing-masing minimal `48 × 48 dp` dengan jarak `8 dp`. Nonaktifkan `+` bila aturan komposisi akan dilanggar (`Mortal <= Vampire` atau `Mortal < 2`).
- **Tile Kategori (`P11-P12`)**: radius `16 dp`, grid 2 kolom (`gutter: 12 dp`), menandai status aktif dengan garis `rose` + ikon centang (bukan warna saja). Kategori terkunci tetap terbaca dengan ikon gembok dan label `Premium`. `Acak` hanya memilih dari kategori yang terbuka.
- **Banner Status**: memakai `error-container`, `success-container`, `warning-container`, atau `info-container` beserta warna teks pasangannya dan ikon `24 dp`.
- **Meja dan target (`P23-P26`)**: pemain gugur tetap duduk di orbit dengan nama redup dan ikon peran. Kontrol timer memakai ikon dengan label aksesibilitas. Saat jarak kursi tidak cukup, susun nama berurutan di bawah timer dan kontrol. Pilihan target memakai satu daftar dengan nomor kursi dan nama yang bisa membungkus.
- **Bottom Sheet (`P41`, `P42`)**: latar `#31222C`, sudut atas `24 dp`, garis tepi atas `1 px` warna `#5C4954`, scrim `#000000B3`, pegangan `40 × 4 dp`, padding isi `24 dp`, ditambah padding bawah aman sesuai `SafeArea`.

### 7.2 Aturan Copy dan Leksikon Wajib

- Gunakan kalimat pendek dalam bahasa Indonesia sehari-hari dengan kapitalisasi kalimat.
- **Istilah baku**: selalu pakai **`gugur`**, **`oper`**, **`ketuk`**, **`aktif`**, **`dtk`**, **`ronde`**, dan **`sesi`**.
- **Istilah terlarang**: jangan pernah memakai kata **`vote`** atau **`voting`** di seluruh UI. Jangan menampilkan atau menjanjikan **`FLAG_SECURE`** di teks antarmuka; perlindungan privasi mengandalkan `P06 Tirai Privasi Background` saat aplikasi berpindah ke latar belakang.
