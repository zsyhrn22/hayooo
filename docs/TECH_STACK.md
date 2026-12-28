# Stack teknis Hayooo v1

Hayooo berjalan di satu HP Android. Pembagian kartu, pemilihan kata, pemulihan ronde, dan skor harus berfungsi sejak peluncuran pertama dalam mode pesawat. Hanya pembelian, pengelolaan, pemulihan, dan pemeriksaan langganan yang membutuhkan Google Play.

## Versi dan dependensi

Acuan Desember 2026 untuk Linux ini adalah Flutter stable `3.50.x` (`3.50.4` dengan Dart `3.14.4`). Saat pemeriksaan 27 Desember, `flutter`, `dart`, dan `java` belum terpasang. `ANDROID_HOME` belum disetel. Angka berikut adalah batas awal untuk resolver. Belum ada hasil build atau lockfile.

Pada `T-001`, ikuti [panduan setup](./SETUP_GUIDE.md), jalankan `flutter pub add` untuk paket aplikasi dan `flutter pub add --dev` untuk alat pengembangan. Catat versi SDK dan commit `pubspec.lock` hasil resolusi. Pada `T-002`, periksa kompatibilitas generator, lint, serta dependensi transitif. Jika ada konflik, sesuaikan batas versi bersama dan dokumentasikan alasannya. Hindari `dependency_overrides` permanen.

