# Daftar Tiket Eksekusi Hayooo (MVP v1)

Dokumen ini berisi 34 tiket siap eksekusi (`T-001` sampai `T-034`) yang memetakan seluruh 47 layar (`P01-P42`, `P16a/P16b`, `W01-W04`) dan seluruh 23 fitur MVP v1. Acuan fase, estimasi, dan *Definition of Done* ada di [PLAN.md](./PLAN.md).

Referensi dokumen pendamping: [README.md](../README.md), [SETUP_GUIDE.md](./SETUP_GUIDE.md), [TECH_STACK.md](./TECH_STACK.md), [ARCHITECTURE.md](./ARCHITECTURE.md), [DESIGN_HANDOFF.md](./DESIGN_HANDOFF.md), [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md), [TESTING_STRATEGY.md](./TESTING_STRATEGY.md).

---

## Ringkasan Matriks Tiket

Skala ukuran relatif (*estimasi awal*): `XS` (<= 2 jam), `S` (0,5 hari), `M` (1 hari), `L` (1,5-2 hari).

| ID | Milestone | Judul | Prioritas | Ukuran | Depends on | Layar / Modul |
| :--- | :---: | :--- | :---: | :---: | :--- | :--- |
| `T-001` | M0 | Setup Toolchain Android & Flutter di Linux | P0 | S | - | Lingkungan lokal |
| `T-002` | M0 | Bootstrap Proyek Flutter, Git & Konfigurasi Android | P0 | S | `T-001` | `android/`, `lib/`, `pubspec.yaml` |
| `T-003` | M0 | Baseline CI Pipeline & Quality Gates | P0 | S | `T-002` | `.github/workflows/` |
| `T-004` | M0 | Impor Aset SVG, Font Variable + Fallback & Lisensi OFL | P0 | M | `T-002` | `assets/`, `android/app/src/main/res/` |
| `T-005` | M0 | Optimasi 9 Ilustrasi Aktif ke WebP & Ikon Launcher | P1 | M | `T-004` | `assets/images/`, `mipmap-*` |
| `T-006` | M1 | Model Domain & Validator Komposisi Peran | P0 | M | `T-002` | `lib/domain/models/`, `composition_validator.dart` |
| `T-007` | M1 | State Machine Ronde, Pembagian Kartu & Efek Eliminasi | P0 | M | `T-006` | `lib/domain/game_engine.dart` |
| `T-008` | M1 | Mesin Skor, Bonus Performa & Tie-Breaker Sesi | P0 | M | `T-007` | `lib/domain/scoring_engine.dart` |
| `T-009` | M1 | Bank Kata 10 Kategori / 300 Pasang & Anti-Pengulangan | P0 | M | `T-006` | `assets/data/word_bank.json`, `lib/domain/word_bank/` |
| `T-010` | M1 | Suite Unit Test Domain 100%, QA 300 Pasang & Copy Lint | P0 | S | `T-007`, `T-008`, `T-009` | `test/domain/`, `test/qa/` |
| `T-011` | M2 | Token Warna, Tipografi & Fallback Variable Font API 24-25 | P0 | M | `T-004` | `lib/core/theme/` |
| `T-012` | M2 | Komponen UI Dasar, Sheet & Layout Adaptif 320-600 dp | P0 | M | `T-011` | `lib/core/widgets/` |
| `T-013` | M2 | Widget Kartu Rahasia Sculpted (`secret-sleeve.svg`) | P0 | M | `T-011` | `lib/features/secret_card/widgets/` |
| `T-014` | M2 | Widget Identitas 5 Peran, Badge Status & Ornamen Gotik | P1 | S | `T-011`, `T-012` | `lib/core/widgets/role_*` |
| `T-015` | M3 | Persistensi Lokal Drift (Sesi, Ronde Aktif & Kata Terpakai) | P0 | M | `T-006`, `T-009` | `lib/data/db/` |
| `T-016` | M3 | Routing GoRouter, Splash & Home | P0 | S | `T-012`, `T-015` | `P01`, `P02`, `P03`, `lib/app/router.dart` |
| `T-017` | M3 | Panduan Cara Bermain (Alur & 5 Peran) | P1 | S | `T-012`, `T-014`, `T-016` | `P04`, `P05`, `lib/features/guide/` |
| `T-018` | M3 | Setup Daftar Pemain & Urutan Duduk | P0 | M | `T-006`, `T-015`, `T-016` | `P07`, `P08`, `lib/features/setup/players/` |
| `T-019` | M3 | Setup Komposisi Peran, Kategori & Timer | P0 | M | `T-006`, `T-009`, `T-018` | `P09`, `P10`, `P11`, `lib/features/setup/` |
| `T-020` | M4 | Proteksi Privasi (`FLAG_SECURE`, Tirai `P06` & Kunci Back) | P0 | M | `T-013`, `T-015`, `T-019` | `P06`, `android/.../MainActivity.kt`, `lib/core/privacy/` |
| `T-021` | M4 | Alur Oper HP & Pembagian Kartu Rahasia | P0 | L | `T-013`, `T-020` | `P17`, `P18`, `P19`, `P20`, `P21`, `P22` |
| `T-022` | M4 | Meja Main, Pembicara Pertama, Timer & Batal Ronde | P0 | M | `T-007`, `T-015`, `T-021` | `P23`, `P24`, `P25`, `P41`, `lib/features/table/` |
| `T-023` | M4 | Pemilihan Pemain Gugur & Reveal Peran Standar | P0 | M | `T-007`, `T-022` | `P26`, `P27`, `P28`, `P29`, `P30` |
| `T-024` | M4 | Alur Efek Khusus Reaper & Jester | P0 | M | `T-007`, `T-023` | `P31`, `P32`, `P33`, `P34`, `P35` |
| `T-025` | M4 | Layar Kemenangan Peran & Ringkasan Hasil Ronde | P0 | M | `T-008`, `T-024` | `W01`, `W02`, `W03`, `W04`, `P36`, `P37`, `P38` |
| `T-026` | M4 | Papan Skor Sesi, Reset Sesi & Lanjut Ronde | P0 | M | `T-008`, `T-015`, `T-025` | `P39`, `P40`, `P42`, `lib/features/scoring/` |
| `T-027` | M5 | Integrasi Google Play Billing & Cache Entitlement Offline | P0 | L | `T-015` | `lib/features/premium/data/` |
| `T-028` | M5 | Layar Paywall, Status Langganan & Pulihkan Pembelian | P0 | M | `T-016`, `T-027` | `P13`, `P14`, `P15`, `P16a`, `P16b` |
| `T-029` | M5 | Fallback Kategori saat Masa Aktif Premium Berakhir | P0 | S | `T-009`, `T-019`, `T-027` | `P12`, `lib/features/setup/category_timer/` |
| `T-030` | M6 | Audit Aksesibilitas, TalkBack, Reduced Motion & Skala 200% | P0 | M | `T-026`, `T-029` | `test/a11y/`, seluruh layar |
| `T-031` | M6 | Integration Test End-to-End & Skenario Tepi | P0 | M | `T-026`, `T-029` | `integration_test/` |
| `T-032` | M6 | Uji Perangkat Sungguhan (API 24-25 & 34-36) & Play Sandbox | P0 | M | `T-028`, `T-031` | Perangkat fisik / emulator |
| `T-033` | M6 | Hardening Rilis Android, R8, Signing & Budget Ukuran AAB | P0 | M | `T-005`, `T-031` | `android/app/build.gradle.kts`, `proguard-rules.pro` |
| `T-034` | M6 | Kesiapan Google Play Console, Data Safety & Closed Track | P0 | S | `T-032`, `T-033` | Play Console & artefak rilis |

---

## Milestone M0: Environment, Repo, CI & Asset Pipeline

### T-001: Setup Toolchain Android & Flutter di Linux
- **Milestone**: M0 | **Prioritas**: P0 | **Estimasi ukuran**: S
- **Depends on**: -
- **Layar / Modul**: Lingkungan pengembangan Linux (`./SETUP_GUIDE.md`)
- **Scope**:
  - Pasang JDK 17 (atau 21 sesuai kompatibilitas Gradle/AGP di [SETUP_GUIDE.md](./SETUP_GUIDE.md)), Android Command Line Tools, `platform-tools`, `platforms;android-36`, dan `build-tools;36.0.0`.
  - Pasang Flutter `3.50.x` (Dart `3.14.x`) dan ekspor variabel lingkungan `ANDROID_HOME`, `JAVA_HOME`, serta `PATH`.
  - Terima seluruh lisensi Android SDK (`flutter doctor --android-licenses`).
  - Siapkan minimal satu AVD emulator API 36 (dan API 24/25 untuk uji fallback font).
