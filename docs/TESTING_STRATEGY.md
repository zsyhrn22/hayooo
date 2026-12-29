# Strategi pengujian Hayooo v1

Rujukan perilaku adalah `GAME_RULES.md` dan `FEATURES.md`. Gunakan `DESIGN.md` serta nomor layar di FigCraft untuk UI, dan `WORD_LIST.md` untuk data kategori. [Keamanan dan privasi](./SECURITY_PRIVACY.md) menetapkan kontrak kartu, penyimpanan, dan akses Premium.

## Piramida pengujian

| Lapisan | Porsi dan cakupan | Cara verifikasi |
| --- | --- | --- |
| Unit Dart murni | Mayoritas. Validasi komposisi, kartu, pemilihan pasangan, pembicara pertama, transisi ronde, pemenang, skor, timer, dan keputusan akses. | Suntik RNG, jam, bank kata kecil, dan status akses. Gunakan tabel kasus dan enumerasi untuk batas aturan. Uji distribusi dengan seed tetap dan toleransi yang ditentukan sebelumnya. |
| Integrasi Drift DAO | Sesi aktif, kartu dan progres oper, pasangan terpakai, skor, reset, migrasi, dan transaksi akhir ronde. | Pakai SQLite di memori untuk query dan basis data temporer berbasis berkas untuk tutup-buka serta migrasi. Simulasikan kegagalan di tengah transaksi, pengulangan aksi, dan dua aksi pada revisi yang sama. |
| Widget dan golden | Kartu tiga zona P17 sampai P22, tirai P06, meja, hasil, dan status Premium. | Golden untuk tata letak, widget test untuk gestur, teks, fokus semantik, transisi, dan pemanggilan channel. Pakai font bundel dan timer uji yang tetap. |
| E2E Android | Sedikit alur lintas lapisan. Ronde offline pada satu HP, sepenuhnya lewat UI, termasuk interupsi dan pemulihan. Billing diuji melalui Google Play. | Emulator untuk smoke test. Perangkat fisik untuk Recents, tangkapan, perekaman, TalkBack, reboot, serta build rilis internal dengan akun penguji lisensi. |

## Matriks aturan domain

Dalam tabel, M = Mortal, V = Vampire, P = Phantom, J = Jester, dan R = Reaper.