| Komponen | Acuan | Fungsi dan alasan | Lisensi, risiko, dan pemeriksaan |
| --- | --- | --- | --- |
| Flutter, Dart, `flutter_test`, `integration_test` | SDK di atas | UI Android, mesin Dart, uji widget dan perangkat | BSD-3-Clause. Kunci revisi SDK di CI dan tinjau pemberitahuan pihak ketiga. |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) | `^3.5.0` | State layar dan injeksi adapter melalui provider manual | MIT. Uji umur provider agar navigasi tidak membuang sesi. |
| [go_router](https://pub.dev/packages/go_router) | `^18.2.1` | Arahkan pengguna menurut fase tersimpan | BSD-3-Clause. Uji tautan langsung dan gestur Kembali setiap upgrade. |
| [drift](https://pub.dev/packages/drift) | `^2.35.4` | Transaksi SQLite untuk pemain, sesi, ronde, skor, dan stok kata | MIT. Uji migrasi dari skema rilis sebelumnya. |
| [drift_flutter](https://pub.dev/packages/drift_flutter) | `^0.3.1` | Buka basis data lokal di Android | MIT. Periksa asal biner SQLite, ABI, dan dukungan halaman 16 KB. |
| [flutter_svg](https://pub.dev/packages/flutter_svg) | `^2.6.0` | Render sampul kartu, ikon, dan ornamen lokal | MIT. Terima hanya SVG dari manifes dan uji hasil render. |
| [in_app_purchase](https://pub.dev/packages/in_app_purchase) | `^3.3.2` | Harga dari Play, pembelian, pemulihan, dan penyelesaian transaksi | BSD-3-Clause. Uji pembelian tertunda dan pengiriman ulang di jalur internal Play. |
| [in_app_purchase_android](https://pub.dev/packages/in_app_purchase_android/changelog) | transitif `^0.5.0` | Implementasi Play Billing 8.x atau 9.x | BSD-3-Clause. Periksa versi Maven di varian rilis dan ketentuan Google Play. |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | `^11.1.2` | Cache lokal status akses Premium | BSD-3-Clause. Uji kehilangan kunci, kecualikan cache dari backup. |
| [intl](https://pub.dev/packages/intl) | `^0.20.3` atau versi yang cocok dengan SDK | Tanggal lokal `id_ID` seperti `27 Jan 2027` | BSD-3-Clause. Muat data lokal tanpa jaringan dan uji pergantian tanggal. |
| [freezed_annotation](https://pub.dev/packages/freezed_annotation) | `^3.1.0` | Model formulir dan status Premium yang sering disalin | MIT. Sinkronkan dengan generator dan jauhkan rahasia dari `toString`. |
| [freezed](https://pub.dev/packages/freezed) | dev `^3.1.0` | Hasilkan `copyWith` dan kesetaraan untuk model UI tersebut | MIT. Tinjau perubahan hasil generator. |
| [drift_dev](https://pub.dev/packages/drift_dev) | dev `^2.36.0` | Hasilkan kueri bertipe dan skema untuk uji migrasi | MIT. Resolusikan bersama `drift` dan `analyzer`. |
| [build_runner](https://pub.dev/packages/build_runner) | dev `^2.5.0` atau 2.x yang kompatibel | Jalankan generator Drift dan Freezed | BSD-3-Clause. Generator menjalankan kode saat build, batasi sumber paket. |
| [very_good_analysis](https://pub.dev/packages/very_good_analysis) | dev `^11.1.0` | Aturan analisis statis yang sama di lokal dan CI | MIT. Tinjau aturan baru sebelum menaikkan versi. |
| [mocktail](https://pub.dev/packages/mocktail) | dev `^1.0.4` | Periksa interaksi dengan Billing dan kanal Android | MIT. Pakai implementasi uji di memori untuk simulasi ronde. |

Ambil paket dari penerbit yang ditinjau di pub.dev. Periksa perubahan pemilik, lisensi, checksum, dependensi transitif, dan izin Android pada setiap pembaruan. Jalankan `flutter pub get --enforce-lockfile` di CI, regenerasi kode sebelum analisis dan tes, lalu cocokkan lisensi dengan versi yang benar-benar dikirim.

## Build Android dan aset

- Gunakan JDK 17 dan Gradle Kotlin DSL (`build.gradle.kts`). Ikuti pasangan Kotlin, AGP, dan Gradle Wrapper dari template Flutter yang mendukung API 36. Tetapkan `minSdk = 24`, `compileSdk = 36`, `targetSdk = 36`. Cocokkan `namespace` dan `applicationId` hasil pembuatan proyek. `id.hayooo.app` masih sementara dan harus dikonfirmasi sebelum publikasi pertama.
- Untuk AAB rilis, nyalakan R8 dengan `isMinifyEnabled = true` dan `isShrinkResources = true`. Batasi aturan `keep` pada kebutuhan yang teruji. Simpan kunci penandatanganan di luar repositori dan arsipkan mapping per versi. Uji build rilis dengan Drift, kanal privasi, dan Billing.
- Ikuti [panduan halaman 16 KB](https://developer.android.com/guide/practices/page-sizes). Gunakan NDK r28+ dan AGP minimal 8.5.1 untuk pengemasan 16 KB. Periksa segmen ELF seluruh `.so` termasuk engine Flutter dan SQLite, `PAGE_ALIGNMENT_16K` di AAB, serta `zipalign -c -P 16 -v 4` pada APK hasil distribusi. Jalankan di emulator yang melaporkan `PAGE_SIZE = 16384` dan perangkat API 24.
- Ikuti [manifes aset](../../../Designs/Hayooo/assets/manifest.json). Daftarkan kedua TTF variabel dari `android/res/font-v26/` sebagai aset Flutter di `assets/fonts/` agar tersedia juga di API 24 dan 25. Sertakan dua lisensi SIL OFL 1.1. Gunakan SVG lokal dan ilustrasi WebP, sisakan sumber khusus launcher di resource Android.
- Setel `FontVariation('wght', 800)`, `FontVariation('opsz', 48)`, dan `FontVariation('wdth', 100)` untuk kata rahasia Bricolage Grotesque. Pasangan bobot dan ukuran optis untuk logo, pengungkapan, dan judul adalah `800/96`, `800/32`, `700/26`. Untuk DM Sans gunakan `wght` 400 sampai 700 dan `opsz` sesuai ukuran nominal, misalnya `400/15` untuk isi dan `700/34` untuk timer. Aktifkan `tnum` pada timer dan skor. Uji skala teks hingga 200%.

## Sengaja Tidak Dipakai

| Paket atau layanan | Alasan |
| --- | --- |
| Firebase, Auth, login sosial, sinkronisasi cloud | Identitas pemain dan progres cukup disimpan di HP meja. |
| Dio, `http`, klien GraphQL | v1 tidak memiliki API aplikasi. Play menangani transaksi. |
| SDK iklan, Analytics, Crashlytics | Tanpa pelacakan, pengiriman isi kartu, atau iklan saat bermain. |
| GetX, BLoC, Provider sebagai pengelola state tambahan | Riverpod sudah menangani siklus hidup dan injeksi dependensi. |
| `riverpod_generator` `^4.0.10` dan `riverpod_annotation` | Jumlah provider kecil. Deklarasi manual mengurangi ketergantungan pada generator. |
| Freezed dalam domain, SharedPreferences untuk sesi | Domain memakai Dart murni. Sesi membutuhkan transaksi lintas tabel. |
| `path_provider` dan `package_info_plus` sebagai dependensi langsung | Lokasi basis data ditangani `drift_flutter`. Belum ada layar yang meminta versi aplikasi. |
| Plugin tangkapan layar, pemuat font daring | Kanal Android kecil dan font bawaan mencukupi. |

## Catatan keputusan arsitektur

**ADR-001. Riverpod dibanding BLoC.** Gunakan `Notifier` untuk formulir dan `AsyncNotifier` untuk pemulihan sesi serta Premium. Provider manual membuat masa hidup dan penggantian adapter saat tes terlihat langsung. Konsekuensinya, pengembang menulis deklarasi provider dan mengantrekan perintah ronde sendiri.

**ADR-002. Drift dibanding SharedPreferences.** Satu transaksi mengikat pembagian kartu dengan pemakaian pasangan, atau hasil dengan poin seluruh pemain. Biaya tambahannya berupa migrasi, generator, dan pengujian SQLite.

**ADR-003. Domain Dart 3 murni.** Gunakan `sealed class` untuk perintah dan hasil transisi, record untuk nilai kecil, dan koleksi tak dapat diubah untuk riwayat. Seluruh aturan bisa diuji tanpa widget, plugin, atau generator. Freezed terbatas pada lapisan UI.

**ADR-004. Kanal privasi Android.** `PrivacyShield` mengirim status proteksi lewat `MethodChannel` ke Kotlin. Aktifkan `FLAG_SECURE` sebelum kartu dapat dibuka. Jika kanal gagal, pertahankan penutup dan tawarkan coba lagi. Tim memelihara sendiri integrasi Activity dan menguji layar aplikasi terbaru. Tirai P06 tetap diperlukan.

**ADR-005. Hak akses Play Billing lokal.** v1 memeriksa identitas aplikasi, produk, status pembelian, dan tanda tangan bukti lokal dari Play. Simpan status, ID produk, waktu pemeriksaan UTC, dan batas berlaku terverifikasi bila tersedia. Cache terlindungi menyulitkan perubahan sederhana. Perangkat yang dimodifikasi, perubahan jam, dan pencabutan saat offline tetap menjadi risiko.

[Objek Purchase](https://developer.android.com/reference/com/android/billingclient/api/Purchase) tidak menjamin tanggal kedaluwarsa langganan. Jangan menambahkan satu bulan ke waktu pembelian. Jika tanggal resmi tidak diketahui, tampilkan status tanpa tanggal. [Rancangan keamanan](./SECURITY_PRIVACY.md) mengusulkan batas kepercayaan lokal 24 jam sejak pemeriksaan online yang sah. Batas ini belum disetujui dan tidak membuktikan masa berlaku langganan. Jangan memperpanjangnya saat offline. Setelah batas tercapai, jam mundur, atau perangkat dimulai ulang, minta pemeriksaan Play sebelum ronde Premium baru. **Keputusan produk sebelum rilis** diperlukan bila akses offline sampai tanggal persis wajib di v1. Percepat verifikasi server yang direncanakan untuk v2 atau setujui batasan lokal ini. Server memverifikasi token lewat [subscriptionsv2.get](https://developer.android.com/google/play/billing/lifecycle/subscriptions), menangani notifikasi perubahan, dan memberikan bukti akses berjangka. Kredensial layanan hanya ada di server.

Periksa `com.android.billingclient:billing` pada `releaseRuntimeClasspath`. Batas minimum akhir 2026 adalah versi 8. Plugin Android 0.5.0 memakai 8.0.0 dan 0.5.5 memakai 9.1.0. Utamakan 9.x yang kompatibel. Menurut [jadwal Google Play](https://developer.android.com/google/play/billing/deprecation-faq), tenggat normal aplikasi baru dan pembaruan adalah 31 Agustus 2027 untuk versi 8 dan 31 Agustus 2028 untuk versi 9.

**ADR-006. JSON bawaan ke Drift.** Kurator dapat meninjau perubahan kata tanpa mengedit daftar Dart. Validasi 300 pasangan sebelum impor, gunakan ID tetap, dan naikkan versi konten terpisah dari skema. Biaya impor hanya muncul saat pemasangan atau perubahan konten. Lihat [kontrak data dan ronde](./ARCHITECTURE.md).