- **Acceptance Criteria**:
  - [ ] `flutter --version` melaporkan Flutter `3.50.x` dan Dart `3.14.x`.
  - [ ] `flutter doctor -v` tidak melaporkan error pada Android toolchain maupun lisensi.
  - [ ] `adb devices` mendeteksi emulator atau perangkat uji.
- **Verifikasi**: Jalankan `flutter --version && flutter doctor -v && sdkmanager --list_installed`.

### T-002: Bootstrap Proyek Flutter, Git & Konfigurasi Android
- **Milestone**: M0 | **Prioritas**: P0 | **Estimasi ukuran**: S
- **Depends on**: `T-001`
- **Layar / Modul**: `android/`, `lib/`, `pubspec.yaml`, `analysis_options.yaml`
- **Scope**:
  - Inisialisasi repositori Git di `/home/zsyhrn22/Workspace/Developments/hayooo` dengan `.gitignore` lengkap (termasuk eksklusi keystore dan `key.properties`).
  - Jalankan `flutter create --org id.hayooo --project-name hayooo --platforms android .` lalu sesuaikan `applicationId` ke `id.hayooo.app`, `minSdk = 24`, `targetSdk = 36`, `compileSdk = 36`.
  - Siapkan struktur direktori fitur sesuai [ARCHITECTURE.md](./ARCHITECTURE.md): `lib/app`, `lib/core`, `lib/features/{home,setup,game,scoring,premium,guide}`, `test/`.
  - Tambahkan dependensi inti dari [TECH_STACK.md](./TECH_STACK.md) (Riverpod, GoRouter, Drift, `flutter_svg`, `in_app_purchase`, lint ketat di `analysis_options.yaml`).
  - Aktifkan edge-to-edge Android di `MainActivity.kt` dan tema latar hitam `#0A0A0A` sejak *cold start*.
- **Acceptance Criteria**:
  - [ ] Proyek terbangun bersih tanpa file iOS/web/desktop yang tidak diperlukan.
  - [ ] `android/app/build.gradle.kts` menetapkan `minSdk = 24`, `targetSdk = 36`, dan `applicationId = "id.hayooo.app"`.
  - [ ] `flutter analyze` dan `flutter build apk --debug` lulus tanpa error.
- **Verifikasi**: Jalankan `flutter pub get && flutter analyze && flutter build apk --debug`.

### T-003: Baseline CI Pipeline & Quality Gates
- **Milestone**: M0 | **Prioritas**: P0 | **Estimasi ukuran**: S
- **Depends on**: `T-002`
- **Layar / Modul**: `.github/workflows/ci.yml` (atau skrip verifikasi lokal `scripts/ci_check.sh`)
- **Scope**:
  - Buat workflow CI yang berjalan pada setiap push dan pull request.
  - Tahapan wajib: cek format (`dart format --output=none --set-exit-if-changed .`), analisis statis (`flutter analyze --fatal-infos`), unit/widget test (`flutter test`), dan build APK debug.
  - Tambahkan skrip lokal `scripts/ci_check.sh` agar developer bisa menjalankan gate yang sama sebelum commit.
- **Acceptance Criteria**:
  - [ ] CI workflow memverifikasi format, lint, test, dan build debug APK.
  - [ ] Kegagalan pada salah satu tahap menghentikan pipeline dengan exit code non-nol.
  - [ ] `scripts/ci_check.sh` dapat dieksekusi langsung di mesin lokal.
- **Verifikasi**: Jalankan `bash scripts/ci_check.sh` dan pastikan exit code `0`.

### T-004: Impor Aset SVG, Font Variable + Fallback & Lisensi OFL
- **Milestone**: M0 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-002`
- **Layar / Modul**: `assets/svg/`, `assets/fonts/`, `assets/licenses/`, `pubspec.yaml`
- **Scope**:
  - Salin 59 aset SVG runtime dari `/home/zsyhrn22/Workspace/Designs/Hayooo/assets/` ke struktur `assets/svg/` (3 brand + 3 launcher, 5 peran, 10 kategori, 32 ikon UI, 3 kartu termasuk `secret-sleeve.svg`, `secret-face.svg`, `secret-backing.svg`, serta 3 ornamen; `play-store-icon.svg` hanya untuk store).
  - Salin font variable `Bricolage Grotesque` dan `DM Sans` beserta berkas lisensi SIL OFL 1.1 (`bricolage-grotesque-OFL.txt`, `dm-sans-OFL.txt`).
  - Sertakan berkas font statis fallback (`BricolageGrotesque-Bold.ttf`, `BricolageGrotesque-ExtraBold.ttf`, `DMSans-Regular/Medium/SemiBold/Bold.ttf`) untuk perangkat Android API 24-25.
  - Daftarkan seluruh aset dan font di `pubspec.yaml` serta buat konstanta path aset terpusat (`lib/core/assets/app_assets.dart`).
- **Acceptance Criteria**:
  - [ ] Seluruh 59 berkas SVG runtime terdaftar dan terverifikasi eksis lewat unit test aset.
  - [ ] Font variable dan statis fallback terdaftar rapi di `pubspec.yaml` beserta lisensi OFL di bundel aplikasi.
  - [ ] Tidak ada path aset *hardcoded* tersebar di luar `app_assets.dart`.
- **Verifikasi**: Jalankan `flutter test test/core/app_assets_test.dart` untuk memastikan seluruh path aset dapat dimuat lewat `rootBundle`.

### T-005: Optimasi 9 Ilustrasi Aktif ke WebP & Ikon Launcher
- **Milestone**: M0 | **Prioritas**: P1 | **Estimasi ukuran**: M
- **Depends on**: `T-004`
- **Layar / Modul**: `assets/images/`, `android/app/src/main/res/mipmap-*/`, `drawable/`
- **Scope**:
  - Konversi 9 ilustrasi PNG aktif (`home-night-table`, `how-to-peek`, `jester-win`, `premium-deck`, `reaper-pull`, `mortal-win`, `vampire-win`, `phantom-win`, `reaper-win`; `phantom-blank.png` adalah arsip desain dan tidak dibundel karena `P21` merender slot putus-putus) menjadi WebP dengan kanal alfa terjaga (kualitas 82-88, dimensi disesuaikan maksimal 1024-1200 px tanpa mengorbankan ketajaman garis cetak kayu).
  - Pasang adaptive launcher icon Android API 26+ (`launcher-background`, `launcher-foreground`), monochrome icon API 33+ (`launcher-monochrome`), dan mipmap fallback (`mdpi`..`xxxhdpi`) dari `app-icon-master.png`.
- **Acceptance Criteria**:
  - [ ] Total ukuran 9 ilustrasi WebP `<= 3 MB` tanpa artefak pinggiran alfa di atas latar `#0A0A0A`.
  - [ ] Ikon launcher tampil rapi di home screen Android API 24-25 (legacy), API 26+ (adaptive), dan API 33+ (themed monochrome).
  - [ ] Tidak ada berkas PNG mentah maupun `phantom-blank.png` yang ikut terbundel ke APK/AAB.
- **Verifikasi**: Cek total ukuran dengan `du -ch assets/images/*.webp` dan inspeksi visual di emulator Android.

---

## Milestone M1: Core Domain Engine & Word Bank

