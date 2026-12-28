# Rencana Proyek Hayooo (MVP v1)

Dokumen ini menjadi acuan eksekusi pengembangan aplikasi Android **Hayooo** dari nol hingga siap rilis di jalur **Internal Test / Closed Track Google Play**. Rincian tiket per tugas ada di [TICKETS.md](./TICKETS.md).

Dokumen pendamping:
- Ringkasan repositori: [README.md](../README.md)
- Panduan instalasi lingkungan: [SETUP_GUIDE.md](./SETUP_GUIDE.md)
- Pilihan teknologi dan paket: [TECH_STACK.md](./TECH_STACK.md)
- Arsitektur lapisan dan state: [ARCHITECTURE.md](./ARCHITECTURE.md)
- Spesifikasi handoff desain: [DESIGN_HANDOFF.md](./DESIGN_HANDOFF.md)
- Keamanan, privasi, dan Data Safety: [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md)
- Strategi pengujian dan QA: [TESTING_STRATEGY.md](./TESTING_STRATEGY.md)

---

## 1. Ringkasan Eksekutif

**Hayooo** adalah permainan *social deduction* offline satu HP untuk 3 pemain atau lebih. Fokus utama MVP v1 adalah implementasi penuh aturan permainan, kerahasiaan kartu saat HP dioper, sistem skor multi-ronde, dan langganan Premium lewat Google Play Billing tanpa akun, tanpa server backend, tanpa iklan, dan tanpa analitik pihak ketiga.

Batasan teknis utama:
- Target platform: Android (`minSdk 24`, `targetSdk 36`, placeholder `applicationId`: `id.hayooo.app`).
- Framework: Flutter `3.50.x` / Dart `3.14.x`.
- Status mesin saat ini: `flutter`, `dart`, `java`, dan `ANDROID_HOME` belum terpasang di mesin Linux pengembangan, sehingga fase `M0` dimulai dari penyiapan lingkungan.
- Sumber desain: `hayooo.figcraft` v4.1 (47 layar: `P01-P42` termasuk `P16a/P16b`, ditambah `W01-W04`), 60 aset SVG (termasuk `secret-sleeve.svg`, 5 ikon peran, 32 ikon UI, 10 ikon kategori), 10 ilustrasi raster PNG (~15,8 MB mentah yang perlu dioptimasi ke WebP), serta font variable `Bricolage Grotesque` dan `DM Sans`.
- Cakupan konten v1: seluruh 23 fitur MVP, 10 kategori / 300 pasangan kata (6 kategori Gratis = 180 pasang, 4 kategori Premium = 120 pasang).

### Kriteria Keluar MVP v1 ("Siap Internal Test / Closed Track Google Play")

Proyek dinyatakan selesai untuk MVP v1 hanya jika seluruh kondisi berikut terpenuhi:
1. Seluruh 47 layar (`P01-P42`, `P16a/P16b`, `W01-W04`) dan seluruh 23 fitur MVP berfungsi sesuai spesifikasi aturan dan desain.
2. Domain engine (validasi komposisi, state machine ronde, efek peran, sistem skor, bank kata anti-pengulangan) mencapai cakupan unit test 100% dan seluruh 300 pasangan kata lolos QA otomatis.
3. Proteksi privasi kartu rahasia aktif di perangkat nyata: `FLAG_SECURE` saat fase kartu rahasia, tirai `P06` saat aplikasi ke latar belakang, dan tombol Kembali terkunci agar kartu pemain sebelumnya tidak terbuka ulang.
4. Uji aksesibilitas lulus: target sentuh minimal `48x48 dp`, kontras teks minimal `4,5:1` dan nonteks `3:1`, TalkBack tidak membocorkan kata saat oper, mode *reduced motion* bekerja, serta tata letak tetap utuh pada skala teks `130%` dan `200%` di lebar `320-600 dp`.
5. Alur Play Billing (beli, pulihkan, offline cache, kedaluwarsa di tengah ronde, fallback `P12`) lulus uji sandbox menggunakan akun license tester.
6. Build AAB rilis ter-obfuscate (R8), ditandatangani dengan release keystore di luar Git, ukuran AAB `<= 20 MB`, formulir Data Safety sesuai [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md), dan berhasil diunggah ke Internal Test / Closed Track Google Play Console tanpa error pre-launch report kritis.

---

## 2. Fase dan Milestone (`M0` - `M6`)

Estimasi durasi di bawah merupakan **estimasi awal** untuk 1 developer fokus penuh (*solo-dev focus effort*) dengan asumsi spesifikasi desain dan bank kata sudah final.

