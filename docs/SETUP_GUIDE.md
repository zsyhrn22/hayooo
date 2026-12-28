# Panduan Setup Proyek Flutter (Linux)

Dokumen ini memandu penyiapan environment lokal sampai proyek Flutter **Hayooo** berhasil dibuat, dianalisis, dan diuji di `/home/zsyhrn22/Workspace/Developments/hayooo`.

Saat pengecekan awal di mesin ini (27 Desember 2026), hanya `git` yang terpasang. `flutter`, `dart`, `java`, `adb`, `gradle`, dan `ANDROID_HOME` belum ditemukan di `PATH` maupun di lokasi umum (`~/development`, `~/fvm`, `~/flutter`, `/opt/*`).

---

## 1. Prasyarat Toolchain

| Komponen | Versi Sasaran | Catatan |
| --- | --- | --- |
| Flutter SDK | `3.50.x` (stable, bundel Dart `3.14.x`) | Gunakan channel `stable` atau `fvm` agar versi tim terkunci |
| JDK | `17` (OpenJDK / Eclipse Temurin) | Wajib untuk Android Gradle Plugin & `keytool` |
| Android SDK | `compileSdk 36`, `targetSdk 36`, `minSdk 24` | Termasuk `platform-tools`, `build-tools;36.0.0`, `cmdline-tools;latest` |
| Git | Sistem (`/usr/bin/git`) | Sudah tersedia |
| Opsional: WebP tools | `cwebp` (`libwebp`) | Untuk mengompresi 10 ilustrasi master PNG sebelum masuk APK/AAB |

Konfirmasi dulu sebelum mulai build rilis:
- **`applicationId` / package name**: placeholder `id.hayooo.app` (cek ketersediaan domain/Play Console sebelum publikasi pertama karena tidak bisa diubah setelah rilis).

---

## 2. Instalasi Environment (Linux)

Langkah di bawah menggunakan instalasi manual di `$HOME/development` (tidak mengubah paket sistem di luar kebutuhan JDK/lib). Sesuaikan jika memilih Android Studio.

### A. Pasang paket sistem & JDK 17

```bash
sudo apt update
sudo apt install -y curl git unzip xz-utils zip libglu1-mesa openjdk-17-jdk webp
java -version
```

### B. Pasang Flutter stable

```bash
mkdir -p "$HOME/development"
# Unduh arsip Flutter stable terbaru dari https://docs.flutter.dev/get-started/install/linux/android
# Ekstrak ke "$HOME/development/flutter", lalu tambahkan ke ~/.bashrc atau ~/.zshrc:
```

Tambahkan baris berikut ke `~/.bashrc` (atau `~/.zshrc`):

```bash
export JAVA_HOME="/usr/lib/jvm/java-17-openjdk-amd64"
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$HOME/development/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
```

Muat ulang shell:

```bash
source ~/.bashrc
flutter --version
```

### C. Pasang Android Command-line Tools & SDK 36

1. Unduh Android command-line tools Linux dari halaman resmi Android Developers dan ekstrak ke `$HOME/Android/Sdk/cmdline-tools/latest/`.
2. Pasang komponen SDK yang dibutuhkan dan setujui lisensi:

```bash
sdkmanager --install "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter doctor --android-licenses
flutter doctor -v
```

Target: `[✓] Flutter`, `[✓] Android toolchain`, dan minimal satu perangkat Android fisik (atau emulator) siap dipakai untuk `flutter run`.

---

## 3. Inisialisasi Proyek & Git (Tiket `T-001`)

Jalankan dari parent folder agar `README.md` dan `docs/` yang sudah ada tidak tertimpa:

```bash
cd /home/zsyhrn22/Workspace/Developments/hayooo
flutter create --org id.hayooo --project-name hayooo --platforms android .
git init -b main
```

> Catatan: `--platforms android` menjaga repositori tetap fokus sesuai target v1. Target iOS/desktop bisa ditambah nanti bila dibutuhkan. Periksa hasil `flutter create` terhadap `README.md` yang sudah ada (jika `flutter create` menimpa `README.md`, kembalikan isi dari riwayat/edit ulang).

### Pastikan `.gitignore` aman sebelum commit pertama