### T-006: Model Domain & Validator Komposisi Peran
- **Milestone**: M1 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-002`
- **Layar / Modul**: `lib/domain/models/`, `lib/domain/composition_validator.dart`
- **Scope**:
  - Definisikan model immutable: `Role` (`mortal`, `vampire`, `phantom`, `jester`, `reaper`), `Faction` (`good`, `infiltrator`, `neutral`), `Player`, `RoleComposition`, `ValidationIssue`.
  - Implementasikan generator preset rekomendasi untuk `3-10` pemain sesuai tabel `GAME_RULES.md`, plus rumus otomatis untuk `> 10` pemain (tahan opsional di `1`, tambah `+1 Vampire` tiap kelipatan 3-4 pemain tambahan, sisanya `Mortal`).
  - Implementasikan validator komposisi: `Mortal = Total - (V + P + J + R)`, tolak `Total < 3`, `Vampire < 1`, tiap opsional `> 1`, `Mortal < 2`, dan `Mortal <= Vampire`. Kembalikan alasan bahasa Indonesia singkat untuk kontrol yang dikunci.
- **Acceptance Criteria**:
  - [ ] Seluruh preset `3, 4, 5, 6, 7, 8, 9, 10, 12, 15` pemain menghasilkan komposisi valid dan cocok dengan `GAME_RULES.md`.
  - [ ] Setiap kombinasi tidak valid mengembalikan kode error dan keterangan yang jelas.
  - [ ] Tidak ada impor `package:flutter/...` di `lib/domain/`.
- **Verifikasi**: Jalankan `flutter test test/domain/composition_validator_test.dart`.

### T-007: State Machine Ronde, Pembagian Kartu & Efek Eliminasi
- **Milestone**: M1 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-006`
- **Layar / Modul**: `lib/domain/game_engine.dart`
- **Scope**:
  - Implementasikan pembuatan ronde baru dengan RNG yang dapat di-seed (deterministik untuk pengujian): pengacakan peran ke daftar pemain, pengacakan arah pasangan kata (`Kata A` atau `Kata B` menjadi kata asli), dan penentuan pembicara pertama secara acak dari pemain aktif selain `Phantom` (jika `Phantom` aktif).
  - Implementasikan transisi fase ronde: `dealing` (oper kartu 1 kali per pemain, tidak bisa mundur ke pemain sebelumnya) -> `table` -> `eliminating` -> `reaperSelect` (jika Reaper dipilih meja) -> `finished`.
  - Implementasikan efek eliminasi dan urutan cek kondisi selesai:
    1. `Jester` dipilih meja -> Jester menang sendiri.
    2. Semua `Vampire` dan `Phantom` gugur -> Kubu Baik menang.
    3. Pemain aktif tersisa `<= 2` dan masih ada penyusup -> Kubu Penyusup menang.
  - Tangani seluruh interaksi khusus: Reaper tarik Phantom (langsung gugur tanpa tebakan), Reaper tarik Jester (gugur biasa, bukan menang), Reaper dipilih saat sisa 3 pemain (tarikan menentukan pemenang sebelum cek selesai), dan pembatalan ronde (ganti pasangan kata baru tanpa mengubah skor sesi).
- **Acceptance Criteria**:
  - [ ] Phantom tidak pernah terpilih sebagai pembicara pertama selama ada pemain non-Phantom.
  - [ ] Mortal dan Vampire memiliki struktur informasi kartu awal tanpa label peran; Phantom tanpa kata/kategori; Jester melihat kata Mortal atau Vampire hasil undian + label peran. Reaper melihat kata asli + label peran.
  - [ ] Seluruh 5 kasus interaksi khusus pada `GAME_RULES.md` menghasilkan status pemenang yang tepat.
- **Verifikasi**: Jalankan `flutter test test/domain/game_engine_test.dart`.

### T-008: Mesin Skor, Bonus Performa & Tie-Breaker Sesi
- **Milestone**: M1 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-007`
- **Layar / Modul**: `lib/domain/scoring_engine.dart`
- **Scope**:
  - Hitung skor menang dasar: Mortal `+100`, Reaper `+100`, Vampire `+150`, Phantom `+180`, Jester `+200` (pihak kalah `0`; pemenang tetap dapat penuh meski gugur lebih dulu).
  - Hitung bonus performa saat Kubu Baik atau Kubu Penyusup menang. Saat Jester menang, hanya Jester mendapat 200 dan seluruh bonus ronde bernilai 0.
    - Bertahan Vampire `+20` per pilihan meja (maks `+80`), dihitung jika masih aktif setelah pilihan meja dan efek Reaper selesai.
    - Bertahan Phantom `+30` per pilihan meja (maks `+120`), ketentuan sama.
    - Menang bersih Kubu Baik `+40` (Mortal dan Reaper, bila tidak ada Mortal/Reaper yang gugur).
    - Tarikan akurat Reaper `+50` (menarik Vampire atau Phantom).
    - Gagalkan Jester Reaper `+30` (menarik Jester).
  - Implementasikan agregasi papan skor sesi lintas ronde dan pengurutan tie-break: total skor tertinggi -> jumlah kemenangan terbanyak -> total bonus performa tertinggi -> peringkat seri bersama.
- **Acceptance Criteria**:
  - [ ] Seluruh simulasi nilai pada `GAME_RULES.md` (skenario 7 pemain, 5 pemain, dan 3 pemain) menghasilkan angka persis sama.
  - [ ] Rincian skor disembunyikan selama ronde berjalan dan baru dipublikasikan saat status ronde `finished`.
  - [ ] Pengurutan tie-break menangani kasus seri penuh dengan nomor peringkat bersama yang benar.
- **Verifikasi**: Jalankan `flutter test test/domain/scoring_engine_test.dart`.

### T-009: Bank Kata 10 Kategori / 300 Pasang & Anti-Pengulangan
- **Milestone**: M1 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-006`
- **Layar / Modul**: `assets/data/word_bank.json`, `lib/domain/word_bank/`
- **Scope**:
  - Konversi seluruh 10 kategori dan 300 pasangan kata dari `WORD_LIST.md` ke `assets/data/word_bank.json` dengan ID stabil, nama kategori, akses (`free` untuk 6 kategori = 180 pasang; `premium` untuk 4 kategori = 120 pasang), `wordA`, `wordB`, dan `difficulty` (disimpan sebagai metadata untuk v2, tidak difilter di v1).
  - Implementasikan pemilihan pasangan kata berdasarkan pilihan kategori (1 kategori, beberapa, semua terbuka, atau `Acak`) dengan penyaringan akses Gratis/Premium.
  - Implementasikan mekanisme anti-pengulangan per sesi: pasangan yang sudah dipakai tidak muncul lagi sampai seluruh stok kategori terpilih habis, lalu reset pool secara otomatis.
  - Implementasikan resolusi fallback kategori saat Premium berakhir (pertahankan kategori Gratis terpilih; jika kosong, jatuh ke `Acak` dari kategori Gratis).
- **Acceptance Criteria**:
  - [ ] Tepat 10 kategori (6 Gratis, 4 Premium) dan 300 pasangan kata (30 per kategori).
  - [ ] `Acak` tidak pernah mengambil pasangan dari kategori Premium yang terkunci.
  - [ ] Pengambilan 30 pasangan berturut-turut dalam 1 kategori menghasilkan 30 pasangan unik sebelum mengulang.
- **Verifikasi**: Jalankan `flutter test test/domain/word_bank_test.dart`.

### T-010: Suite Unit Test Domain 100%, QA 300 Pasang & Copy Lint
- **Milestone**: M1 | **Prioritas**: P0 | **Estimasi ukuran**: S
- **Depends on**: `T-007`, `T-008`, `T-009`
- **Layar / Modul**: `test/domain/`, `test/qa/word_bank_qa_test.dart`, `test/qa/copy_lint_test.dart`, `lib/core/copy/app_strings.dart`
- **Scope**:
  - Pastikan cakupan unit test `lib/domain/` mencapai 100% baris dan cabang penting.
  - Tulis `word_bank_qa_test.dart`: validasi 300 pasangan tidak kosong, tidak ada `wordA == wordB` (case-insensitive), tidak ada pasangan duplikat lintas kategori, panjang teks wajar untuk layar 320 dp, dan distribusi 6 Gratis / 4 Premium tepat.
  - Buat `lib/core/copy/app_strings.dart` untuk string UI baku dan tulis `copy_lint_test.dart` yang memverifikasi konsistensi istilah Indonesia (`gugur`, `oper`, `ronde`, `sesi`), melarang istilah campuran yang tidak konsisten (mis. "eliminasi" di label UI pemain, "pass HP"), dan melarang teks promosi di layar meja main.
- **Acceptance Criteria**:
  - [ ] `lcov` coverage untuk `lib/domain/` mencapai 100%.
  - [ ] `word_bank_qa_test.dart` dan `copy_lint_test.dart` lulus dan masuk pipeline CI.
- **Verifikasi**: Jalankan `flutter test --coverage test/domain test/qa` dan cek ringkasan `lcov`.

---

## Milestone M2: Theme, Design System & Shared Widgets