| ID | Kasus | Hasil yang wajib |
| --- | --- | --- |
| D01 | Preset 3 sampai 10, termasuk alternatif R di 6 pemain, dan contoh 12. | Komposisi `(M,V,P,J,R)` berturut-turut `(2,1,0,0,0)`, `(3,1,0,0,0)`, `(3,1,1,0,0)`, `(3,1,1,1,0)` atau `(3,1,1,0,1)`, `(3,1,1,1,1)`, `(4,1,1,1,1)`, `(4,2,1,1,1)`, `(5,2,1,1,1)`. Pada 12 hasilnya `(6,3,1,1,1)`. Uji total 11, 13, dan 20 tetap valid dengan masing-masing peran opsional 1. |
| D02 | Enumerasi komposisi kustom. Uji total 0 sampai 2, V 0 dan negatif, setiap peran opsional di −1, 0, 1, dan 2, M kurang dari 2, M = V, serta M < V. | Hitung `M = Total − (V + P + J + R)`. Hanya izinkan `Total ≥ 3`, `V ≥ 1`, setiap peran opsional dalam `0..1`, `M ≥ 2`, dan `M > V`. Uji batas valid `M = V + 1`. UI mengunci mulai dan menjelaskan alasan jika komposisi tidak valid. |
| D03 | Kurangi daftar pemain 7 menjadi 4 dengan komposisi 7 pemain masih dipilih. Tambah, hapus, ganti nama, dan urutkan pemain pada persiapan. | Komposisi kustom lama menghasilkan M = 0, sehingga tidak dapat mulai sampai disesuaikan atau preset 4 diterapkan. Preset otomatis memberi 3M dan 1V. Urutan kartu mengikuti daftar duduk. Perubahan nama atau urutan mempertahankan identitas dan skor melalui ID lokal. |
| D04 | Aktifkan dan matikan P, J, dan R secara terpisah pada komposisi yang valid. Mainkan M dan V saja. | P = 0 membolehkan semua pemain sebagai pembicara pertama. J = 0 melewati menang instan. R = 0 melewati tarikan. Mode M dan V berakhir ketika semua V gugur atau penyusup masih ada pada ≤ 2 pemain aktif. |
| D05 | Bagikan peran dan kartu dengan RNG terkontrol, ulangi pada banyak seed tetap. | Tiap pemain mendapat tepat satu kartu. Jumlah tiap peran sesuai komposisi. Setiap posisi berpeluang sama menerima tiap peran sesuai jumlahnya, termasuk beberapa V. Pembagian mengikuti urutan duduk tanpa mengulang undian saat UI dibangun ulang atau sesi dipulihkan. |
| D06 | Paksa kedua hasil acak arah A/B untuk pasangan yang sama. | M, J, dan R mendapat kata asli. V mendapat kata mirip. M dan V hanya melihat kata. J dan R juga melihat label perannya. P hanya melihat label P. Uji posisi kata asli seimbang pada banyak seed dan independen dari posisi pemain. |
| D07 | Pilih satu kategori, beberapa, semua yang terbuka, dan `Acak` dengan serta tanpa pilihan manual. | Ambil pasangan hanya dari irisan kategori pilihan dan kategori terbuka. Tanpa pilihan, `Acak` memakai semua kategori terbuka. Kategori terkunci tidak dapat dipilih langsung atau lewat `Acak`. Nama kategori tidak muncul di ronde berjalan, termasuk pada kartu P. |
| D08 | Habiskan bank kecil terpilih, ubah pilihan kategori dan pulihkan proses di sela ronde. | A/B terbalik dihitung sebagai pasangan yang sama. Pasangan terpakai tidak kembali sebelum pool kategori pilihan yang terbuka habis. Setelah habis, isi ulang pool tersebut. Perubahan kategori dan restart tidak membuat pasangan terpakai muncul lebih awal. Reset sesi memulai riwayat baru. |
| D09 | Premium berakhir saat ronde berjalan, kemudian saat persiapan sebelum ronde dibuat. Uji pilihan campuran serta seluruhnya Premium. | Ronde aktif mempertahankan pasangan, arah, peran dan skor, termasuk setelah tutup-buka aplikasi. Ulangi validasi akses saat membuat ronde. Pilihan campuran menyisakan Gratis. Jika semua terkunci, tawarkan `Acak` yang hanya mengambil kategori Gratis. |
| D10 | Buka kartu tiap pemain dari pemain pertama sampai terakhir. Coba buka ulang setelah oper dan setelah mulai. | UI hanya menawarkan kartu untuk giliran saat ini. Kartu sebelumnya terkunci dan kartu terakhir memulai ronde. Setelah pembagian selesai, HP dipakai untuk aksi meja terbuka dan tidak ada alur distribusi ulang. |
| D11 | Pilih pembicara pertama dengan P = 1 dan P = 0. Enumerasi keluaran RNG pada kumpulan kandidat. | P selalu dikeluarkan saat hadir. Tanpa P, semua pemain berpeluang terpilih. Pembicara pertama hanya dipilih sekali per ronde. Pemain menentukan sendiri urutan dan jumlah clue berikutnya, durasi diskusi serta cara mengambil keputusan. |
| D12 | Timer `Mati`, 10, 15, dan 20 detik. Uji mulai manual, selesai, dan beberapa giliran clue. | Timer hanya aktif setelah dimulai, berhenti di nol dan tidak menggugurkan pemain, memulai giliran lain, atau menyelesaikan ronde. Meja menentukan kelanjutannya. |
| D13 | Uji aturan lisan dalam panduan dan uji bermain dengan satu meja. | Clue 1 sampai 3 kata. Kata asli, kata mirip, turunan, terjemahan, huruf awal, jumlah huruf, dan clue berulang dilarang. Pemain boleh menggertak soal peran tanpa menunjukkan HP atau membuka kata. Pemain gugur boleh menonton dan tetap diam tanpa memberi reaksi yang mengarahkan. Aplikasi tidak merekam atau mengadili percakapan. |
| D14 | Meja belum sepakat, memilih pemain aktif, mencoba memilih yang sudah gugur, ID tidak sah, atau mengirim aksi ganda. | Diskusi dapat berlanjut tanpa aksi. Pilihan sah mencatat tepat satu pemain gugur dan membuka label perannya. Tolak aksi di luar fase serta pilihan pemain gugur atau ID tidak sah tanpa mengubah state. Aksi ganda tidak menambah gugur atau bonus. |
| D15 | Pilih M, V, atau P. Pada contoh 5 pemain, pilih V lebih dulu saat P masih aktif. | Buka label pemain itu saja. P gugur tanpa tebakan. Jika V gugur dan P masih aktif pada empat pemain, ronde lanjut ke meja. Kata, kategori, peran aktif, dan skor tetap tertutup. |
| D16 | Meja memilih J. Uji ketika pilihan itu juga menyisakan ≤ 2 pemain dengan penyusup aktif. | J menang sendiri seketika, sebelum cek kubu. Hanya J mendapat 200. Semua pemain lain mendapat 0, termasuk bonus yang sempat terkumpul. J yang tetap hidup saat salah satu kubu menang tetap kalah. |
| D17 | Meja memilih R saat masih ada lebih dari dua pemain aktif. Coba memilih R sendiri, pemain yang sudah gugur, atau target kedua. | R wajib memilih tepat satu pemain lain yang masih aktif. Tunggu tarikan sebelum menghitung pemenang dan bonus bertahan. Buka label R dan target pada saat masing-masing gugur. R yang masih hidup ketika ronde selesai tidak menarik pemain. |
| D18 | Pada 3 pemain tersisa, pilih R. Uji `M/R/V` dan `R/V/J`. | `M/R/V`: tarik V, Kubu Baik menang. Tarik M, Kubu Penyusup menang. `R/V/J`: tarik V, Kubu Baik menang meski J satu-satunya yang aktif. Tarik J, Kubu Penyusup menang dan J gugur biasa. Tidak ada hasil antara pilihan meja dan tarikan. |
| D19 | R menarik P, J, V, dan M pada fixture masing-masing. | P langsung gugur tanpa tebakan. J langsung gugur tanpa menang instan. Tarikan V atau P memberi R +50, tarikan J +30, tarikan M +0. Bonus dihitung sekali meski R kalah saat salah satu kubu menang. |
| D20 | Setelah efek selesai, sisakan 3, 2, atau 1 pemain aktif. Variasikan keberadaan V atau P. | Urutan akhir adalah J pilihan meja, semua V dan P habis, lalu ≤ 2 pemain dengan penyusup aktif. Jika tidak ada penyusup, Kubu Baik menang meski pemain aktif ≤ 2. Jika masih ada penyusup dan pemain aktif > 2, ronde berlanjut. Hasil terminal menolak aksi ronde lanjutan. |
| D21 | Periksa kerahasiaan di pembagian, meja, pengungkapan peran, dan hasil. | Di meja hanya nama/status dan label peran yang sudah gugur yang terbuka, selain instruksi dan pembicara pertama. Kata asli, kata mirip, kategori, peran pemain aktif dan rincian skor baru ditampilkan bersama pemenang pada hasil. |
| D22 | Kata asli atau terjemahan sengaja dibocorkan, termasuk oleh J yang ingin dipilih meja. Meja membatalkan ronde. | Panduan menetapkan bahwa pelanggar didiskualifikasi dan tidak bisa menang. Jika kata sudah terdengar, batalkan ronde tanpa hasil atau skor baru, tawarkan pasangan berbeda, dan pertahankan skor ronde selesai. Uji kasus pembatalan sebelum dan sesudah tarikan R. |
| D23 | Selesaikan beberapa ronde dalam sesi. Tutup paksa aplikasi saat pembagian, tarikan R, dan sesudah komit skor sebelum UI hasil. Lalu lakukan `Reset sesi`. | Lanjut ronde mempertahankan pemain, komposisi, kategori terakhir yang masih terbuka, dan skor terdahulu. Pemulihan mengembalikan fase/target secara konsisten, tidak mengundi ulang, serta tidak menggandakan poin. Reset mengembalikan skor ke `0` dan menghapus riwayat pasangan, sambil mempertahankan daftar pemain dan cache Premium. |

