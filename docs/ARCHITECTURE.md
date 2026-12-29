# Arsitektur Hayooo v1

Satu HP menyimpan satu sesi dengan paling banyak satu ronde berjalan. [Aturan permainan](../../../Designs/Hayooo/GAME_RULES.md) menentukan hasil dan skor. [Daftar fitur](../../../Designs/Hayooo/FEATURES.md) menentukan cakupan akses. [Desain](../../../Designs/Hayooo/DESIGN.md) dan [peta layar](./DESIGN_HANDOFF.md) menentukan interaksi.

## Batas modul

Widget mengirim perintah ke `RoundController`. Pengendali menjalankan satu perintah pada satu waktu, meminta `RoundEngine` menghitung keadaan berikutnya, menyimpan perubahan dalam transaksi, lalu menerbitkan tampilan yang aman. Jika transaksi gagal, fase terakhir yang tersimpan tetap berlaku. Jangan menampilkan kartu, peran gugur, atau hasil sebelum transaksi berhasil.

`RoundEngine` memiliki seluruh aturan, termasuk bonus dan peringkat. `scoring` hanya menampilkan hasil. `setup` memakai validator yang sama dengan mesin. `premium` memberi daftar kategori terbuka saat memulai ronde. Hanya `app` yang merangkai implementasi produksi. Buat antarmuka ketika ada dua implementasi yang benar-benar dipakai, termasuk pengganti dalam tes. Fungsi seperti `preset` dan `rank` cukup dipanggil langsung tanpa lapisan penerus.

```text
lib/
  main.dart
  app/
    bootstrap.dart  providers.dart  router.dart  lifecycle.dart  theme.dart
  core/
    time/clock.dart
    storage/database.dart  storage/tables.dart  storage/migrations.dart
    privacy/privacy_shield.dart  privacy/android_privacy_shield.dart
    ui/tokens.dart  ui/privacy_curtain.dart  copy/app_strings.dart
  features/
    home/
      presentation/home_screen.dart  presentation/splash_screen.dart
    setup/
      application/setup_controller.dart  application/setup_state.dart
      presentation/players_screen.dart  presentation/roles_screen.dart
      presentation/category_screen.dart
    game/
      domain/
        types.dart  commands.dart  round_state.dart  round_engine.dart
        composition.dart  word_pool.dart  scoring.dart  random_source.dart
      application/
        round_controller.dart  round_view.dart  session_store.dart
        word_bank_repository.dart  clue_timer.dart
      data/
        drift_session_store.dart  asset_json_word_bank.dart  secure_random.dart
      presentation/
        deal_screen.dart  secret_card.dart  table_screen.dart  eliminate_sheet.dart
        reveal_screen.dart  reaper_screen.dart  win_screen.dart  cancel_sheet.dart
    scoring/
      presentation/result_screen.dart  presentation/scoreboard_screen.dart
      presentation/reset_sheet.dart
    premium/
      application/billing_gateway.dart  application/entitlement_controller.dart
      data/play_billing.dart  data/entitlement_cache.dart
      presentation/premium_screen.dart  presentation/status_screen.dart
    guide/
      presentation/how_to_play_screen.dart  presentation/roles_guide_screen.dart
```

| Antarmuka dan operasi | Produksi | Pengganti untuk tes |
| --- | --- | --- |
| `Clock.nowUtc()` dan `elapsed()` | `SystemClock` untuk tanggal dan stopwatch monoton untuk timer | `FakeClock` |
| `RandomSource.nextInt(upperExclusive)` | `SecureRandom` memakai `Random.secure()` | `SequenceRandom` dengan urutan tetap |
| `SessionStore.load()`, `commit(expectedRevision, change)`, `reset(expectedRevision)` | `DriftSessionStore` | `InMemorySessionStore` |
| `WordBankRepository.readBundle()` | `AssetJsonWordBank` membaca dan memvalidasi JSON saat impor | `InMemoryWordBank` |
| `BillingGateway.offers()`, `buy(productId)`, `restore()`, `updates`, `complete(purchase)`, `manage()` | `PlayBilling` dan tautan kelola Play | `FakeBilling` |
| `PrivacyShield.setProtected(enabled)` | `AndroidPrivacyShield` melalui `MethodChannel` | `NoopPrivacyShield` atau simulasi gagal |