| Milestone | Fokus Utama | Tiket | Estimasi Awal (Solo Dev) |
| :--- | :--- | :--- | :--- |
| `M0` | Environment, Repo, CI & Asset Pipeline | `T-001` - `T-005` | 2 - 3 hari |
| `M1` | Core Domain Engine & Word Bank (Pure Dart 3) | `T-006` - `T-010` | 3 - 4 hari |
| `M2` | Theme, Design System & Shared Widgets | `T-011` - `T-014` | 3 - 4 hari |
| `M3` | Persistence, Routing, Home, Guide & Setup Flow | `T-015` - `T-019` | 4 - 5 hari |
| `M4` | Secret Card Pass-and-Play, Table, Elimination, Results & Scoreboard | `T-020` - `T-026` | 6 - 8 hari |
| `M5` | Play Billing Premium & Offline Entitlement | `T-027` - `T-029` | 3 - 4 hari |
| `M6` | Hardening, A11y QA, Device Testing & Play Store Prep | `T-030` - `T-034` | 4 - 5 hari |
| **Total** | **MVP v1 End-to-End** | **34 tiket** | **25 - 33 hari kerja** |

### M0: Environment, Repo, CI & Asset Pipeline (`T-001` - `T-005`)
- **Tujuan**: Menyiapkan toolchain Android/Flutter di mesin Linux, fondasi repositori, pipeline CI otomatis, dan aset siap pakai (SVG, font, ilustrasi WebP).
- **Deliverables**:
  - Lingkungan Android SDK (API 36), JDK, Flutter `3.50.x` / Dart `3.14.x` terverifikasi `flutter doctor`.
  - Struktur proyek Flutter bersih dengan konfigurasi Gradle `minSdk 24`, `targetSdk 36`, `id.hayooo.app`.
  - Pipeline CI (`dart format`, `flutter analyze`, `flutter test`, build debug APK).
  - Seluruh 60 SVG, font variable + fallback API 24-25, lisensi OFL, launcher adaptive/monochrome, dan 10 ilustrasi WebP teroptimasi (`<= 3 MB` total).
- **Exit Gate**: `flutter doctor` hijau, CI berjalan lulus di commit awal, dan APK debug dapat dibangun serta menampilkan aset font/ikon/ilustrasi dasar tanpa error.

### M1: Core Domain Engine & Word Bank (`T-006` - `T-010`)
- **Tujuan**: Membangun seluruh logika permainan dalam Dart murni tanpa ketergantungan Flutter UI, teruji penuh sebelum layar dibangun.
- **Deliverables**:
  - Validator komposisi peran dan generator preset `3-10+` pemain.
  - State machine ronde: pembagian kartu, balik arah `Kata A`/`Kata B`, pembicara pertama non-Phantom, eliminasi, efek Reaper dan Jester, cek kondisi selesai, serta pembatalan ronde.
  - Mesin skor, bonus performa, dan aturan tie-breaker lintas ronde.
  - Bank kata JSON tervalidasi (10 kategori, 300 pasang: 6 Gratis / 4 Premium) beserta mesin anti-pengulangan dan fallback.
  - Suite unit test domain 100%, tes QA 300 pasangan kata, dan copy lint test untuk istilah Indonesia (`gugur`, `oper`, `ronde`, `sesi`).
- **Exit Gate**: `flutter test test/domain test/qa` lulus 100% dengan coverage 100% pada `lib/domain/`.

### M2: Theme, Design System & Shared Widgets (`T-011` - `T-014`)
- **Tujuan**: Menerjemahkan seluruh token visual `DESIGN.md` dan [DESIGN_HANDOFF.md](./DESIGN_HANDOFF.md) ke komponen Flutter yang konsisten, adaptif, dan aksesibel.
- **Deliverables**:
  - Sistem tema gelap `#0A0A0A`, warna peran, skala tipografi `Bricolage Grotesque` (eksplisit `wght`/`opsz` di API 26+ dan fallback statis di API 24-25) serta `DM Sans` (`tnum`).
  - Komponen dasar: tombol utama 56 dp, tombol garis 48 dp, input nama, chip status, modal sheet, layout responsif max-width `480 dp`.
  - Widget kartu rahasia sculpted (`secret-sleeve.svg` + `secret-face.svg` + `secret-backing.svg`) dengan gestur tarik (`30%`, `72-120 dp`), alternatif ketuk, mode *reduced motion*, dan semantik TalkBack.
  - Komponen badge peran dan ornamen gotik.