### Matriks skor

| ID | Skenario | Skor atau invariant |
| --- | --- | --- |
| S01 | Skor dasar per peran dan kedua kubu. Gugurkan sebagian anggota kubu pemenang sebelum akhir. | M dan R menang +100, V +150, P +180, J +200 hanya bila dipilih meja. Dasar pihak kalah 0. Anggota kubu menang yang sudah gugur tetap menerima skor dasar penuh. |
| S02 | Beberapa pilihan meja dengan V dan P bertahan, kemudian salah satunya gugur. Uji 4 dan 5 pilihan yang dilalui serta satu pilihan dengan tarikan R. | V +20 per pilihan hingga +80, P +30 hingga +120. Hanya pemain yang aktif setelah efek tuntas yang diberi bonus pilihan itu. Tarikan tidak menambah kesempatan bonus. Jika salah satu kubu menang, bonus sebelumnya tetap tercatat saat pemain gugur atau kalah. |
| S03 | Kubu Baik menang tanpa M/R gugur, lalu uji kasus M gugur dan R gugur. | Tambahkan +40 untuk setiap M dan R jika semua anggota Kubu Baik masih aktif saat menang, termasuk saat ada J yang masih aktif. Jika satu M atau R gugur, tidak ada bonus menang bersih. |
| S04 | 7 pemain, urutan pilihan V lalu P. | Setiap M dan R 140, V 0, P 30, J 0. |
| S05 | 7 pemain, urutan M, P, M, R, lalu R menarik J. | V 230, P 210 meski sudah gugur, R 30, M dan J 0. Sisa 1 M dan 1 V. |
| S06 | 7 pemain, J dipilih pada pilihan pertama atau setelah R menarik V. | Hanya J mendapat 200. V, P, M, dan R mendapat 0, termasuk bonus bertahan dan tarikan yang sempat terkumpul. |
| S07 | 5 pemain (3M, 1V, 1P), tiga M gugur berturut-turut. | P 270, V 210, setiap M 0. |
| S08 | 3 pemain (2M, 1V). Uji V dipilih lalu ulangi dari ronde baru dengan M dipilih. | V dipilih menghasilkan 140 untuk tiap M dan 0 untuk V. M dipilih menghasilkan 170 untuk V dan 0 untuk tiap M. |
| S09 | Seri skor sesi. Variasikan total, kemenangan, dan bonus. | Urutan turun berdasarkan total, lalu jumlah menang, lalu total bonus performa. Ketiganya sama menghasilkan peringkat bersama. Hitung ronde batal sebagai nol perubahan dan uji komit hasil yang sama dua kali. |