### T-011: Token Warna, Tipografi & Fallback Variable Font API 24-25
- **Milestone**: M2 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-004`
- **Layar / Modul**: `lib/core/theme/app_colors.dart`, `app_typography.dart`, `app_theme.dart`
- **Scope**:
  - Implementasikan seluruh token warna `DESIGN.md` (`#0A0A0A` background, `#181418` surface, `#25191F` surface-raised, `#31222C` surface-overlay, `#A94765` primary, `#762D44` card-cover, `#F6F1E7` card-face, warna status, dan 5 warna peran).
  - Implementasikan skala tipografi (`wordmark` 52/54, `secret-word` 48/52 dengan step-down 44 dan 36 untuk kata panjang, `reveal` 32/38, `headline` 26/32, `timer` 34/40 `tnum`, `title` 18/24, `body` 15/22, `button` 15.5/20, `label` 13.5/18, `caption` 12/16 `tnum`).
  - Terapkan deteksi Android SDK: pada API 26+, set `FontVariation('wght', ...)` dan `FontVariation('opsz', ...)` eksplisit untuk `Bricolage Grotesque` (menghindari default `96pt ExtraBold`); pada API 24-25, gunakan family font statis fallback agar bobot tetap akurat.
  - Konfigurasikan focus indicator 2 dp dengan offset 2 dp (`amber` di atas gelap, `card-cover` di atas krem).
- **Acceptance Criteria**:
  - [ ] Seluruh token warna, radius, spasi, dan durasi gerak cocok 1:1 dengan `DESIGN.md`.
  - [ ] Unit/widget test memverifikasi `FontVariation` eksplisit di API 26+ dan fallback family statis di API 24-25.
  - [ ] Angka timer dan skor menggunakan `FontFeature.tabularFigures()`.
- **Verifikasi**: Jalankan `flutter test test/core/theme/`.

### T-012: Komponen UI Dasar, Sheet & Layout Adaptif 320-600 dp
- **Milestone**: M2 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-011`
- **Layar / Modul**: `lib/core/widgets/`
- **Scope**:
  - Buat komponen standar: `HayoooPrimaryButton` (tinggi min 56 dp, radius 12 dp, state siap/ditekan/fokus/memuat dengan lebar terkunci/nonaktif `surface-disabled`), `HayoooOutlinedButton` (tinggi min 48 dp), `HayoooTextField` (tinggi min 56 dp, label tetap terlihat, pesan validasi dekat field), `HayoooStatusChip` (teks + ikon, radius 8 dp/pil), `HayoooModalSheet` (radius atas 24 dp, `scrim` `#000000B3`, hormati inset navigasi).
  - Buat `HayoooScaffold` yang menerapkan margin responsif (`16 dp` <360 dp, `24 dp` 360-599 dp, `32 dp` >=600 dp), pembatas lebar konten `480 dp` terpusat pada `>=600 dp`, jarak bar aksi bawah `16 dp` di atas inset navigasi/keyboard, dan latar hitam penuh di balik bilah sistem.
- **Acceptance Criteria**:
  - [ ] Semua kontrol interaktif memiliki target sentuh minimal `48x48 dp` dengan jarak antar-target `>= 8 dp`.
  - [ ] Tombol dalam state memuat mempertahankan lebar yang sama tanpa loncatan layout.
  - [ ] Tidak ada *RenderFlex overflow* pada lebar 320 dp dengan text scale 200%.
- **Verifikasi**: Jalankan `flutter test test/core/widgets/`.

### T-013: Widget Kartu Rahasia Sculpted (`secret-sleeve.svg`)
- **Milestone**: M2 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-011`
- **Layar / Modul**: `lib/features/secret_card/widgets/secret_card_deck.dart`
- **Scope**:
  - Bangun tumpukan kartu menggunakan `secret-backing.svg`, `secret-face.svg` (kertas krem `#F6F1E7`), dan `secret-sleeve.svg` (sampul merah anggur `#762D44`) dengan pegangan tarik selebar 36-44 dp (area sentuh `>= 48x48 dp`).
  - Implementasikan interaksi tarik ke atas: penutup mengikuti jari; saat mengintip di bawah ambang (`30%` jarak gerak, dibatasi `72-120 dp`), bagian kertas yang terlihat hanya kertas kosong tanpa kata/peran; lepas di bawah ambang akan menutup kembali (`140 ms`).
  - Implementasikan alternatif ketuk satu kali pada area yang sama untuk membuka penuh (`260-300 ms`, kurva perlambatan halus) agar memenuhi WCAG 2.2 *Dragging Movements*.
  - Hormati `MediaQuery.disableAnimations` (*reduced motion*): gunakan pergantian langsung / fade singkat `0 ms` tanpa mengubah aturan kapan konten terlihat.
  - Terapkan semantik TalkBack: label `Buka kartu` saat tertutup, dan pastikan isi kata tidak diumumkan otomatis saat giliran berpindah sebelum pengguna sengaja membuka dan memfokuskan isi.
- **Acceptance Criteria**:
  - [ ] Tarikan `< 72 dp` tidak pernah merender kata rahasia atau label peran di widget tree yang terlihat.
  - [ ] Ketuk sekali membuka kartu dengan hasil identik seperti tarikan melewati ambang.
  - [ ] Tinggi kartu, sampul, posisi pegangan, dan durasi gerak identik untuk kelima peran.
  - [ ] Mode *reduced motion* dan label TalkBack terverifikasi di widget test.
- **Verifikasi**: Jalankan `flutter test test/features/secret_card/secret_card_deck_test.dart`.

### T-014: Widget Identitas 5 Peran, Badge Status & Ornamen Gotik
- **Milestone**: M2 | **Prioritas**: P1 | **Estimasi ukuran**: S
- **Depends on**: `T-011`, `T-012`
- **Layar / Modul**: `lib/core/widgets/role_badge.dart`, `ornament_frame.dart`
- **Scope**:
  - Buat widget `RoleBadge` dan `RoleCard` untuk 5 peran (Mortal `#F6F1E7`, Vampire `#CA738B`, Phantom `#C8BCE9`, Jester `#E9B949`, Reaper `#A7CDD7`) yang selalu memadukan ikon SVG peran + teks nama peran (tidak hanya warna).
  - Buat wrapper ornamen opsional (`pointed-frame.svg`, `result-seal.svg`, `table-orbit.svg`) dengan `ExcludeSemantics` agar tidak mengganggu pembaca layar.
- **Acceptance Criteria**:
  - [ ] Kelima peran tampil dengan ikon, warna aksen, dan kontras teks `>= 4,5:1`.
  - [ ] Semua elemen dekoratif diberi `ExcludeSemantics`.
- **Verifikasi**: Jalankan `flutter test test/core/widgets/role_badge_test.dart`.

---

## Milestone M3: Persistence, Routing, Home, Guide & Setup Flow

### T-015: Persistensi Lokal Drift (Sesi, Ronde Aktif & Kata Terpakai)
- **Milestone**: M3 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-006`, `T-009`
- **Layar / Modul**: `lib/data/db/` (`app_database.dart`, tabel & DAO)
- **Scope**:
  - Rancang skema Drift sesuai [ARCHITECTURE.md](./ARCHITECTURE.md): tabel `sessions`, `session_players` (termasuk `seat_order` dan akumulasi skor/menang/bonus), `active_rounds` (snapshot state ronde aktif termasuk indeks oper kartu, pemain gugur, status Reaper, timer), `used_word_pairs` (untuk anti-pengulangan per sesi), dan `entitlement_cache` (untuk M5).
  - Implementasikan `SessionRepository` untuk memuat, menyimpan, memperbarui tiap transisi ronde secara atomik, dan mereset sesi.
- **Acceptance Criteria**:
  - [ ] Menutup paksa aplikasi pada fase setup, oper kartu, meja main, atau pemilihan Reaper lalu membuka kembali memulihkan state yang persis sama.
  - [ ] Daftar pemain, urutan duduk, komposisi peran, dan kategori terakhir tetap tersimpan untuk ronde berikutnya.
  - [ ] Reset sesi menghapus skor dan riwayat kata terpakai sesi aktif tanpa merusak cache langganan.
- **Verifikasi**: Jalankan `flutter test test/data/db/session_repository_test.dart` (menggunakan `NativeDatabase.memory()`).

### T-016: Routing GoRouter, Splash & Home (`P01`, `P02`, `P03`)
- **Milestone**: M3 | **Prioritas**: P0 | **Estimasi ukuran**: S
- **Depends on**: `T-012`, `T-015`
- **Layar / Modul**: `P01`, `P02`, `P03`, `lib/app/router.dart`, `lib/features/home/`
- **Scope**:
  - Definisikan rute terstruktur di `GoRouter` untuk seluruh 47 layar dengan redirect guard (mis. rute Premium tidak dapat dibuka saat ronde sedang aktif).
  - Bangun `P01 Splash` (lockup Hayooo di atas `#0A0A0A`, inisialisasi DB & bank kata singkat).
  - Bangun `P02 Home · Sesi Baru` (wordmark, ilustrasi `home-night-table.webp`, CTA utama `Mulai main`, tautan `Cara bermain`, `Papan skor`, `Premium`).
  - Bangun `P03 Home · Sesi Aktif` (kartu ringkasan sesi berjalan: jumlah pemain & ronde, CTA utama `Lanjut main` langsung ke fase terakhir, aksi sekunder `Mulai sesi baru` / `Papan skor` / `Cara bermain` / `Premium`).