- **Exit Gate**: Widget test komponen inti dan kartu rahasia lulus pada viewport `320-600 dp` serta skala teks `100%/130%/200%`.

### M3: Persistence, Routing, Home, Guide & Setup Flow (`T-015` - `T-019`)
- **Tujuan**: Menyelesaikan penyimpanan sesi lokal dengan Drift dan seluruh alur pra-permainan (`P01-P11`).
- **Deliverables**:
  - Skema database Drift untuk pemain, urutan duduk, konfigurasi terakhir, state ronde aktif, skor sesi, dan riwayat pasangan kata terpakai.
  - Navigasi GoRouter, `P01 Splash`, `P02 Home · Sesi Baru`, `P03 Home · Sesi Aktif`.
  - Panduan `P04 Cara Bermain · Alur` dan `P05 Cara Bermain · 5 Peran`.
  - Alur setup `P07-P08` (pemain + reorder), `P09-P10` (preset & custom peran), `P11` (kategori & timer).
- **Exit Gate**: Pengguna dapat menyusun pemain, peran, kategori, dan timer; menutup aplikasi lalu membukanya kembali tanpa kehilangan progres sesi.

### M4: Secret Card Pass-and-Play, Table, Elimination, Results & Scoreboard (`T-020` - `T-026`)
- **Tujuan**: Menyelesaikan inti gameplay satu HP secara end-to-end (`P06`, `P17-P42`, `W01-W04`) dengan jaminan kerahasiaan layar.
- **Deliverables**:
  - Proteksi privasi Android (`FLAG_SECURE`), tirai latar belakang `P06`, dan kunci tombol Kembali.
  - Alur oper HP `P17-P22` (tertutup, mengintip 112 dp kertas kosong, terbuka Mortal/Vampire/Reaper/Phantom, kartu terakhir `Mulai main`).
  - Meja main `P23-P25` (pembicara pertama, timer manual, daftar aktif/gugur) dan `P41 Sheet Batalkan Ronde`.
  - Eliminasi `P26-P30` (pilih gugur, konfirmasi, reveal Mortal/Vampire/Phantom) dan efek khusus `P31-P35` (Reaper tarik target, Jester ditarik biasa, Jester dipilih menang).
  - Layar kemenangan `W01-W04` dan ringkasan hasil `P36-P38`.
  - Papan skor sesi `P39-P40`, `P42 Sheet Reset Sesi`, dan alur `Main lagi`.
- **Exit Gate**: Satu sesi multi-ronde lengkap (termasuk semua interaksi peran khusus dan kill-app recovery) berjalan mulus dari awal hingga papan skor tanpa kebocoran informasi rahasia.

### M5: Play Billing Premium & Offline Entitlement (`T-027` - `T-029`)
- **Tujuan**: Mengaktifkan monetisasi langganan Premium yang ramah offline dan tidak pernah mengganggu ronde berjalan (`P12-P16b`).
- **Deliverables**:
  - Integrasi Google Play Billing (pembelian, acknowledge, pemulihan) dan cache entitlement offline.
  - Layar `P13 Paywall Premium`, `P14 Status · Aktif`, `P15 Status · Berakhir`, `P16a Pulihkan · Memeriksa`, `P16b Pulihkan · Offline`.
  - Mekanisme fallback `P12 Kategori Fallback Premium` saat masa aktif berakhir di antara ronde.
- **Exit Gate**: Seluruh skenario langganan (beli, batal, restore, offline, kedaluwarsa mid-round) lulus tes unit/widget dan uji sandbox Play Billing.

### M6: Hardening, A11y QA, Device Testing & Play Store Prep (`T-030` - `T-034`)
- **Tujuan**: Memastikan kualitas produksi di perangkat nyata, lolos audit aksesibilitas dan privasi, serta siap rilis ke Google Play Console.
- **Deliverables**:
  - Audit aksesibilitas lengkap (TalkBack, reduced motion, kontras, skala teks 200%).
  - Integration test end-to-end mencakup semua skenario tepi.
  - Uji perangkat sungguhan (API 24-25 dan API 34-36) dalam kondisi ruangan gelap dan terang serta uji sandbox Play Billing.
  - Hardening build rilis (R8, signing keystore, AAB `<= 20 MB`, audit manifest izin).
  - Kesiapan Play Console (Data Safety, aset store, kebijakan privasi, unggah Internal Test / Closed Track).
