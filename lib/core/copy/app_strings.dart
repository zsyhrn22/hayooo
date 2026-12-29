/// Centralized Indonesian UI copy for Hayooo (47 screens: P01-P42, W01-W04).
///
/// Follows the v4.1 lexicon: `gugur`, `oper`, `ketuk`, `aktif`, `dtk`, `ronde`,
/// and `sesi`. Pure Dart with zero external dependencies.
abstract final class AppStrings {
  // ---------------------------------------------------------------------------
  // Common & Brand (P01)
  // ---------------------------------------------------------------------------

  static const String appName = 'Hayooo';
  static const String splashTagline = 'Permainan kata 1 HP offline';
  static const String back = 'Kembali';
  static const String cancel = 'Batal';
  static const String close = 'Tutup';
  static const String next = 'Lanjut';
  static const String done = 'Selesai';
  static const String save = 'Simpan';
  static const String ok = 'Oke';
  static const String loading = 'Memuat';
  static const String soundMute = 'Matikan suara';
  static const String soundUnmute = 'Nyalakan suara';

  // ---------------------------------------------------------------------------
  // Home (P02-P03)
  // ---------------------------------------------------------------------------

  static const String homeHeadline = 'Siapa penyusupnya?';
  static const String homeStartNew = 'Mulai main';
  static const String homeResumeSession = 'Lanjut main';
  static const String homeHowToPlay = 'Cara bermain';
  static const String homeScoreboard = 'Papan skor';
  static const String homePremium = 'Premium';
  static const String premiumActiveShort = 'Aktif';
  static const String homeActiveSessionLabel = 'Sesi aktif';
  static const String homeMenuSubtitleSessions = 'Grup & riwayat';
  static const String homeMenuSubtitleGuide = 'Alur & 5 peran';
  static const String homeMenuSubtitleScoreboard = 'Klasemen sesi';
  static const String homeMenuSubtitlePremium = '4 dek tambahan';

  static String completedRoundsLabel(int count) => '$count ronde';

  static String roundLabel(int round) => 'Ronde $round';

  static String activeRoundBadge(int round) => 'Ronde $round aktif';

  // ---------------------------------------------------------------------------
  // Saved sessions
  static const sessionsTitle = 'Sesi main';
  static const sessionCreate = 'Buat sesi';
  static const sessionRename = 'Ubah nama sesi';
  static const sessionDelete = 'Hapus sesi';
  static const sessionName = 'Nama sesi';
  static const sessionNameHint = 'Misalnya, Jumat malam';
  static const sessionNameError = 'Isi nama sesinya dulu.';
  static const sessionUntitled = 'Sesi pertama';
  static const sessionCurrent = 'Sesi saat ini';
  static const sessionRoundPending = 'Ronde tersimpan';
  static const sessionsEmpty = 'Belum ada sesi';
  static const sessionsEmptyBody =
      'Buat sesi untuk menyimpan pemain dan skor tiap grup.';
  static const sessionDeleteBody =
      'Pemain, skor, dan ronde di sesi ini akan terhapus.';
  static const sessionActionError =
      'Perubahan sesi belum tersimpan. Coba lagi.';
  static const retry = 'Coba lagi';
  static const resetSessionDataCta = 'Reset data sesi';
  static const sessionDataCorruptError =
      'Data sesi tersimpan bermasalah. Reset data sesi untuk mulai lagi.';
  static const roundOptions = 'Opsi ronde';
  static String finishedRoundBadge(int round) => 'Ronde $round selesai';
  static const cardOpenError = 'Kartu belum terbuka. Coba lagi.';
  static const roundActionError = 'Perubahan ronde belum tersimpan. Coba lagi.';

  static String sessionDeleteTitle(String name) => 'Hapus $name?';
  static String sessionOptions(String name) => 'Opsi sesi $name';
  static String sessionsCountLabel(int count) => '$count sesi tersimpan';
  static const String playerFallbackName = 'Pemain';