## Kontrak domain Dart 3

`lib/features/game/domain/` hanya mengimpor pustaka Dart dan berkas domain. Semua nilai bersifat tetap. `Id` berarti `String` stabil, bukan nama atau nomor urut. Koleksi disalin dan dibekukan. Tanda `?` berarti nilai boleh kosong.

| Tipe | Nilai atau bidang |
| --- | --- |
| `Role` | `mortal, vampire, phantom, jester, reaper` |
| `Faction` | `good` untuk Mortal dan Reaper, `infiltrator` untuk Vampire dan Phantom, `solo` untuk Jester |
| `Player` | `(Id id, String name, int seat)`. Nama setelah trim wajib terisi. ID dan kursi unik per ronde. |
| `RoleConfig` | `(int total, int vampire, int phantom, int jester, int reaper)` dengan getter `mortal` |
| `Category` | `(Id id, String name, bool premium, int position)` |
| `WordPair` | `(Id id, Id categoryId, String a, String b, Level level)`. `Level` bernilai `mudah, sedang, sulit`. |
| `TimerDuration` | `off, seconds10, seconds15, seconds20` setara 0, 10, 15, 20 detik |
| `RoundPhase` | `setup, dealClosed, dealPeeking, dealOpen, tableClue, confirmEliminate, revealRole, reaperPickTarget, confirmReaperPull, revealPulledRole, jesterWinSplash, factionWinSplash, roundResult, sessionScoreboard, cancelled` |
| `Turn` | `(Id picked, Id? pulled)`. Satu entri untuk satu keputusan meja beserta efeknya. |
| `RoundState` | `(Id id, int revision, RoundPhase phase, List<Player> players, RoleConfig config, TimerDuration timer, WordPair pair, Category category, bool aIsOriginal, bool jesterUsesSimilarWord, Map<Id,Role> roles, Id firstSpeaker, int nextSeat, Id? candidate, List<Turn> turns, Faction? winner)` |
| `ScoreDelta` | `(Id playerId, bool won, int base, int survival, int clean, int pull)`. `bonus = survival + clean + pull`, `total = base + bonus`. |
| `RoundResult` | `(Id roundId, Faction winner, String original, String similar, Category category, Map<Id,Role> roles, List<ScoreDelta> scores)` |
| `Standing` | `(Id playerId, int total, int wins, int bonus, int rank)` |
| `SessionSummary` | `(Id sessionId, int completedRounds, List<Standing> standings)` |

`setup` dan `sessionScoreboard` dapat ada tanpa objek ronde. `RoundState` baru dibuat saat pembagian dimulai. Pemain aktif dihitung dari peserta dikurangi semua `picked` dan `pulled`. Urutan kursi dimulai dari nol. `nextSeat` adalah kursi pertama yang belum membuka kartu, atau `players.length` jika semua sudah membuka.

**Operasi publik** berikut memakai notasi kontrak. `RoundEngine` menerima satu `RandomSource` saat dibuat. Operasi selain pengacakan deterministik.

```text
preset(int total, {bool reaperAtSix = false}) → RoleConfig
validate(List<Player> players, RoleConfig config) → Set<Violation>
draw(List<WordPair> eligible, Set<Id> used, Id? cancelledPair) → Draw
start(Id id, List<Player> players, RoleConfig config, TimerDuration timer,
      Category category, WordPair pair) → RoundState
apply(RoundState state, Command action) → Transition
result(RoundState state) → RoundResult
rank(Id sessionId, List<Player> roster, List<RoundResult> results) → SessionSummary
```