- **Exit Gate**: Semua poin pada "Kriteria Keluar MVP v1" terverifikasi dengan bukti uji tertulis.

---

## 3. Grafik Ketergantungan Milestone

```mermaid
flowchart LR
  M0["M0: Environment, Repo, CI & Asset Pipeline (T-001..T-005)"]
  M1["M1: Core Domain Engine & Word Bank (T-006..T-010)"]
  M2["M2: Theme, Design System & Shared Widgets (T-011..T-014)"]
  M3["M3: Persistence, Routing, Home, Guide & Setup (T-015..T-019)"]
  M4["M4: Secret Card, Table, Elimination & Scoreboard (T-020..T-026)"]
  M5["M5: Play Billing Premium & Offline Entitlement (T-027..T-029)"]
  M6["M6: Hardening, A11y QA, Device Test & Play Prep (T-030..T-034)"]

  M0 --> M1
  M0 --> M2
  M1 --> M3
  M2 --> M3
  M1 --> M4
  M2 --> M4
  M3 --> M4
  M3 --> M5
  M4 --> M6
  M5 --> M6
```

---

## 4. Jalur Kritis (*Critical Path*) & Register Risiko

### Jalur Kritis

Urutan tiket yang keterlambatannya langsung menggeser tanggal rilis MVP v1:

`T-001` -> `T-002` -> `T-006` -> `T-007` -> `T-015` -> `T-019` -> `T-020` -> `T-021` -> `T-022` -> `T-023` -> `T-024` -> `T-025` -> `T-026` -> `T-031` -> `T-032` -> `T-033` -> `T-034`

Pekerjaan yang dapat dijalankan paralel di luar jalur kritis:
- `T-004`, `T-005` (aset & WebP) dapat berjalan paralel dengan `M1` (`T-006` - `T-010`).
- `T-017` (Cara Bermain `P04-P05`) dapat dikerjakan kapan saja setelah `T-014` dan `T-016`.
- `M5` (`T-027` - `T-029`) dapat dikerjakan paralel dengan bagian akhir `M4` setelah `T-015` dan `T-019` selesai.

### Register Risiko

| Risiko | Dampak | Mitigasi |
| :--- | :--- | :--- |
| **Play Billing 8/9 & keterbatasan verifikasi client-only** (tanpa backend server) | Risiko manipulasi jam perangkat pada cache offline atau perubahan API Play Billing terbaru dapat membuat status langganan tidak sinkron. | Gunakan `in_app_purchase` / Play Billing SDK stabil terbaru dengan *acknowledge* wajib; simpan cache entitlement dengan *monotonic clock check* dan masa tenggang offline terbatas; sinkronkan ulang tiap kali perangkat online saat app dibuka di luar ronde; dokumentasikan batasan client-only di [SECURITY_PRIVACY.md](./SECURITY_PRIVACY.md). |
| **Sumbu variable font `Bricolage Grotesque` di Android API 24-25 vs API 26+** | Android API 24-25 tidak mendukung penuh sumbu `opsz`/`wght` variable TTF, berisiko merender default `96pt ExtraBold` yang terlalu tebal atau pecah di headline. | Bundel berkas TTF statis (`Bold 700` dan `ExtraBold 800`) untuk fallback API 24-25, sementara API 26+ menggunakan variable TTF dengan `FontVariation('wght', ...)` dan `FontVariation('opsz', ...)` eksplisit. Wajib uji visual di emulator/perangkat API 24 atau 25 (`T-011`, `T-032`). |
| **Konflik `FLAG_SECURE` dan lifecycle `.inactive` dengan Play Billing bottom sheet** | Saat sheet sistem Google Play Billing muncul, aplikasi masuk state `.inactive`; jika tirai `P06` salah pemicu atau `FLAG_SECURE` tertinggal aktif di luar ronde, layar bisa berkedip hitam atau membeku. | Aktifkan `FLAG_SECURE` dan tirai `P06` hanya pada rute sensitif (fase kartu rahasia `P17-P22`). Pastikan halaman Premium (`P13-P16b`) hanya diakses di luar ronde aktif sehingga tidak pernah bentrok dengan `FLAG_SECURE` atau `P06` (`T-020`, `T-027`). |
| **Aksesibilitas gestur tarik kartu rahasia (`secret-sleeve.svg`)** | Pemain dengan hambatan motorik atau pengguna TalkBack kesulitan menarik penutup kartu sejauh `72-120 dp`, atau TalkBack secara tidak sengaja membacakan kata rahasia saat oper. | Sediakan alternatif ketuk satu kali di area yang sama (target `>= 48x48 dp`), matikan animasi tarik saat *reduced motion* aktif, beri label aksesibilitas `Buka kartu`, dan pastikan konten kata tidak diumumkan otomatis sebelum pemain menfokuskan isi kartu terbuka (`T-013`, `T-030`). |
| **Ukuran APK/AAB membengkak karena 10 ilustrasi PNG mentah (~15,8 MB)** | Ukuran unduhan terlalu besar untuk permainan kartu offline sederhana dan memperlambat *cold start* / pemakaian memori pada HP kelas entri. | Konversi seluruh 10 ilustrasi PNG ke WebP dengan transparansi terjaga dan batas dimensi proporsional di `T-005`, target total aset ilustrasi `<= 3 MB` dan AAB rilis `<= 20 MB` (`T-033`). |
| **Keterbacaan tema gelap `#0A0A0A` di perangkat sungguhan** | Di ruangan terang (kafe/siang hari) teks redup atau kartu bisa memantul dan sulit dibaca dari jarak meja; di ruangan gelap kertas krem `#F6F1E7` berisiko menyilaukan jika transisi kasar. | Uji langsung di perangkat OLED dan LCD pada ruangan terang dan gelap (`T-032`). Pastikan kontras `on-surface-muted` tetap `>= 4,5:1`, ukuran timer dan nama pemain terbaca dari jarak lengan, serta transisi kartu halus tanpa kilatan cepat. |
| **Kebocoran rahasia via tombol Kembali atau rotasi/kill app di tengah oper** | Pemain bisa tidak sengaja melihat kartu pemain sebelumnya lewat gestur Back Android atau layar recent apps. | Intersepsi `PopScope` pada `P17-P22` agar Back hanya menutup kartu sensitif, pasang `FLAG_SECURE` + tirai `P06`, dan simpan indeks giliran oper di Drift sehingga saat app dibuka kembali kartu selalu dimulai dalam kondisi tertutup (`T-020`, `T-021`). |