  // ---------------------------------------------------------------------------
  // How to Play (P04-P05)
  // ---------------------------------------------------------------------------

  static const String howToPlayTitle = 'Cara bermain';
  static const String howToPlayTabFlow = 'Alur main';
  static const String howToPlayTabRoles = 'Peran';
  static const String howToPlayIntro =
      'Semua pemain ikut bermain di 1 HP. Aplikasi menjaga rahasia kartu '
      'dan menghitung skor. Cara diskusi dan memilih pemain terserah kalian.';

  static const String howToPlayStep1Title = '1. Intip kartu';
  static const String howToPlayStep1Body =
      'Tarik dan tahan sampul untuk lihat kartumu. Lepas untuk menutup, '
      'lalu ketuk tombol oper dan serahkan HP.';

  static const String howToPlayStep2Title = '2. Kasih clue, lalu diskusi';
  static const String howToPlayStep2Body =
      'Mulai dari pemain yang ditunjuk. Beri clue 1 sampai 3 kata bergantian, '
      'lalu diskusikan siapa yang paling mencurigakan. Jika timer dipakai, '
      'giliran otomatis berpindah saat waktu habis.';

  static const String howToPlayStep3Title = '3. Pilih yang gugur';
  static const String howToPlayStep3Body =
      'Setelah meja sepakat, satu pemain mengetuk nama pilihannya di HP. '
      'Hanya peran pemain yang gugur yang dibuka. Jika ronde berlanjut, '
      'aplikasi mengundi pemain yang memulai clue lagi.';

  static const String howToPlayStep4Title = '4. Siapa yang menang?';
  static const String howToPlayStep4Body =
      'Ronde selesai jika Jester dipilih meja untuk gugur, semua penyusup '
      'gugur, atau tersisa paling banyak 2 pemain aktif dengan penyusup. '
      'Saat Jester menang, hanya Jester yang mendapat 200 poin.';

  static const String howToPlayExampleTitle = 'Contoh clue aman';
  static const String howToPlayExampleWordA = 'Lontong';
  static const String howToPlayExampleWordB = 'Ketupat';
  static const String howToPlayExampleClue =
      'Clue seperti "pendamping opor" cocok untuk keduanya tanpa membocorkan '
      'kata terlalu cepat.';

  static const String howToPlayClueRulesTitle = 'Aturan clue';
  static const String howToPlayClueRulesBody =
      '1 sampai 3 kata. Jangan sebut kata di kartu (termasuk potongan '
      'katanya), kata mirip, turunan kata, huruf awal, jumlah huruf, atau '
      'terjemahan.';

  static const String howToPlayTipTitle = 'Tips meja';
  static const String howToPlayTipBody =
      'Mulai dengan preset peran dan satu giliran clue per pemain. Nyalakan '
      'timer bila meja ingin tempo lebih cepat.';

  // Camps & Roles (P05 & shared)
  static const String campGood = 'Kubu Baik';
  static const String campInfiltrator = 'Kubu Penyusup';
  static const String campNeutral = 'Netral (Sendiri)';

  static const String roleMortal = 'Mortal';
  static const String roleVampire = 'Vampire';
  static const String rolePhantom = 'Phantom';
  static const String roleJester = 'Jester';
  static const String roleReaper = 'Reaper';

  static const String roleRequiredBadge = 'Wajib';
  static const String roleOptionalBadge = 'Opsional';

  static const String roleMortalDesc =
      'Dapat kata asli tanpa label peran. Menang jika semua Vampire dan '
      'Phantom gugur.';
  static const String roleVampireDesc =
      'Dapat kata mirip tanpa label peran. Menang jika tersisa paling banyak '
      '2 pemain aktif dan masih ada penyusup.';
  static const String rolePhantomDesc =
      'Tanpa kata. Ikut menang jika Vampire menang.';
  static const String roleJesterDesc =
      'Dapat label Jester dan kata asli (Mortal) atau kata mirip (Vampire), '
      'masing-masing dengan peluang 50%. Jika dipilih meja untuk gugur, '
      'Jester menang sendiri dan mendapat 200 poin. Pemain lain mendapat 0.';
  static const String roleReaperDesc =
      'Dapat kata asli dan label Reaper. Jika dipilih meja untuk gugur, '
      'wajib menarik 1 pemain aktif lain.';