- **Acceptance Criteria**:
  - [ ] Home otomatis menampilkan `P02` bila tidak ada sesi aktif dan `P03` bila ada sesi/ronde tersimpan.
  - [ ] Mengetuk `Lanjut main` mengarahkan tepat ke layar fase terakhir yang tersimpan di Drift.
  - [ ] Tautan Premium dinonaktifkan/disembunyikan saat ronde sedang berlangsung sesuai aturan.
- **Verifikasi**: Jalankan `flutter test test/features/home/home_screen_test.dart`.

### T-017: Panduan Cara Bermain (`P04`, `P05`)
- **Milestone**: M3 | **Prioritas**: P1 | **Estimasi ukuran**: S
- **Depends on**: `T-012`, `T-014`, `T-016`
- **Layar / Modul**: `P04`, `P05`, `lib/features/guide/`
- **Scope**:
  - Bangun `P04 Cara Bermain · Alur` dengan ilustrasi `how-to-peek.webp`, langkah ringkas (persiapan, oper kartu 1 kali, clue, diskusi, pilih yang gugur, syarat selesai), saran mulai dengan preset + 1 putaran clue, contoh clue untuk `Lontong` dan `Ketupat` ("pendamping opor"), serta tips timer opsional.
  - Bangun `P05 Cara Bermain · 5 Peran` berisi ringkasan 5 peran (ikon, kubu, informasi awal, aksi, syarat menang) dan aturan anti-curang di meja.
  - Navigasi tab/segment yang mulus antara `Alur` dan `5 Peran`, hanya diakses di luar ronde.
- **Acceptance Criteria**:
  - [ ] Seluruh isi panduan pada `FEATURES.md` #18 dan `GAME_RULES.md` tersaji ringkas dan dapat digulir penuh pada skala teks 200%.
  - [ ] Contoh clue `Lontong` / `Ketupat` ("pendamping opor") tampil akurat.
- **Verifikasi**: Jalankan `flutter test test/features/guide/guide_screen_test.dart`.

### T-018: Setup Daftar Pemain & Urutan Duduk (`P07`, `P08`)
- **Milestone**: M3 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-006`, `T-015`, `T-016`
- **Layar / Modul**: `P07`, `P08`, `lib/features/setup/players/`
- **Scope**:
  - Bangun `P07 Setup Pemain`: tambah pemain, ubah nama inline/sheet, hapus pemain, dan atur urutan duduk dengan `ReorderableListView` (ikon `reorder`) ditambah kontrol aksesibel naik/turun untuk TalkBack.
  - Tangani validasi input: tolak nama kosong ("Masukkan nama pemain") dan nama duplikat (trim & case-insensitive), tampilkan pesan validasi tepat di dekat field, dan tempatkan bar aksi di atas keyboard.
  - Bangun state `P08 Setup Pemain · Minimal 3`: saat jumlah pemain `< 3`, tombol lanjut nonaktif (`surface-disabled`) dengan keterangan "Butuh minimal 3 pemain" di dekat kontrol.
- **Acceptance Criteria**:
  - [ ] Urutan duduk tersimpan ke Drift dan menentukan urutan oper kartu pada ronde.
  - [ ] Nama panjang (mis. 24+ karakter) tidak menyebabkan overflow di lebar 320 dp.
  - [ ] Pengguna tidak bisa melangkah ke `P09` jika pemain `< 3`.
- **Verifikasi**: Jalankan `flutter test test/features/setup/players_setup_test.dart`.

### T-019: Setup Komposisi Peran, Kategori & Timer (`P09`, `P10`, `P11`)
- **Milestone**: M3 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-006`, `T-009`, `T-018`
- **Layar / Modul**: `P09`, `P10`, `P11`, `lib/features/setup/`
- **Scope**:
  - Bangun `P09 Setup Peran · Preset`: tampilkan preset rekomendasi otomatis sesuai jumlah pemain (`3-10+`), tombol cepat kembalikan ke preset, dan stepper/toggle untuk mengatur `Vampire`, `Phantom`, `Jester`, `Reaper` sementara `Mortal` dihitung otomatis.
  - Bangun `P10 Setup Peran · Error Custom`: tampilkan pesan status `error-container` saat komposisi melanggar aturan (`Mortal < 2`, `Mortal <= Vampire`, `Vampire < 1`) dan nonaktifkan tombol lanjut sampai valid.
  - Bangun `P11 Setup Kategori & Timer`: grid 2 kolom (jatuh ke 1 kolom jika sempit/teks besar) untuk 10 kategori dengan ikon masing-masing, opsi `Acak`, pilih 1/banyak/semua kategori terbuka, label `Premium` + ikon gembok pada 4 kategori terkunci (ketuk membuka `P13` di luar ronde), serta pemilih **Timer jawab clue** (`Mati`, `10 detik`, `15 detik`, `20 detik`).
- **Acceptance Criteria**:
  - [ ] Mengubah jumlah pemain di `P07` otomatis menyesuaikan atau memvalidasi ulang komposisi di `P09`.
  - [ ] Kategori Premium terkunci tetap terbaca, tidak bisa dicentang, dan tidak ikut masuk pool `Acak`.
  - [ ] Mengetuk `Mulai bagi kartu` membuat ronde baru di Drift dan membuka `P17`.
- **Verifikasi**: Jalankan `flutter test test/features/setup/roles_and_category_setup_test.dart`.

---

## Milestone M4: Secret Card Pass-and-Play, Table, Elimination, Results & Scoreboard