`Draw` memuat `(WordPair pair, Set<Id> clearUsed)`. `Command` adalah union tertutup berisi `peek`, `closePeek`, `open`, `pass`, `choose(Id)`, `dismiss`, `confirm`, `advance`, `cancel`, dan `showScores`. `choose` serta `confirm` mengikuti konteks meja atau Reaper. `Transition` menghasilkan `Accepted(next)` atau `Rejected(violation)` tanpa mutasi. Tolak aksi di fase yang salah, target tidak aktif, revisi kedaluwarsa, atau pembukaan ulang. `result` hanya sah mulai `roundResult`. `rank` menerima hasil unik per ID ronde. Pra-kondisi gagal pada `start` atau `draw` mengembalikan kesalahan domain sebelum ada penulisan.

## Persiapan dan pengacakan

Jumlah pemain harus sama dengan `total`. Semua hitungan bilangan bulat. Terapkan `total >= 3`, `Vampire >= 1`, masing-masing Phantom, Jester, dan Reaper dalam `0..1`. Hitung `Mortal = total - Vampire - Phantom - Jester - Reaper`. Wajib `Mortal >= 2` dan `Mortal > Vampire`. Periksa lagi setelah perubahan daftar pemain dan sebelum mulai. Tampilkan alasan di P08 atau P10.

| Pemain | Mortal | Vampire | Phantom | Jester | Reaper |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 3 | 2 | 1 | 0 | 0 | 0 |
| 4 | 3 | 1 | 0 | 0 | 0 |
| 5 | 3 | 1 | 1 | 0 | 0 |
| 6 | 3 | 1 | 1 | 1 | 0 |
| 7 | 3 | 1 | 1 | 1 | 1 |
| 8 | 4 | 1 | 1 | 1 | 1 |
| 9 | 4 | 2 | 1 | 1 | 1 |
| 10 | 5 | 2 | 1 | 1 | 1 |
| n > 10 | n - V - 3 | V = 2 + floor((n - 9) / 3) | 1 | 1 | 1 |

Untuk enam pemain, alternatifnya mengganti Jester dengan Reaper. Di atas sepuluh, aturan memberi rentang tiga sampai empat pemain per tambahan Vampire. Keputusan v1 memakai interval tiga dengan kenaikan pada 12, 15, 18, dan seterusnya. Pada 12 pemain hasilnya 6 Mortal dan 3 Vampire. Tidak ada batas atas pemain atau ronde.

1. Iris pilihan kategori dengan kategori terbuka. `Acak` memakai pilihan terbuka jika ada, atau semua yang terbuka bila tanpa pilihan. Jika seluruh pilihan terkunci setelah Premium berakhir, gunakan `Acak` dari enam kategori Gratis dan tampilkan P12. Jangan mengubah ronde berjalan.
2. Misalkan `E` himpunan ID pasangan dalam gabungan kategori efektif dan `U` riwayat sesi. Undi merata dari `E - U`. Hanya jika selisih kosong, keluarkan **seluruh ID dalam E saja** dari `U` dan undi dari `E`. Pergantian kategori tidak menghapus riwayat lainnya. Simpan `U' = (U - clearUsed) ∪ {pair.id}` bersama ronde. Arah terbalik tetap satu ID.
3. Ronde batal tetap menghabiskan pasangan. Saat mengulang, kecualikan ID yang bocor juga pada awal siklus baru. Bila bank rusak atau tidak ada pengganti, kembali ke persiapan dengan penjelasan. Jangan membuka kategori terkunci.
4. Tentukan arah A/B dengan peluang sama. Acak multiset peran memakai Fisher-Yates, lalu bagikan sesuai kursi. Jika ada Jester, undi kata Mortal atau Vampire dengan peluang 50:50 dan simpan pilihannya bersama ronde. Saat ronde dimulai, undi pembuka clue secara merata dari pemain aktif selain Phantom. Saat kembali ke meja setelah eliminasi beserta efek Reaper, Phantom yang masih aktif ikut undian. Lewati pembicara terakhir jika ada kandidat lain. Simpan hasil undian dan pulihkan pembicara yang tersimpan. Tombol pemain berikutnya dan timer yang habis meneruskan giliran sesuai urutan kursi aktif. Setelah timer habis, hitung mundur giliran berikutnya langsung berjalan.