  // ---------------------------------------------------------------------------
  // Privacy Curtain (P06)
  // ---------------------------------------------------------------------------

  static const String privacyCurtainTitle = 'Layar disembunyikan';
  static const String privacyCurtainBody =
      'Ketuk layar untuk kembali ke kartu tertutup.';
  static const String privacyCurtainCta = 'Ketuk untuk lanjut';
  static const String privacyCurtainDefaultCta = 'Lanjutkan buka kartu';

  static String privacyCurtainClosedTitle(String name) => 'Kartu $name ditutup';

  // ---------------------------------------------------------------------------
  // Setup: Players (P07-P08)
  // ---------------------------------------------------------------------------

  static const String setupPlayersTitle = 'Daftar pemain';
  static const String setupPlayersSubtitle =
      'Susun nama sesuai urutan duduk biar gampang oper HP.';
  static const String playerNameLabel = 'Nama pemain';
  static const String playerNameHint = 'Tulis nama pemain';
  static const String addPlayerSemantics = 'Tambah pemain';
  static const String editPlayerTitle = 'Ubah nama pemain';
  static const String removePlayerSemantics = 'Hapus pemain';
  static const String reorderPlayerSemantics = 'Ubah urutan duduk';
  static const String setupPlayersMinHelper =
      'Butuh minimal 3 pemain untuk mulai.';
  static const String playerNameEmptyError = 'Masukkan nama pemain dulu.';
  static const String playerNameDuplicateError = 'Nama pemain sudah dipakai.';

  static String playerCountLabel(int count) => '$count pemain';

  // ---------------------------------------------------------------------------
  // Setup: Roles (P09-P10)
  // ---------------------------------------------------------------------------

  static const String setupRolesTitle = 'Komposisi peran';
  static const String setupRolesSubtitle =
      'Pakai susunan saran atau atur perannya sendiri.';
  static const String rolePresetLabel = 'Susunan saran';
  static const String roleCustomLabel = 'Atur sendiri';
  static const String rolePresetJester = 'Preset Jester';
  static const String rolePresetReaper = 'Preset Reaper';
  static const String roleUsePreset = 'Pakai saran';
  static const String mortalAutoNote = 'Sisa pemain jadi Mortal.';
  static const String stepperDecreaseSemantics = 'Kurangi';
  static const String stepperIncreaseSemantics = 'Tambah';

  static String mortalRemainingError({
    required int minRequired,
    required bool limitedByVampire,
    bool limitedByInfiltrators = false,
  }) {
    if (limitedByInfiltrators) {
      return 'Kubu Baik harus lebih banyak dari penyusup. '
          'Sisakan minimal $minRequired Mortal.';
    }
    if (limitedByVampire) {
      return 'Mortal harus lebih banyak dari Vampire. '
          'Sisakan minimal $minRequired.';
    }
    return 'Sisakan minimal $minRequired Mortal.';
  }

  // ---------------------------------------------------------------------------
  // Setup: Category & Timer (P11-P12)
  // ---------------------------------------------------------------------------

  static const String setupCategoryTitle = 'Kategori & timer';
  static const String categorySectionTitle = 'Kategori kata';
  static const String categoryRandom = 'Acak';
  static const String categoryRandomSubtitle =
      'Pakai kategori yang bisa kamu mainkan';
  static const String categorySelectAll = 'Pilih semua';
  static const String categoryAllSelected = 'Semua dipilih';
  static const String categoryPremiumBadge = 'Premium';
  static const String categoryLockedSemantics = 'Kategori terkunci';
  static const String categoryFallbackBanner =
      'Premium sudah berakhir. Kategori gratis sekarang dipilih secara acak.';