### T-020: Proteksi Privasi (`FLAG_SECURE`, Tirai `P06` & Kunci Back)
- **Milestone**: M4 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-013`, `T-015`, `T-019`
- **Layar / Modul**: `P06`, `android/.../MainActivity.kt`, `lib/core/privacy/privacy_guard.dart`
- **Scope**:
  - Buat MethodChannel Android untuk mengaktifkan/menonaktifkan `WindowManager.LayoutParams.FLAG_SECURE` saat rute sensitif (`P17-P22`) aktif, dan melepasnya saat keluar dari fase kartu rahasia (agar tidak bentrok dengan Play Billing sheet).
  - Bangun `P06 Tirai Privasi Background` yang langsung menutup layar saat `AppLifecycleState` berpindah ke `inactive` / `paused` / `hidden` selama fase kartu rahasia; saat kembali (`resumed`), pastikan kartu dalam keadaan tertutup pada giliran pemain yang tepat.
  - Pasang `PopScope(canPop: false)` pada `P17-P22`: tombol/gestur Kembali Android menutup kartu yang sedang terbuka atau menawarkan dialog keluar ke setup/batal ronde tanpa pernah membuka kartu pemain sebelumnya.
- **Acceptance Criteria**:
  - [ ] Screenshot dan pratinjau Recent Apps diblokir (`FLAG_SECURE`) selama fase kartu rahasia.
  - [ ] Saat app kembali dari latar belakang, kata rahasia tidak pernah langsung terbuka.
  - [ ] Gestur Kembali Android tidak bisa dipakai untuk mengintip kartu pemain sebelumnya.
- **Verifikasi**: Jalankan `flutter test test/core/privacy/privacy_guard_test.dart` dan uji manual di emulator (Recent Apps + tombol Back).

### T-021: Alur Oper HP & Pembagian Kartu Rahasia (`P17` - `P22`)
- **Milestone**: M4 | **Prioritas**: P0 | **Estimasi ukuran**: L
- **Depends on**: `T-013`, `T-020`
- **Layar / Modul**: `P17`, `P18`, `P19`, `P20`, `P21`, `P22`, `lib/features/secret_card/`
- **Scope**:
  - Implementasikan seluruh alur oper 1 kali berurutan sesuai posisi duduk:
    - `P17 Oper HP · Tertutup`: nama pemain giliran sekarang, nomor urutan oper (mis. `2 dari 7`), dan petunjuk `Tarik ke atas atau ketuk`.
    - `P18 Oper HP · Mengintip (112 dp)`: tarikan sebagian menampilkan kertas krem kosong tanpa isi.
    - `P19 Terbuka · Mortal / Vampire`: tampilkan kata (asli atau mirip) saja tanpa label peran.
    - `P20 Terbuka · Reaper`: tampilkan kata asli + label. Pada varian Jester, tampilkan kata hasil undian + label.
    - `P21 Terbuka · Phantom`: tampilkan label `Phantom` + ikon tanpa kata dan tanpa kategori.
    - `P22 Kartu Terakhir · Mulai Main`: tombol aksi berubah dari `Oper` menjadi `Mulai main`.
  - Pastikan tombol `Oper` baru muncul setelah penutup selesai membuka penuh, dan saat diketuk kartu menutup terlebih dahulu (`140 ms`) sebelum nama pemain berikutnya tampil.
  - Simpan progres indeks pemain yang sudah melihat kartu di Drift agar kill-app tidak mengizinkan pemain sebelumnya mengintip ulang.
- **Acceptance Criteria**:
  - [ ] Semua 5 peran menampilkan informasi awal sesuai tabel `GAME_RULES.md`.
  - [ ] Nama kategori pasangan kata tidak muncul di layar mana pun pada `P17-P22`.
  - [ ] Setelah pemain terakhir mengetuk `Mulai main`, ronde berpindah ke `table` dan tidak ada jalan kembali ke kartu rahasia.
- **Verifikasi**: Jalankan `flutter test test/features/secret_card/secret_card_flow_test.dart`.

### T-022: Meja Main, Pembicara Pertama, Timer & Batal Ronde (`P23`, `P24`, `P25`, `P41`)
- **Milestone**: M4 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-007`, `T-015`, `T-021`
- **Layar / Modul**: `P23`, `P24`, `P25`, `P41`, `lib/features/table/`
- **Scope**:
  - Bangun layar meja main dengan 3 state timer: `P23 Meja Main · Timer Aktif` (hitung mundur manual mulai/jeda/ulang dengan angka `tnum` 34 sp), `P24 Meja Main · Waktu Habis` (status peringatan jelas tanpa memaksa aksi), dan `P25 Meja Main · Timer Mati`.
  - Tampilkan banner pembicara pertama (non-Phantom), daftar pemain **Aktif**, dan daftar **Sudah gugur** beserta label peran mereka.
  - Sediakan CTA utama `Pilih yang gugur` dan tombol aksi sekunder `Batalkan ronde` yang membuka `P41 Sheet Batalkan Ronde`.
  - Saat batal ronde dikonfirmasi di `P41`, ambil pasangan kata baru dari bank kata, pertahankan skor ronde-ronde sebelumnya, dan mulai ulang pembagian kartu di `P17`.
- **Acceptance Criteria**:
  - [ ] Kata asli, kata mirip, kategori, peran pemain aktif, dan rincian skor ronde tetap terkunci (tidak muncul di meja main).
  - [ ] Timer berjalan akurat tanpa menggeser lebar teks (`tnum`) dan sepenuhnya dikendalikan manual oleh pemain.
  - [ ] Pembatalan ronde mempertahankan skor sesi dari ronde yang sudah selesai sebelumnya.
- **Verifikasi**: Jalankan `flutter test test/features/table/table_screen_test.dart`.

### T-023: Pemilihan Pemain Gugur & Reveal Peran Standar (`P26` - `P30`)
- **Milestone**: M4 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-007`, `T-022`
- **Layar / Modul**: `P26`, `P27`, `P28`, `P29`, `P30`, `lib/features/elimination/`
- **Scope**:
  - Bangun `P26 Pilih yang Gugur`: daftar hanya memuat pemain yang masih aktif; pemain gugur tidak dapat dipilih.
  - Bangun `P27 Sheet Konfirmasi Gugur`: konfirmasi nama pilihan meja sebelum status gugur dicatat ke engine dan Drift.
  - Bangun layar pengungkapan peran standar: `P28 Reveal · Mortal`, `P29 Reveal · Vampire`, dan `P30 Reveal · Phantom` (nama pemain, ikon + label peran, ornamen `pointed-frame.svg`, tanpa membuka kata/kategori/skor).
  - Setelah mengetuk lanjut, evaluasi kondisi selesai: kembali ke meja main (`P23`/`P25`) jika permainan lanjut, atau ke layar kemenangan (`W01-W04`) jika selesai.
- **Acceptance Criteria**:
  - [ ] Pemain yang sudah gugur tidak muncul sebagai opsi pilihan di `P26`.
  - [ ] Pengungkapan Phantom tidak menampilkan input tebakan kata.
  - [ ] Setelah konfirmasi di `P27`, state eliminasi tersimpan ke Drift sebelum animasi reveal selesai.
- **Verifikasi**: Jalankan `flutter test test/features/elimination/standard_elimination_test.dart`.

### T-024: Alur Efek Khusus Reaper & Jester (`P31` - `P35`)
- **Milestone**: M4 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-007`, `T-023`
- **Layar / Modul**: `P31`, `P32`, `P33`, `P34`, `P35`, `lib/features/elimination/special/`
- **Scope**:
  - Bangun `P31 Reveal · Reaper + Target`: tampilkan reveal Reaper bersama ilustrasi `reaper-pull.webp`, instruksi singkat bagi Reaper, dan daftar pemain aktif lain yang dapat ditarik.
  - Bangun `P32 Sheet Konfirmasi Reaper`: konfirmasi target tarikan Reaper.
  - Bangun `P33 Reveal · Target Ditarik`: tampilkan peran pemain yang ditarik Reaper (Mortal/Vampire/Phantom).
  - Bangun `P34 Jester Ditarik (Gugur Biasa)`: tampilan khusus ketika Reaper menarik Jester (menegaskan gugur biasa, bukan kemenangan Jester, tanpa selebrasi amber menang).
  - Bangun `P35 Jester Menang`: tampilkan saat Jester dipilih langsung oleh meja, dengan ilustrasi `jester-win.webp`, sorotan amber, dan tombol menuju `P38`.
- **Acceptance Criteria**:
  - [ ] `P34` (Jester ditarik Reaper) dan `P35` (Jester dipilih meja) memiliki perlakuan visual dan alur akhir yang berbeda sesuai `GAME_RULES.md`.
  - [ ] Reaper wajib memilih 1 target aktif sebelum pengecekan kondisi selesai dijalankan (termasuk saat tersisa 3 pemain).
  - [ ] Jika app ditutup saat di `P31`, membuka ulang app kembali ke pemilihan target Reaper.
- **Verifikasi**: Jalankan `flutter test test/features/elimination/special_roles_flow_test.dart`.