## Privasi dan keamanan

| ID | Aksi di perangkat Android | Kriteria lulus |
| --- | --- | --- |
| PR01 | Gunakan tombol dan gestur Kembali pada P19 sampai P22, termasuk saat animasi buka atau oper berlangsung. Coba lagi setelah kartu berikutnya dan setelah pemulihan proses. | Kembali menutup isi yang terbuka. Tidak ada frame atau node semantik yang menampilkan kartu sebelumnya. Kartu yang telah dikunci tidak bisa dibuka lagi. |
| PR02 | Buka Recents dan pindah aplikasi dari P17 sampai P22. Ulangi saat drag, rotasi, layar dikunci, split screen, dan saat proses dihentikan. | Thumbnail tidak memuat data sensitif. Jendela memiliki `FLAG_SECURE` pada rute privat dan tirai. OEM boleh menampilkan thumbnail kosong. Pada resume privat, P06 atau kartu tertutup tersedia sesuai fase, tanpa pengungkapan otomatis. Aksi buka hanya tersedia jika kartu belum terpakai. Uji penghentian proses sesudah penanda tersimpan dan sebelum isi tampil. |
| PR03 | Ambil tangkapan layar dan rekam layar sebelum pembagian, saat P17 sampai P22, dari P06, dan setelah masuk layar publik. | Tangkapan dari layar privat ditolak atau area aplikasi menjadi kosong. Rekaman yang dimulai lebih awal tetap tidak memuat frame privat. Tangkapan di layar publik kembali tersedia. |
| PR04 | Jalankan Google Play Billing dari layar Premium. Uji kehilangan fokus, batal, sukses, error, dan kembali ke aplikasi. | `inactive` akibat modal Billing tidak menyalakan P06. Tidak ada kilatan tirai saat kembali dari Activity Play, dan progres sesi tetap konsisten. |
| PR05 | Gunakan TalkBack saat tertutup, tarik sebagian, buka lewat aksi aksesibilitas, oper, dan resume. | Kata/peran tidak ada dalam pohon semantik sebelum sengaja dibuka. Isi dapat dibaca ketika dipilih secara eksplisit setelah buka. Tidak ada pengumuman otomatis saat oper atau kembali dari interupsi. |
| PR06 | Periksa layar, semantik, Logcat dan log Flutter saat ronde, pembelian, exception, dan reset. Periksa backup dan transfer perangkat. | Tidak ada log berisi kata, nama, peran, rincian skor, kategori terpilih atau token. Tampilan meja hanya memuat data yang diizinkan. Basis data privat dan cache tidak ikut backup atau transfer. |
| PR07 | Lewat adapter uji, simulasikan cache hilang atau rusak, paket/produk tidak cocok, tanda tangan tidak valid, token duplikat, jam mundur, reboot, dan MethodChannel gagal. | Tidak ada akses baru dari bukti tidak sah. Cache tidak diperpanjang oleh data duplikat. Perangkat yang reboot atau jamnya mundur harus cek online sebelum ronde Premium baru. Kartu tetap tertutup jika aktivasi flag gagal. |