Tambahkan baris berikut ke `.gitignore`:

```gitignore
# Keystore & signing (WAJIB tidak pernah masuk git)
android/key.properties
android/app/*.jks
android/app/*.keystore
*.p12

# Konfigurasi lokal & artefak build
android/local.properties
.env
.env.*
coverage/
*.apk
*.aab

# Output generated bila memutuskan tidak meng-commit (pilih satu kebijakan konsisten)
# *.g.dart
# *.freezed.dart
```

---

## 4. Instalasi Paket & Linting (Tiket `T-002`)

Instal melalui `flutter pub add` agar resolver memilih versi yang saling cocok dengan Dart `3.14.x` (lihat alasan tiap paket di [TECH_STACK.md](./TECH_STACK.md)):

```bash
# Runtime
flutter pub add flutter_riverpod go_router drift drift_flutter flutter_svg \
  in_app_purchase flutter_secure_storage intl freezed_annotation

# Dev / Codegen / Testing
flutter pub add --dev build_runner drift_dev freezed very_good_analysis mocktail
```

Commit `pubspec.lock` sejak awal karena proyek ini adalah aplikasi (bukan library) dan `pubspec.lock` menjamin build yang deterministik.

> Keputusan stack ([TECH_STACK.md](./TECH_STACK.md) `ADR-001` & `ADR-003`): gunakan Riverpod manual (`Notifier`/`AsyncNotifier` tanpa `riverpod_generator`/`riverpod_annotation`), dan batasi `freezed` untuk state/DTO UI jika dibutuhkan; domain game di `lib/features/game/domain/` tetap Dart murni tanpa dependensi eksternal.

---

## 5. Penempatan Aset dari Folder Desain (Tiket `T-004`)

Salin (jangan *move*, agar arsip desain tetap utuh) dari `/home/zsyhrn22/Workspace/Designs/Hayooo/assets/` ke proyek Flutter:

| Sumber Desain | Tujuan di Proyek Flutter | Keterangan |
| --- | --- | --- |
| `brand/*.svg`, `game/**/*.svg`, `icons/**/*.svg` | `assets/svg/...` | Dirender via `flutter_svg` |
| `illustrations/*.png` (kecuali `phantom-blank.png`) | `assets/images/*.webp` | Konversi ke WebP (`cwebp -q 88`) agar APK/AAB ramping; `phantom-blank.png` arsip desain |
| `android/res/font-v26/*.ttf` | `assets/fonts/` + `android/app/src/main/res/font-v26/` | Bundel offline `Bricolage Grotesque` & `DM Sans` beserta lisensi `licenses/*-OFL.txt` |
| `android/res/mipmap-*/*` | `android/app/src/main/res/mipmap-*` | Launcher icon PNG (`48–192 px`) dan adaptive XML (API 26+ & v33+ monochrome) |
| `android/res/drawable/hayooo_launcher_*.xml` | `android/app/src/main/res/drawable/` | Layer latar, depan, dan monochrome adaptive launcher |
| `WORD_LIST.md` (dikonversi ke JSON) | `assets/data/word_bank.json` | 10 kategori, 300 pasangan kata (tervalidasi oleh test QA) |

Daftar lengkap dan konvensi penamaan ada di [DESIGN_HANDOFF.md](./DESIGN_HANDOFF.md).

---

## 6. Template CI Minimal (`.github/workflows/ci.yml`, Tiket `T-005`)

Contoh workflow untuk menjaga kualitas setiap pull request:

```yaml
name: CI
on:
  pull_request:
  push:
    branches: [main]

jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true
      - run: flutter pub get --enforce-lockfile
      - run: dart format --output=none --set-exit-if-changed lib test
      - run: flutter analyze --fatal-infos
      - run: flutter test --coverage
      - run: flutter build appbundle --debug
```

*(Sesuaikan pin versi action dan Flutter SDK sesuai rilis yang terpasang saat `T-001` dijalankan.)*

---

## 7. Pemeriksaan Rutin Setelah Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format lib test
flutter analyze --fatal-infos
flutter test
flutter build appbundle --debug
```

Untuk build rilis (`--release`) dan konfigurasi keystore, ikuti panduan dan checklist keamanan di [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md).