### T-025: Layar Kemenangan Peran & Ringkasan Hasil Ronde (`W01` - `W04`, `P36` - `P38`)
- **Milestone**: M4 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-008`, `T-024`
- **Layar / Modul**: `W01`, `W02`, `W03`, `W04`, `P36`, `P37`, `P38`, `lib/features/results/`
- **Scope**:
  - Bangun layar selebrasi kemenangan sesuai peran/kubu pemenang: `W01 Menang · Mortal` (`mortal-win.webp`), `W02 Menang · Vampire` (`vampire-win.webp`), `W03 Menang · Phantom` (`phantom-win.webp`), `W04 Menang · Reaper` (`reaper-win.webp`), dan alur dari `P35` untuk Jester.
  - Bangun layar ringkasan akhir ronde: `P36 Hasil · Kubu Penyusup`, `P37 Hasil · Kubu Baik (+40)` (menampilkan sorotan bonus menang bersih bila terpenuhi), dan `P38 Hasil · Jester Menang`.
  - Tampilkan seluruh informasi yang sebelumnya dikunci: `Kata Asli`, `Kata Mirip`, `Kategori`, daftar peran semua pemain, serta rincian skor dasar + bonus tiap pemain dengan angka `tnum`.
  - Sediakan CTA menuju `P39 Papan Skor Sesi` dan `Main lagi`.
- **Acceptance Criteria**:
  - [ ] Seluruh 4 ilustrasi kemenangan (`W01-W04`) dan 3 varian ringkasan hasil (`P36-P38`) terhubung tepat dengan hasil `GameEngine` dan `ScoringEngine`.
  - [ ] Rincian bonus (bertahan, menang bersih `+40`, tarikan akurat `+50`, gagalkan Jester `+30`) tampil transparan per pemain.
- **Verifikasi**: Jalankan `flutter test test/features/results/results_screen_test.dart`.

### T-026: Papan Skor Sesi, Reset Sesi & Lanjut Ronde (`P39`, `P40`, `P42`)
- **Milestone**: M4 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-008`, `T-015`, `T-025`
- **Layar / Modul**: `P39`, `P40`, `P42`, `lib/features/scoring/`
- **Scope**:
  - Bangun `P39 Papan Skor Sesi`: peringkat pemain berurut sesuai tie-breaker otomatis (total skor, jumlah menang, total bonus, seri bersama), info tie-break di podium `#1-#3`, jumlah ronde selesai, angka `tnum`, CTA utama `Main lagi` (mempertahankan daftar pemain, urutan duduk, komposisi peran, dan kategori terakhir), serta aksi sekunder `Reset sesi`.
  - Bangun `P40 Papan Skor · Kosong`: tampilan saat papan skor dibuka sebelum ada ronde yang selesai, lengkap dengan CTA `Mulai ronde pertama` (tanpa ikon).
  - Bangun `P42 Sheet Reset Sesi`: konfirmasi modal sebelum mengembalikan skor ke `0` dan menghapus riwayat kata terpakai di Drift (daftar pemain tetap tersimpan) lalu kembali ke `P02`.
- **Acceptance Criteria**:
  - [ ] Mengetuk `Main lagi` membawa pemain ke persiapan ronde berikutnya dengan konfigurasi sebelumnya sudah terisi dan skor sesi tetap terakumulasi.
  - [ ] Mengetuk konfirmasi di `P42` mereset skor ke `0` dan riwayat kata terpakai sambil mempertahankan daftar pemain, lalu mengembalikan Home ke `P02`.
- **Verifikasi**: Jalankan `flutter test test/features/scoring/scoreboard_screen_test.dart`.

---

## Milestone M5: Play Billing Premium & Offline Entitlement

### T-027: Integrasi Google Play Billing & Cache Entitlement Offline
- **Milestone**: M5 | **Prioritas**: P0 | **Estimasi ukuran**: L
- **Depends on**: `T-015`
- **Layar / Modul**: `lib/features/premium/data/`
- **Scope**:
  - Integrasikan `in_app_purchase` (Play Billing Android 8/9) untuk memuat detail SKU langganan Premium, memulai pembelian, melakukan *acknowledge* pembelian wajib, dan memulihkan pembelian (`restorePurchases`).
  - Simpan status entitlement Premium lokal di Drift (`entitlement_cache`) beserta stempel waktu verifikasi terakhir dan masa berlaku lokal agar 4 kategori Premium (120 pasang) tetap dapat dipakai offline selama masa aktif.
  - Terapkan pemeriksaan anomali jam dasar (deteksi waktu mundur) dan sinkronisasi diam-diam saat aplikasi dibuka dalam kondisi online di luar ronde.
  - Pastikan tidak ada data pribadi/akun dikirim ke server mana pun (murni Google Play Billing client-side sesuai [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md)).
- **Acceptance Criteria**:
  - [ ] Pembelian baru selalu diproses *acknowledge* agar tidak otomatis di-refund Google Play setelah 3 hari.
  - [ ] Mematikan internet setelah langganan terverifikasi tetap membuka 4 kategori Premium selama masa berlaku lokal.
  - [ ] Mock `InAppPurchase` memverifikasi seluruh transisi state: `unknown`, `free`, `active`, `expired`, `restoring`, `offlineError`.
- **Verifikasi**: Jalankan `flutter test test/features/premium/billing_repository_test.dart`.

### T-028: Layar Paywall, Status Langganan & Pulihkan Pembelian (`P13` - `P16b`)
- **Milestone**: M5 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-016`, `T-027`
- **Layar / Modul**: `P13`, `P14`, `P15`, `P16a`, `P16b`, `lib/features/premium/presentation/`
- **Scope**:
  - Bangun `P13 Paywall Premium`: ilustrasi `premium-deck.webp`, daftar jelas 4 kategori tambahan (120 pasangan kata: Hiburan & Digital, Emosi & Situasi, Tokoh, Negara), keterangan 1 langganan untuk seluruh meja di HP ini, harga dinamis dari Play Store, tombol berlangganan, dan tombol `Pulihkan langganan`.
  - Bangun `P14 Status · Aktif`: informasi akses aktif, tanggal pembaruan/berlaku, dan tautan buka halaman kelola langganan Google Play.
  - Bangun `P15 Status · Berakhir`: informasi masa berlaku berakhir dengan CTA berlangganan ulang dan penegasan 6 kategori Gratis tetap bebas dimainkan.
  - Bangun `P16a Pulihkan · Memeriksa` (tombol memuat lebar terkunci bertuliskan `Memulihkan langganan...`) dan `P16b Pulihkan · Offline` (pesan lugas saat perangkat tanpa internet).
  - Pastikan rute `P13-P16b` hanya bisa diakses di luar ronde aktif (bukan di meja main atau fase kartu rahasia).
- **Acceptance Criteria**:
  - [ ] Seluruh 5 layar (`P13`, `P14`, `P15`, `P16a`, `P16b`) mengikuti hierarki visual dan copy langsung dari `DESIGN.md`.
  - [ ] Saat `FLAG_SECURE` tidak aktif di luar ronde, Play Billing sheet muncul mulus tanpa kedipan tirai `P06`.
- **Verifikasi**: Jalankan `flutter test test/features/premium/premium_screens_test.dart`.

### T-029: Fallback Kategori saat Masa Aktif Premium Berakhir (`P12`)
- **Milestone**: M5 | **Prioritas**: P0 | **Estimasi ukuran**: S
- **Depends on**: `T-009`, `T-019`, `T-027`
- **Layar / Modul**: `P12`, `lib/features/setup/category_timer/`
- **Scope**:
  - Kunci status kategori ronde berjalan: jika langganan Premium berakhir saat ronde sedang berlangsung, ronde tetap selesai dengan kata dan skor yang sama tanpa gangguan.
  - Saat masuk persiapan ronde berikutnya: pertahankan kategori Gratis yang masih ada dalam pilihan pemain; jika seluruh kategori yang sebelumnya dipilih adalah Premium (semuanya kini terkunci), tampilkan layar/banner `P12 Kategori Fallback Premium` dan alihkan pilihan otomatis ke `Acak` dari 6 kategori Gratis.
- **Acceptance Criteria**:
  - [ ] Simulasi expiry di tengah ronde tidak memotong permainan dan tidak mengubah skor ronde berjalan.
  - [ ] Saat lanjut ke ronde berikutnya dengan pilihan sebelumnya murni kategori Premium, `P12` tampil dan kategori otomatis jatuh ke `Acak` (Gratis).
  - [ ] Jika sebelumnya memilih campuran Gratis + Premium, kategori Gratis tetap dipertahankan tanpa error.
- **Verifikasi**: Jalankan `flutter test test/features/setup/premium_fallback_test.dart`.

---

## Milestone M6: Hardening, A11y QA, Device Testing & Play Store Prep

### T-030: Audit Aksesibilitas, TalkBack, Reduced Motion & Skala 200%
- **Milestone**: M6 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-026`, `T-029`
- **Layar / Modul**: `test/a11y/`, seluruh 47 layar
- **Scope**:
  - Jalankan audit otomatis Flutter semantics (`androidTapTargetGuideline`, `textContrastGuideline`, `labeledTapTargetGuideline`) di layar kunci.
  - Verifikasi urutan fokus TalkBack di seluruh alur, terutama `P17-P22` (tidak ada pengumuman kata rahasia otomatis saat oper).
  - Verifikasi mode *reduced motion* pada kartu rahasia, sheet konfirmasi, dan transisi layar.
  - Verifikasi tata letak pada lebar `320`, `360`, `390`, dan `600 dp` dengan `textScaleFactor` `1.0`, `1.3`, dan `2.0` serta nama pemain panjang.