## Mesin keadaan ronde

```mermaid
stateDiagram-v2
    [*] --> setup
    setup --> round : mulai valid
    state round {
        [*] --> dealClosed
        dealClosed --> dealPeeking : tarik
        dealPeeking --> dealClosed : lepas sebelum ambang
        dealPeeking --> dealOpen : ambang tercapai
        dealClosed --> dealOpen : ketuk
        dealOpen --> dealClosed : oper ke kursi berikut
        dealOpen --> tableClue : pemain terakhir
        tableClue --> confirmEliminate : pilih pemain aktif
        confirmEliminate --> tableClue : urungkan
        confirmEliminate --> revealRole : konfirmasi
        revealRole --> jesterWinSplash : Jester dipilih meja
        revealRole --> reaperPickTarget : Reaper dipilih meja
        revealRole --> check : peran lain
        reaperPickTarget --> confirmReaperPull : pilih satu target
        confirmReaperPull --> reaperPickTarget : ubah target
        confirmReaperPull --> revealPulledRole : konfirmasi tarikan
        revealPulledRole --> check : termasuk Jester ditarik
        state check <<choice>>
        check --> tableClue : lanjut
        check --> factionWinSplash : kubu menang
    }
    tableClue --> cancelled : konfirmasi batal
    dealOpen --> cancelled : pemulihan kartu gagal dan batal dikonfirmasi
    cancelled --> setup : ganti pasangan
    jesterWinSplash --> roundResult
    factionWinSplash --> roundResult
    roundResult --> sessionScoreboard
    roundResult --> setup : main lagi
    sessionScoreboard --> setup : main lagi
    round --> privacyCurtain : interupsi saat pembagian
    privacyCurtain --> round : pulihkan fase aman
    note right of privacyCurtain
        Lapisan P06 mempertahankan fase logis.
        Kembali tidak menjalankan ulang pembagian.
    end note
```

P26 hanya memilih kandidat. P27 mencatat satu keputusan meja saat dikonfirmasi. P31 menggabungkan pengungkapan Reaper dan pemilihan target. Reaper yang gugur **wajib menarik tepat satu pemain aktif lain**, termasuk saat sebelumnya tersisa tiga pemain. P32 boleh ditutup untuk mengganti target. Tidak ada aksi lewati, tarikan kedua, atau pemeriksaan kemenangan di tengah efek. Phantom gugur tanpa menebak.

Selesaikan satu giliran dengan mencatat semua yang gugur, menghitung bonus bertahan satu kali, lalu menentukan hasil dalam urutan berikut. Pengungkapan dan tombol `Lanjut` hanya mengatur waktu tampilan keputusan yang sudah tersimpan.

1. Jika `role(picked) == jester`, Jester menang sendiri. Jika `role(pulled) == jester`, ia gugur biasa.
2. Jika tidak ada Vampire maupun Phantom aktif, Kubu Baik menang.
3. Jika `active.length <= 2` dan masih ada Vampire atau Phantom, Kubu Penyusup menang.
4. Selain itu kembali ke meja. Meja mengatur clue dan diskusi. Timer dimulai manual, berhenti di nol, dan tidak mengirim perintah eliminasi.

## Skor

`won` mengikuti kubu pemenang meski pemain lebih dahulu gugur. Hanya Jester yang dipilih meja dapat menang solo. Poin dasar saat kalah selalu nol. Bonus tetap berlaku jika salah satu kubu menang. Saat Jester menang, hanya Jester mendapat 200 poin dan semua pemain lain mendapat 0, termasuk bonus bertahan dan tarikan.