## Matriks perangkat, UI, dan aksesibilitas

| Lebar | Skala teks | Fokus uji |
| --- | --- | --- |
| 320 dp | 100%, 130%, 200% | Ponsel sempit dan pendek. Nama panjang seperti `Raden Ayu Nabila Putri Ramadhani` dan kata `Martabak Manis` / `Pemadam Kebakaran` terbaca utuh. Gulir mencapai aksi tanpa tumpang tindih. |
| 360 dp | 100%, 130%, 200% | Batas perubahan margin, input dengan IME, daftar panjang, dan bilah aksi bawah dengan inset Android. |
| 390 dp | 100%, 130%, 200% | Frame rujukan 390 × 844 dp, golden kartu tiap peran, P06, hasil, dialog pilihan meja, dan pengganti aksi pada kartu terakhir. |
| 600+ dp | 100%, 130%, 200% | Tablet atau perangkat lipat. Alur bermain terpusat dengan kolom maksimal 480 dp. Grid turun menjadi satu kolom jika label atau nama tidak muat. |

- Uji 3 zona pada muka kartu. Zona atas memuat label netral atau tanda peran jika diizinkan, zona tengah memuat kata utuh atau slot **Tidak ada kata** untuk Phantom, dan zona bawah memuat instruksi singkat. Uji susunan `secret-backing`, `secret-face`, dan `secret-sleeve` pada P17 sampai P22. Nama, sampul, dan pegangan tidak memberi petunjuk peran sebelum kartu dibuka. P18 hanya menampakkan tepi kertas kosong. Aksi oper atau mulai pada pemain terakhir tersedia setelah kartu terbuka penuh.
- Uji tepat di bawah, tepat pada, dan di atas ambang `clamp(30% × jarak gerak, 72 dp, 120 dp)`. Tarikan pendek yang dilepas atau dibatalkan menutup kembali tanpa bocor. Ketuk dan aksi **Buka kartu** pada TalkBack menyediakan hasil yang setara. Ulangi saat reduced motion `0 ms` untuk memastikan data dan fokus muncul pada fase yang sama.
- Pastikan target sentuh minimal 48 × 48 dp dengan jarak 8 dp antartarget dan fokus terlihat. Ukur kontras setelah opacity, scrim, dan gambar, dengan target teks ≥ 4,5:1 dan elemen nonteks fungsional ≥ 3:1. Cek keterbacaan nama, kata, timer, dan hasil dari jarak meja dalam cahaya redup dan terang. Jalankan uji fisik pada API 24, satu perangkat API 30 atau lebih lama bila tersedia, dan API 36, dengan gestur dan navigasi tiga tombol.

## QA bank kata dan copy

- Baca aset produksi `assets/data/word_bank.json` lewat parser yang dipakai aplikasi. Tegaskan tepat 10 kategori × 30 pasangan = 300 pasangan dan 600 entri kata, serta 6 Gratis dengan 180 pasangan dan 4 Premium dengan 120 pasangan. Gratis adalah Makanan & Minuman, Tempat, Benda & Kendaraan, Hewan & Alam, Aktivitas & Profesi, dan Misteri & Gotik. Premium adalah Hiburan & Digital, Emosi & Situasi, Tokoh, dan Negara.
- Tolak ID kategori atau pasangan yang duplikat, kata kosong setelah trim, Kata A sama dengan Kata B, dan pasangan duplikat di seluruh kategori meski arah terbalik. Bandingkan dengan normalisasi NFC, spasi, dan kapitalisasi. Pastikan level hanya `Mudah`, `Sedang`, atau `Sulit`, dan hasil impor sesuai dengan sumber kurasi.
- Jalankan lint copy otomatis pada resource lokalisasi dan literal UI buatan tim, termasuk label semantik dan pesan error. Gunakan kecocokan kata utuh tanpa membedakan kapitalisasi. Tolak `vote`, `voting`, `FLAG_SECURE`, `eliminasi`, `tekan`, `klik`, dan karakter em dash (U+2014). Uji chip timer yang memakai format `dtk` dan tolak `detik` di chip itu. `detik` tetap boleh muncul di kalimat atau pengaturan. Cakupan lint mengecualikan input pemain, bank kata, kode internal, serta teks yang dikelola Google Play. Uji bahwa harga mock tidak menjadi fallback produksi.