  static const String timerSectionTitle = 'Timer jawab clue';
  static const String timerOff = 'Mati';
  static const String timer10s = '10 dtk';
  static const String timer15s = '15 dtk';
  static const String timer20s = '20 dtk';
  static const String startRoundCta = 'Mulai ronde';
  static const String setupStartingRoundLabel = 'Menyiapkan ronde…';

  static String timerSecondsLabel(int seconds) =>
      seconds <= 0 ? timerOff : '$seconds dtk';

  static String categoryDisplayName(String slug) => switch (slug) {
    'aktivitas-profesi' => 'Aktivitas & Profesi',
    'benda-kendaraan' => 'Benda & Kendaraan',
    'emosi-situasi' => 'Emosi & Situasi',
    'hewan-alam' => 'Hewan & Alam',
    'hiburan-digital' => 'Hiburan & Digital',
    'makanan-minuman' => 'Makanan & Minuman',
    'misteri-gotik' => 'Misteri & Gotik',
    'negara' => 'Negara',
    'tempat' => 'Tempat',
    'tokoh' => 'Tokoh',
    _ => slug,
  };

  // ---------------------------------------------------------------------------
  // Premium & Subscription Status (P13-P16b)
  // ---------------------------------------------------------------------------

  static const String premiumTitle = 'Hayooo Premium';
  static const String premiumHeadline = 'Buka 4 kategori kata tambahan';
  static const String premiumSubtitle =
      'Satu langganan untuk semua yang main di HP ini.';
  static const String premiumBenefitCategories =
      '4 kategori tambahan dengan 400 pasangan kata';
  static const String premiumBenefitOffline =
      'Bisa dimainkan offline selama langganan aktif';

  static const String premiumPriceUnavailable =
      'Harga belum tersedia. Coba cek lagi lewat Google Play.';
  static const String premiumCheckPriceCta = 'Cek harga';
  static const String premiumLoadingPrice = 'Mengecek harga…';
  static const String premiumOpeningPlay = 'Membuka Google Play…';

  static String formatMonthlyPrice(String localizedPrice) =>
      '$localizedPrice / bulan';

  static const String premiumSubscribeCta = 'Berlangganan';
  static const String premiumRestoreCta = 'Pulihkan langganan';
  static const String premiumRenewCta = 'Perpanjang langganan';
  static const String premiumManageCta = 'Kelola di Google Play';

  static const String premiumStatusActiveTitle = 'Premium aktif';
  static const String premiumStatusActiveBody =
      'Semua 10 kategori kata terbuka dan siap dipakai offline di HP ini.';
  static const String premiumStatusExpiredTitle = 'Langganan berakhir';
  static const String premiumStatusExpiredBody =
      'Ronde yang sedang berjalan tetap selesai seperti biasa. Perpanjang '
      'untuk membuka 4 kategori Premium lagi.';
  static const String premiumRestoringLabel = 'Memulihkan langganan…';
  static const String premiumRestoringBody =
      'Sedang memeriksa langganan aktif di Google Play.';
  static const String premiumOfflineError =
      'Butuh koneksi internet untuk memeriksa status langganan.';
  static const String premiumBillingUnavailable =
      'Layanan Google Play belum tersedia di versi aplikasi ini.';
  static const String premiumRestoreSuccess = 'Langganan berhasil dipulihkan.';
  static const String premiumRestoreNotFound =
      'Tidak ditemukan langganan aktif di akun Google Play ini.';

  static String premiumValidUntil(String formattedDate) =>
      'Masa aktif hingga $formattedDate';

  // ---------------------------------------------------------------------------
  // Secret Card Deal & Pass Device (P17-P22)
  // ---------------------------------------------------------------------------