| Penerima | Dasar jika menang | Bonus |
| --- | ---: | --- |
| Mortal | 100 | 40 jika Baik menang tanpa Mortal atau Reaper gugur |
| Reaper | 100 | 40 dengan syarat bersih yang sama. Tarikan Vampire atau Phantom memberi 50, Jester 30, Mortal 0. |
| Vampire | 150 | `min(20 × k, 80)` |
| Phantom | 180 | `min(30 × k, 120)` |
| Jester | 200 | 0 |

`k` adalah jumlah pilihan meja yang selesai ketika pemain tersebut masih aktif **setelah** semua efek. Tarikan tidak menambah giliran. Jika Jester menang, bonus yang terkumpul selama ronde itu bernilai 0. Jika Reaper menarik penyusup terakhir saat tinggal tiga pemain, Baik menang dan Reaper mendapat 150.

Jumlahkan poin, kemenangan, dan bonus per ID pemain dari ronde selesai. Urutkan menurun menurut total, lalu jumlah menang, lalu total bonus. Jika ketiganya sama, bagikan peringkat yang sama. Urutan kursi hanya menstabilkan tampilan. Ronde batal tidak menambah skor maupun jumlah ronde.

## Bank kata dan penyimpanan Drift

Konversi [bank kata](../../../Designs/Hayooo/WORD_LIST.md) ke `assets/data/word_bank.json`. Gunakan ID kategori yang sama dengan nama ikon di [manifes](../../../Designs/Hayooo/assets/manifest.json). Contoh berikut hanya memuat satu baris.

```json
{
  "version": 1,
  "categories": [{
    "id": "makanan-minuman", "name": "Makanan & Minuman",
    "position": 1, "access": "free",
    "pairs": [
      {"id": "mm-001", "wordA": "Kopi", "wordB": "Teh", "difficulty": "Sedang"}
    ]
  }]
}
```

Validasi 10 kategori × 30 pasangan. Gratis mencakup Makanan & Minuman, Tempat, Benda & Kendaraan, Hewan & Alam, Aktivitas & Profesi, serta Misteri & Gotik (180). Premium mencakup Hiburan & Digital, Emosi & Situasi, Tokoh, serta Negara (120). Terima `Mudah`, `Sedang`, atau `Sulit` tanpa filter di v1. Tolak ID ganda, teks kosong, A sama dengan B, serta duplikat lintas kategori setelah trim, normalisasi spasi, penyamaan huruf kecil, dan pengurutan A/B. Pertahankan ejaan asli saat ditampilkan.

Impor dalam satu transaksi saat versi konten naik. Perbarui berdasarkan ID, jangan daur ulang ID untuk pasangan lain. Tandai baris lama tidak aktif. Tunda penggantian teks yang dirujuk ronde aktif sampai ronde selesai. Kegagalan impor mempertahankan bank valid sebelumnya. Pada instalasi pertama yang gagal, blokir mulai dan sediakan coba lagi.

### Skema awal

ID dan enum disimpan sebagai teks stabil, hitungan sebagai integer, dan waktu absolut sebagai milidetik UTC. Aktifkan `PRAGMA foreign_keys = ON` untuk setiap koneksi. `PK` berarti kunci primer, `FK` berarti kunci asing, `UQ` berarti unik. Semua kolom wajib kecuali yang bertanda `?`.