## Checklist sandbox Google Play Billing

Gunakan AAB rilis pada track internal, `applicationId` dan produk yang cocok, akun penguji lisensi Google Play, serta paket langganan aktif. Gunakan Play Billing Lab untuk mempercepat skenario langganan jika tersedia. Catat versi build, perangkat, hasil, dan waktu relatif tanpa token atau data pembayaran. [Panduan uji Play Billing](https://developer.android.com/google/play/billing/test)

| Kasus | Kriteria lulus |
| --- | --- |
| Pembelian sukses, pending, ditolak, batal di modal, dan callback berulang | Harga dan periode cocok dengan yang ditampilkan Play. Hanya pembelian tervalidasi dan berstatus selesai yang membuka Premium. Acknowledgement terjadi dan aman bila diulang. Pending tidak membuka Premium sampai pembelian selesai. |
| Perpanjangan, pembatalan perpanjangan, grace period, pemulihan pembayaran, account hold, expiry dan refund/revoke | Perpanjangan mempertahankan akses tanpa acknowledgement baru. Pembatalan perpanjangan tetap memberi akses sampai Play berhenti melaporkannya aktif. Grace period tetap memberi akses melalui Play. Cek online yang berhasil menutup akses setelah hak hilang dan memulihkannya bila pembelian valid kembali. |
| Kedaluwarsa saat ronde dan saat antar-ronde | Selesaikan ronde aktif tanpa mengganti kartu atau skor. Ronde baru memakai kategori terpilih yang masih terbuka atau menawarkan `Acak` dari Gratis jika tidak ada yang tersisa. |
| Mulai aplikasi offline dengan cache sah, habis, atau tanpa cache | Cache yang masih sah membuka Premium sampai batas lokal. Pada dan setelah batas, hanya Gratis tersedia untuk ronde baru. Uji batas dengan jam palsu di otomatisasi, lalu ulangi cache sah dan kedaluwarsa di perangkat. Query offline dan restart aplikasi tidak memperpanjang cache. |
| Pulihkan offline atau online | Offline menampilkan P16b, tanpa pembukaan baru atau perubahan batas cache. Online melalui P16a lalu P14 bila akses ditemukan, atau P15 bila pengecekan berhasil dan akses tidak tersedia. Galat koneksi atau layanan memberi opsi coba lagi. Tidak ada tanggal kedaluwarsa atau harga hasil tebakan. |
| Pulihkan setelah Hapus data, instal ulang, atau pindah perangkat | Data sesi lama tidak ikut kembali. Cache dari perangkat lama tidak membuka akses. Pemulihan online di akun Play pemilik langganan memperbarui Premium. |

## Gerbang CI dan rilis

1. Setiap PR memakai Flutter/Dart terkunci dan menjalankan `flutter pub get --enforce-lockfile`, `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --fatal-infos --fatal-warnings` dengan `very_good_analysis`, dan `flutter test --coverage`. Sertakan uji bank kata, copy, DAO, serta widget/golden di suite. Tambahkan direktori `integration_test` ke pemeriksaan format setelah tersedia.
2. Jalankan `flutter build appbundle --debug` sebagai pemeriksaan AAB di CI. Untuk kandidat rilis, bangun `flutter build appbundle --release` dengan penandatanganan rilis, periksa manifest dan artefak, lalu jalankan smoke test dari instalasi Play track internal.
3. Rilis memerlukan seluruh matriks domain lulus, hasil uji fisik privasi dan aksesibilitas, serta checklist sandbox pada kandidat yang sama. Tahan rilis bila ada bocoran rahasia, kesalahan pemenang atau skor, kehilangan sesi, atau akses Premium yang salah.

**Keputusan sebelum implementasi.** Catat rumus rekomendasi yang pasti setelah 10 pemain karena aturan menyebut tambahan tiap 3 sampai 4 pemain dan hanya memberi contoh 12. Gunakan putusan meja dan alur batal ronde untuk penegakan clue. Tanyakan ke pemilik produk jika status diskualifikasi perlu memengaruhi ronde berikutnya. Sahkan durasi cache lokal bersama kebijakan komunikasi status Premium.