---

## 5. Definisi Selesai (*Definition of Done*)

Sebuah tiket di [TICKETS.md](./TICKETS.md) hanya boleh ditandai **Selesai** apabila seluruh kriteria berikut terpenuhi:
1. **Implementasi lengkap**: Seluruh poin *Scope* dan *Acceptance Criteria* pada tiket telah dipenuhi tanpa menyisakan `TODO` pemblokir.
2. **Kualitas kode & lint**: `dart format --output=none --set-exit-if-changed .` dan `flutter analyze` lulus tanpa warning atau error baru.
3. **Pengujian hijau**: Seluruh tes baru dan tes regresi yang relevan pada bagian *Verifikasi* tiket telah dijalankan dan lulus (`flutter test` / `integration_test` / uji perangkat).
4. **Kepatuhan desain & copy**: Tampilan mengikuti token `DESIGN.md` dan [DESIGN_HANDOFF.md](./DESIGN_HANDOFF.md), menggunakan istilah Indonesia baku (`gugur`, `oper`, `ronde`, `sesi`), serta tidak melanggar aturan visibilitas rahasia.
5. **Aksesibilitas dasar**: Setiap kontrol interaktif baru memenuhi target sentuh minimal `48x48 dp`, kontras memadai, dan label semantik yang jelas.
6. **Bersih di repositori**: Tidak ada kunci rahasia (*keystore*, kredensial) yang masuk ke Git, dan perubahan sudah dirapikan dalam commit yang terukur.

---

## 6. Ruang Lingkup di Luar MVP v1 (Ringkas)

Fitur berikut sengaja ditunda ke **v2** (lihat rincian backlog di bagian akhir [TICKETS.md](./TICKETS.md)):
- Bank kata buatan sendiri (CRUD pasangan kata dan kategori lokal).
- Filter level kesulitan (`Mudah`, `Sedang`, `Sulit`, `Campur`).
- Riwayat sesi sebelumnya dan statistik historis.
- Audio, getar (*haptic*), dan animasi efek peran tambahan.
- Bagikan ringkasan papan skor ke aplikasi chat.
- Ekspansi bank kata hingga 50 pasang per kategori dan paket kata bertema Premium.

Hal yang **sengaja tidak dibangun** (sesuai spesifikasi produk): mode online/room/matchmaking, akun/login/cloud sync, pengaturan jumlah giliran clue, opsi Reaper menyebut huruf awal, input tebakan kata Phantom, serta pencatatan clue lisan di aplikasi.