| Tabel | Kolom, relasi, dan indeks |
| --- | --- |
| `bank_meta` | `id PK CHECK(id=1), version`. Versi skema Drift dikelola terpisah. |
| `categories` | `id PK, name, position, access, enabled`. Batasi akses ke `free/premium`. Indeks `(enabled, access, position)`. |
| `word_pairs` | `id PK, category_id FK categories, word_a, word_b, difficulty, enabled`. Indeks `(category_id, enabled)`. |
| `players` | `id PK, name, seat_order? UQ`. Kursi kosong menandai pemain yang keluar dari daftar. |
| `sessions` | `id PK, singleton UQ CHECK(singleton=1), revision, setup_step, config_json, timer_seconds, category_mode, completed_rounds`. Batasi detik ke `0,10,15,20`. |
| `session_categories` | `(session_id FK sessions, category_id FK categories) PK`. Simpan pilihan manual di sini. |
| `session_players` | `(session_id FK sessions, player_id FK players) PK, seat_order?, total, wins, bonus`. `UQ(session_id, seat_order)`. |
| `rounds` | `id PK, session_id FK sessions, attempt, pair_id FK word_pairs, a_is_original, status, winner?`. `UQ(session_id, attempt)` dan indeks `(session_id, status)`. Status `playing, finished, cancelled`. |
| `active_rounds` | `session_id PK FK sessions, round_id UQ FK rounds, phase, next_seat, speaker_id FK players, candidate_id? FK players, remaining_ms?, snapshot_version`. Satu penunjuk pemulihan sampai keluar dari hasil. |
| `round_players` | `(round_id FK rounds, player_id FK players) PK, seat_order, role`. `UQ(round_id, seat_order)`. |
| `turns` | `(round_id FK rounds, seq) PK, picked_id, pulled_id?`. Masing-masing ID bersama `round_id` merujuk PK `round_players`. `UQ(round_id, picked_id)`. |
| `round_scores` | `(round_id, player_id) PK FK round_players, won, base, survival, clean, pull`. Indeks `(player_id, round_id)`. |
| `used_word_pairs` | `(session_id FK sessions, pair_id FK word_pairs) PK`. Satu entri per pasangan dalam siklus saat ini. |

Gunakan `ON DELETE CASCADE` dari sesi ke tabel anak dan dari ronde ke rincian. Batasi penghapusan referensi pemain serta bank kata dengan `RESTRICT`. Pastikan ID ronde aktif milik sesi yang sama. Simpan `entitlement_cache` sebagai entri terpisah di penyimpanan aman. Token pembelian tidak masuk Drift. Kecualikan data privat dari backup Android.

- **Mulai.** Bekukan konfigurasi dan urutan pemain selama ronde. Simpan perubahan stok, pasangan, arah, kursi, peran, pembicara, dan fase awal sekaligus. Saat memilih Main lagi, isi kembali pemain, komposisi, kategori yang masih terbuka, dan timer terakhir. Perubahan nama atau kursi antarronde mempertahankan ID. Pemain yang keluar tetap punya skor sampai reset.
- **Transisi.** Bandingkan `sessions.revision` dengan revisi perintah lalu naikkan dalam transaksi yang sama. Baris yang tidak berubah berarti perintah usang. Simpan target Reaper pada baris giliran yang sama. Setelah penentuan pemenang, simpan fase pengungkapan dan pemenang tanpa menerima pilihan berikutnya.
- **Hasil.** Saat masuk `roundResult`, ubah `playing` ke `finished` sekali, tulis seluruh `round_scores`, perbarui agregat dan jumlah ronde selesai dalam satu transaksi. Abaikan pengulangan transaksi yang sudah selesai. Papan skor dapat dibangun ulang dari rincian. Lepas penunjuk pemulihan saat meninggalkan hasil.
- **Batalkan ronde.** P41 menandai ronde sebagai `cancelled`, membuang penunjuk aktif dan rincian privat, mempertahankan ID pasangan terpakai serta poin ronde sebelumnya. Simpan ID pasangan bocor melalui percobaan terakhir yang batal. Tidak ada skor atau pemenang untuk ronde ini.
- **Reset sesi.** P42 hanya tersedia di luar ronde. Hapus sesi beserta ronde, skor, dan riwayat kata. Buat sesi kosong dari `players` yang masih memiliki kursi. **Nama dan urutan duduk tetap tersimpan.** Bersihkan entri pemain tanpa kursi yang sudah tidak dirujuk. Bank kata dan akses Premium tetap ada. Kembali ke P02.

## Navigasi dan privasi