  static const String cardOpenSemantics = 'Buka kartu';
  static const String cardCloseSemantics = 'Tutup kartu';
  static const String cardLiftHint = 'Tarik ke atas dan tahan';
  static const String cardPrivacyReminder =
      'Pastikan hanya kamu yang melihat layar.';
  static const String cardPeekHint = 'Angkat lebih tinggi';
  static const String cardSecretWordLabel = 'Kata rahasia';
  static const String cardReaperHint =
      'Jika dipilih meja untuk gugur, kamu wajib menarik 1 pemain aktif.';
  static const String cardJesterHint =
      'Buat meja memilihmu untuk gugur agar menang sendiri.';
  static const String cardPhantomEmpty = 'Tidak ada kata';
  static const String cardPhantomHint = 'Dengar clue pemain lain dulu.';
  static const String cardCloseAndStart = 'Mulai main';
  static const String cardPassingLabel = 'Mengoper kartu…';

  static String passDeviceTo(String name) => 'Oper HP ke $name';

  static String passToNext(String name) => 'Oper ke $name';

  static String cardsProgress(int current, int total) =>
      'Kartu $current dari $total';

  // ---------------------------------------------------------------------------
  // Game Table (P23-P25)
  // ---------------------------------------------------------------------------

  static const String tableTitle = 'Meja main';
  static const String tableTimerStart = 'Mulai timer';
  static const String tableTimerPause = 'Jeda timer';
  static const String tableTimerResume = 'Lanjutkan timer';
  static const String tableTimerReset = 'Atur ulang timer';
  static const String tableTimerPrepare = 'Siapkan timer';
  static const String tableTimeUpTitle = 'Waktu habis';
  static const String tableSelectOutCta = 'Pilih yang gugur';
  static const String tableCancelRoundAction = 'Batalkan ronde';
  static const String tableActivePlayersHeader = 'Pemain aktif';
  static const String tableOutPlayersHeader = 'Sudah gugur';
  static const String tablePlayerOutLabel = 'gugur';

  static String seatLabel(int seatNumber) => 'Kursi $seatNumber';

  static String tableSeatOutSemantics(String name, String? roleLabel) =>
      roleLabel == null ? '$name, gugur' : '$name, $roleLabel gugur';

  static String tableSeatCurrentSemantics(String name) => '$name, giliran clue';

  // ---------------------------------------------------------------------------
  // Select Player Out & Confirm Sheet (P26-P27)
  // ---------------------------------------------------------------------------

  static const String selectOutTitle = 'Pilih yang gugur';
  static const String confirmEliminateTitle = 'Konfirmasi gugur';
  static const String confirmReaperPullTitle = 'Konfirmasi tarikan';
  static const String eliminateConfirmBody =
      'Hanya peran pemain ini yang dibuka. Kata rahasia tetap terkunci.';
  static const String eliminateConfirmCta = 'Gugurkan';

  static String eliminateConfirmTitle(String name) => 'Gugurkan $name?';

  // ---------------------------------------------------------------------------
  // Role Reveal & Special Effects (P28-P35)
  // ---------------------------------------------------------------------------

  static const String revealBadgeLabel = 'Peran pemain';
  static const String revealMortalBody = 'Mortal gugur.';
  static const String revealVampireBody = 'Vampire gugur.';
  static const String revealPhantomBody = 'Phantom gugur.';
  static const String revealJesterBody = 'Jester gugur.';
  static const String tableNextSpeakerCta = 'Pemain berikutnya';

  static String tableActiveCount(int count) => '$count pemain aktif';

  static const String revealReaperTitle = 'Reaper gugur';
  static const String revealReaperBody =
      'Wajib menarik 1 pemain. Jika Jester ditarik, ia tidak menang.';
  static const String revealReaperTargetHeader = 'Pilih 1 pemain aktif';

  static const String reaperPullConfirmBody =
      'Pemain ini akan langsung gugur dan perannya dibuka.';
  static const String revealPulledTargetBody =
      'Ikut gugur karena ditarik Reaper.';
  static const String revealPulledJesterBody =
      'Jester ditarik Reaper, jadi gugur biasa dan tidak menang.';