- **Acceptance Criteria**:
  - [ ] Seluruh test guideline aksesibilitas lulus tanpa pelanggaran target sentuh `< 48 dp` atau kontras `< 4,5:1`.
  - [ ] Tidak ada overflow atau teks terpotong tak terbaca pada skala 200% di lebar 320 dp.
  - [ ] Checklist TalkBack manual pada `P17-P22` dan `P23-P38` lulus 100%.
- **Verifikasi**: Jalankan `flutter test test/a11y/` dan lengkapi log uji TalkBack di perangkat/emulator.

### T-031: Integration Test End-to-End & Skenario Tepi
- **Milestone**: M6 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-026`, `T-029`
- **Layar / Modul**: `integration_test/`
- **Scope**:
  - Tulis integration test end-to-end sesuai [TESTING_STRATEGY.md](./TESTING_STRATEGY.md) yang menjalankan:
    1. Sesi 7 pemain lengkap (setup -> oper 7 kartu -> meja + timer -> eliminasi -> hasil -> papan skor -> `Main lagi` ronde 2 tanpa pengulangan kata).
    2. Skenario khusus: Reaper tarik Vampire (Kubu Baik menang), Reaper tarik Jester (`P34` gugur biasa), Jester dipilih meja (`P35` -> `P38`), dan pembatalan ronde (`P41`).
    3. Skenario pemulihan: simulasi restart aplikasi di tengah oper kartu, tengah meja, dan tengah pilihan Reaper.
    4. Skenario Premium berakhir di tengah ronde lalu fallback `P12` pada ronde berikutnya.
- **Acceptance Criteria**:
  - [ ] Seluruh skenario integration test lulus deterministik pada emulator Android API 36.
  - [ ] Tidak ada *memory leak* atau error uncaught di log selama 5 ronde beruntun.
- **Verifikasi**: Jalankan `flutter test integration_test/app_e2e_test.dart -d <emulator_id>`.

### T-032: Uji Perangkat Sungguhan (API 24-25 & 34-36) & Play Sandbox
- **Milestone**: M6 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-028`, `T-031`
- **Layar / Modul**: Perangkat fisik / emulator API 24-25 dan API 34-36
- **Scope**:
  - Uji tampilan font `Bricolage Grotesque` dan `DM Sans` pada Android API 24/25 (fallback statis) vs API 34-36 (variable font axes).
  - Uji keterbacaan di ruangan gelap dan ruangan terang dari jarak meja pada perangkat sungguhan.
  - Uji `FLAG_SECURE` (screenshot & Recent Apps), tirai `P06`, dan tombol/gestur Kembali di Android 14/15/16 (predictive back).
  - Uji Google Play Billing sandbox dengan akun license tester: pembelian baru, pembatalan, masa berlaku habis (tes percepatan 5 menit), pemulihan pembelian, dan peluncuran ulang dalam mode pesawat (offline).
- **Acceptance Criteria**:
  - [ ] Tidak ada cacat tipografi di API 24-25 dan tidak ada tabrakan edge-to-edge di API 34-36.
  - [ ] Seluruh skenario Play Billing sandbox tercatat lulus tanpa bug *acknowledge* atau kedipan `P06`.
- **Verifikasi**: Dokumentasikan hasil matriks uji perangkat (model, versi API, status lulus) pada catatan rilis internal.

### T-033: Hardening Rilis Android, R8, Signing & Budget Ukuran AAB
- **Milestone**: M6 | **Prioritas**: P0 | **Estimasi ukuran**: M
- **Depends on**: `T-005`, `T-031`
- **Layar / Modul**: `android/app/build.gradle.kts`, `android/app/proguard-rules.pro`, `AndroidManifest.xml`
- **Scope**:
  - Konfigurasikan `minifyEnabled = true`, `shrinkResources = true`, aturan ProGuard/R8 untuk Drift/SQLite dan Play Billing, serta simbol debug (`--obfuscate --split-debug-info`).
  - Konfigurasikan signing rilis berbasis `key.properties` di luar Git (untuk Play App Signing).
  - Audit `AndroidManifest.xml`: pastikan hanya izin minimal (`com.android.vending.BILLING`, `INTERNET` untuk Billing), `android:allowBackup="false"` atau aturan backup bersih sesuai [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md), tanpa SDK iklan/analitik.
  - Verifikasi ukuran berkas AAB rilis `<= 20 MB` dan lakukan *smoke test* APK yang diekstrak dari AAB (`bundletool`) di perangkat nyata.
- **Acceptance Criteria**:
  - [ ] `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` sukses tanpa error R8.
  - [ ] Ukuran AAB rilis `<= 20 MB`.
  - [ ] APK hasil ekstraksi `bundletool` berjalan normal tanpa crash refleksi/R8 pada Drift maupun Play Billing.
- **Verifikasi**: Jalankan `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols && ls -lh build/app/outputs/bundle/release/app-release.aab`.

### T-034: Kesiapan Google Play Console, Data Safety & Closed Track
- **Milestone**: M6 | **Prioritas**: P0 | **Estimasi ukuran**: S
- **Depends on**: `T-032`, `T-033`
- **Layar / Modul**: Google Play Console, `play-store-icon.png`, kebijakan privasi
- **Scope**:
  - Siapkan listing Google Play: ikon `512x512` (`play-store-icon.png`), feature graphic, screenshot perangkat nyata (minimal 4 layar kunci: Home, Kartu Rahasia, Meja Main, Hasil Ronde), deskripsi Bahasa Indonesia yang jujur (offline 1 HP, 6 kategori gratis, 4 kategori Premium).
  - Publikasikan halaman Kebijakan Privasi dan isi formulir **Data Safety** sesuai [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md) (tidak mengumpulkan data pribadi, tanpa akun, transaksi ditangani Google Play Billing).
  - Buat SKU langganan Premium di Play Console agar cocok dengan konstanta produk di `T-027`.
  - Unggah AAB rilis ke **Internal Test**, verifikasi Pre-Launch Report bebas crash/error aksesibilitas kritis, lalu promosikan ke **Closed Track** (siapkan minimal 12 tester selama 14 hari bila memakai akun developer personal).
- **Acceptance Criteria**:
  - [ ] Formulir Data Safety, Content Rating, dan Kebijakan Privasi disetujui tanpa peringatan merah.
  - [ ] AAB rilis terpasang dari jalur Internal Test di perangkat tester dan pembelian sandbox berjalan normal.
  - [ ] Checklist Closed Track siap untuk perekrutan dan pemantauan tester.
- **Verifikasi**: Verifikasi status rilis hijau di Google Play Console dan konfirmasi instalasi lewat tautan Internal Test.

---

## Backlog v2 (Di Luar Cakupan MVP v1)

Item berikut dipetakan dari `FEATURES.md` bagian 2 dan tidak boleh dicampur ke dalam tiket MVP v1 di atas.

| ID Backlog | Fitur v2 | Ringkasan Cakupan | Ketergantungan v1 |
| :--- | :--- | :--- | :--- |
| `V2-01` | Bank kata buatan sendiri | CRUD pasangan kata dan kategori lokal di Drift, ikut masuk pilihan setup dan anti-pengulangan. | `T-009`, `T-015`, `T-019` |
| `V2-02` | Filter level kesulitan | UI filter `Mudah`, `Sedang`, `Sulit`, `Campur` memanfaatkan field `difficulty` yang sudah disimpan di `word_bank.json`. | `T-009`, `T-019` |
| `V2-03` | Riwayat sesi sebelumnya | Simpan arsip sesi selesai, rekap pemenang, dan statistik performa pemain lintas sesi. | `T-015`, `T-026` |
| `V2-04` | Audio, *haptic* & animasi peran | Efek suara ringan, umpan balik getar opsional, dan animasi khusus saat reveal peran (tetap patuh *reduced motion*). | `T-013`, `T-024`, `T-025` |
| `V2-05` | Bagikan hasil skor | Ekspor teks/gambar ringkasan papan skor sesi siap kirim ke grup chat lewat Android Share Sheet. | `T-026` |
| `V2-06` | Ekspansi bank kata | Tambah hingga 50 pasangan per kategori serta paket kata bertema khusus untuk pelanggan Premium. | `T-009`, `T-027` |