`go_router` memilih rute dari fase yang sah. Gunakan penggantian rute selama ronde. Parameter URL, `extra`, riwayat Navigator, dan state restorasi tidak boleh membawa rahasia. Tolak tautan langsung yang melompati fase. P06 dan lembar konfirmasi berada di atas layar induk.

| Layar | Rute | Isi atau kondisi |
| --- | --- | --- |
| P01, P02, P03 | `/splash`, `/` | Muat penyimpanan, lalu Home baru atau sesi aktif. `Lanjut main` mengikuti fase tersimpan. |
| P04, P05 | `/how-to-play`, `/how-to-play/roles` | Alur dan lima peran di luar ronde |
| P06 | `/privacy-curtain` | Lapisan privat tanpa entri riwayat |
| P07, P08 | `/setup/players` | Daftar dan batas minimal pemain |
| P09, P10 | `/setup/roles` | Preset atau komposisi tidak valid |
| P11, P12 | `/setup/category` | Kategori, timer, dan peralihan ke Gratis |
| P13, P14, P15, P16a, P16b | `/premium`, `/premium/status` | Penawaran, aktif, berakhir, memeriksa, offline |
| P17, P18, P19, P20, P21, P22 | `/round/deal` | Tertutup, tarik, kata saja, Reaper, Phantom, pemain terakhir. Jester memakai tata letak P20 dengan labelnya sendiri. P22 hanya mengganti aksi akhir. |
| P23, P24, P25, P41 | `/round/table` | Timer berjalan, habis, mati, atau lembar batal |
| P26, P27 | `/round/eliminate` | Pemain aktif dan konfirmasi pilihan |
| P28, P29, P30 | `/round/reveal` | Mortal, Vampire, Phantom gugur |
| P31, P32 | `/round/reveal/reaper` | Tarikan wajib dan konfirmasi |
| P33, P34 | `/round/reveal/target` | Target gugur, termasuk Jester yang ditarik |
| P35 | `/round/reveal/jester-win` | Jester dipilih meja |
| W01, W04 | `/round/win/mortal`, `/round/win/reaper` | Kemenangan Baik. Gunakan W04 jika Reaper menarik penyusup terakhir, selain itu W01. |
| W02, W03 | `/round/win/vampire`, `/round/win/phantom` | Kemenangan Penyusup. Gunakan W02 bila ada Vampire aktif, selain itu W03. |
| P36, P37, P38 | `/round/result` | Hasil Penyusup, Baik, Jester. Sorotan bersih hanya jika memenuhi syarat. |
| P39, P40, P42 | `/scoreboard` | Peringkat, keadaan kosong, dan lembar reset |

**Data yang boleh dilihat.** `RoundState` tetap privat di pengendali. Provider hanya mengirim `RoundView` khusus fase. Selama ronde, Home dan meja tidak menerima skor, kategori, pasangan, atau peran pemain aktif. Meja menerima nama, status, pembicara pertama, timer, dan label pemain gugur. P35 dan W01 sampai W04 hanya mengumumkan pemenang tanpa angka atau identitas peran pemain aktif. Abaikan contoh poin di ilustrasi sampai `roundResult`. Blokir papan skor, bantuan, setup, dan Premium saat ronde berjalan.

**Kartu sekali buka.** P17 dan P18 hanya membangun sampul serta kertas kosong. Ketuk atau tarik hingga `clamp(0,30 × jarak gerak, 72, 120)` dp. Setelah proteksi jendela aktif dan gerakan selesai, naikkan `nextSeat` dan simpan fase `dealOpen` secara atomik sebelum menampilkan kartu kursi `nextSeat - 1` sekali. P19 hanya mendapat kata asli untuk Mortal atau kata mirip untuk Vampire. Jester mendapat kata hasil undian beserta labelnya. Reaper mendapat kata asli beserta labelnya. Phantom hanya mendapat label. Jangan mengirim pasangan lengkap ke widget. TalkBack membaca isi hanya saat pengguna memindahkan fokus dengan sengaja.