  static const String jesterWinTitle = 'Jester menang';
  static const String jesterWinBody =
      'Meja memilih Jester untuk gugur. Ronde langsung selesai.';

  static String reaperPullTitle(String name) => 'Tarik $name ikut gugur?';

  static String reaperPullCta(String name) => 'Tarik $name';

  // ---------------------------------------------------------------------------
  // Win Moments (W01-W04): Team headlines without hardcoded points
  // ---------------------------------------------------------------------------

  static const String winMortalHeadline = 'Mortal menang';
  static const String winMortalBody = 'Semua penyusup sudah gugur.';

  static const String winVampireHeadline = 'Vampire menang';
  static const String winVampireBody =
      'Vampire berhasil bertahan hingga akhir ronde.';

  static const String winPhantomHeadline = 'Phantom menang';
  static const String winPhantomBody =
      'Phantom lolos sampai akhir tanpa tahu kata rahasia.';

  static const String winReaperHeadline = 'Reaper menang';
  static const String winReaperBody =
      'Reaper membantu menuntaskan seluruh penyusup di meja.';

  static const String viewRoundResultCta = 'Lihat hasil ronde';

  // ---------------------------------------------------------------------------
  // Round Result (P36-P38)
  // ---------------------------------------------------------------------------

  static const String roundResultTitle = 'Hasil ronde';
  static const String originalWordLabel = 'Kata asli';
  static const String similarWordLabel = 'Kata mirip';
  static const String categoryWordLabel = 'Kategori';
  static const String roundResultRolesHeader = 'Peran & skor ronde';
  static const String roundResultBreakdownHeader = 'Rincian poin';

  static const String bonusCleanWin = 'Menang bersih';
  static const String bonusSurvival = 'Bertahan';
  static const String bonusAccuratePull = 'Tarikan akurat';
  static const String bonusStopJester = 'Gagalkan Jester';

  static const String nextRoundCta = 'Ronde berikutnya';
  static const String backToHomeCta = 'Ke beranda';

  static String scorePoints(int pts) => pts > 0 ? '+$pts poin' : '$pts poin';

  static String totalScorePoints(int pts) => '$pts poin';

  static String bonusWinBase(int pts) => 'Menang (+$pts)';

  static String bonusLabelWithPoints(String label, int pts) => '$label (+$pts)';

  // ---------------------------------------------------------------------------
  // Scoreboard (P39-P40)
  // ---------------------------------------------------------------------------

  static const String scoreboardTitle = 'Papan skor';
  static const String scoreboardEmptyTitle = 'Belum ada skor';
  static const String scoreboardEmptyBody =
      'Skor muncul setelah ronde pertama selesai.';
  static const String scoreboardUnavailable = 'Skor sesi tidak tersedia.';
  static const String sessionViewScore = 'Lihat skor';
  static const String scoreboardResetSessionCta = 'Reset sesi';

  static String sessionSummaryLabel(int completedRounds, int playerCount) =>
      '$completedRounds ronde · $playerCount pemain';

  static String tieWinnerNote(int wins, int bonus) =>
      '$wins menang · +$bonus bonus';

  // ---------------------------------------------------------------------------
  // Confirmation Sheets: Cancel Round & Reset Session (P41-P42)
  // ---------------------------------------------------------------------------

  static const String cancelRoundTitle = 'Batalkan ronde ini?';
  static const String cancelRoundBody = 'Ronde ini tidak dihitung.';
  static const String cancelRoundScoreSafeNote =
      'Skor ronde sebelumnya tetap tersimpan.';
  static const String cancelRoundConfirmCta = 'Batalkan ronde';
  static const String cancelRoundKeepPlayingCta = 'Lanjut main';

  static const String resetSessionTitle = 'Reset sesi ini?';
  static const String resetSessionBody =
      'Semua skor kembali 0 dan riwayat kata dihapus. '
      'Daftar pemain tetap tersimpan.';
  static const String resetSessionConfirmCta = 'Reset sesi';
}