**Kembali.** Pakai `PopScope` pada rute privat untuk menahan tombol dan gestur prediktif. Pada P18, tutup sampul tanpa menghabiskan giliran. Pada P19 sampai P22, hapus isi dan semantik seketika, lalu sisakan aksi oper atau mulai tanpa membuka ulang. Pada P17, keluar hanya ke Home aman dengan sesi tersimpan. P27 dan P32 dapat ditutup tanpa mencatat aksi. Kembali dari P31 tidak boleh melewati tarikan. Hapus isi kartu sebelum menampilkan nama berikutnya.

## Interupsi dan pemulihan

| Peristiwa | Tindakan |
| --- | --- |
| `inactive` | Di rute kartu, tutup isi, hentikan animasi, dan abaikan respons buka yang datang terlambat. Di Premium, biarkan lembar Google Play bekerja tanpa P06 atau pembatalan transaksi. |
| `hidden` atau `paused` | Pertahankan proteksi jendela dan pasang P06 untuk alur privat. Jeda timer dan simpan sisa waktu jika tersedia. Jangan mengandalkan callback ini untuk menyimpan keputusan permainan. |
| `resumed` | Setelah P06 ditutup sengaja, tampilkan sampul kartu yang belum dibuka atau aksi oper untuk kartu yang sudah terpakai. Timer hanya lanjut atas permintaan. Layar Billing kembali ke status transaksi tanpa tirai. |
| Proses dimulai ulang | Baca sesi dan revisi terakhir. Pulihkan langkah setup, kandidat, efek Reaper, pengungkapan, atau hasil. `dealPeeking` kembali tertutup. `dealOpen` yang sudah tercatat hanya menawarkan oper atau mulai. Jika proses mati tepat setelah penyimpanan tetapi sebelum kartu terlihat, prioritaskan kerahasiaan dan izinkan pembatalan ronde. |
| Snapshot tidak konsisten | Tutup layar privat. Jangan mengundi ulang atau menghapus sesi otomatis. Tawarkan coba lagi atau batalkan ronde dengan konfirmasi, tanpa mengubah skor sebelumnya. |

Dengarkan pembaruan Play sejak aplikasi mulai. Status tertunda tidak membuka akses. Validasi pembelian atau pemulihan, simpan hak akses secara idempoten, lalu panggil `completePurchase` bila diminta. Periksa kembali transaksi yang belum selesai setelah interupsi. Kegagalan jaringan tidak membuktikan langganan berakhir. Jangan memperpanjang cache karena callback berulang atau respons offline. Ikuti [ADR-005](./TECH_STACK.md) untuk batas cache. Akses yang berubah hanya memengaruhi pengundian berikutnya.

## Pemeriksaan wajib

- Pusatkan teks Indonesia di `core/copy/app_strings.dart`. Tes CI memindai string antarmuka, tooltip, dan label semantik tanpa membedakan kapitalisasi. Tolak pola `\b(vote|voting)\b` dan `FLAG_SECURE`. Gunakan “Pilih yang gugur”, “Oper”, “ronde”, dan “sesi”.
- Uji pohon widget dan semantik dengan kata serta nama kategori penanda pada setiap fase, termasuk tarik parsial, Kembali, P06, dan pemulihan. Larang data privat di log, pelacak provider, pesan kesalahan, dan argumen navigasi.
- Uji seluruh preset, stok gabungan yang habis sebagian, pembicara non-Phantom, dua jalur Jester, Reaper saat tersisa tiga pemain, batas bonus, seri penuh, dan ketukan ganda. Jalankan simulasi mati proses sebelum dan sesudah transaksi hasil serta reset.
- Pastikan tidak ada batas jumlah ronde, durasi sesi, atau jumlah giliran clue. Uji bahwa timer mencapai nol tanpa memilih pemain, mengubah fase, atau memaksa eliminasi.
