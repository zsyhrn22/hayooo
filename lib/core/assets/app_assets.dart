/// Centralized Flutter asset bundle paths for Hayooo.
///
/// Mirrors the canonical asset library manifest (62 runtime SVGs, 9 active WebP
/// illustrations, 1 word bank JSON, and 2 font license files). Pure Dart with
/// zero external dependencies.
abstract final class AppAssets {
  // ---------------------------------------------------------------------------
  // Data & Licenses
  // ---------------------------------------------------------------------------

  static const String wordBank = 'assets/data/word_bank.json';

  static const String licenseBricolageGrotesque =
      'assets/licenses/bricolage-grotesque-OFL.txt';
  static const String licenseDmSans = 'assets/licenses/dm-sans-OFL.txt';

  static const List<String> allLicenses = <String>[
    licenseBricolageGrotesque,
    licenseDmSans,
  ];

  // ---------------------------------------------------------------------------
  // Brand SVGs (6)
  // ---------------------------------------------------------------------------

  static const String brandLockup = 'assets/svg/brand/hayooo-lockup.svg';
  static const String brandMark = 'assets/svg/brand/hayooo-mark.svg';
  static const String brandWordmark = 'assets/svg/brand/hayooo-wordmark.svg';
  static const String launcherBackground =
      'assets/svg/brand/launcher-background.svg';
  static const String launcherForeground =
      'assets/svg/brand/launcher-foreground.svg';
  static const String launcherMonochrome =
      'assets/svg/brand/launcher-monochrome.svg';

  // ---------------------------------------------------------------------------
  // Role SVGs (5)
  // ---------------------------------------------------------------------------

  static const String roleMortal = 'assets/svg/game/roles/mortal.svg';
  static const String roleVampire = 'assets/svg/game/roles/vampire.svg';
  static const String rolePhantom = 'assets/svg/game/roles/phantom.svg';
  static const String roleJester = 'assets/svg/game/roles/jester.svg';
  static const String roleReaper = 'assets/svg/game/roles/reaper.svg';

  static String roleIcon(String slug) {
    final normalized = slug.trim().toLowerCase();
    return switch (normalized) {
      'mortal' => roleMortal,
      'vampire' => roleVampire,
      'phantom' => rolePhantom,
      'jester' => roleJester,
      'reaper' => roleReaper,
      _ => throw ArgumentError.value(slug, 'slug', 'Unknown role slug'),
    };
  }

  // ---------------------------------------------------------------------------
  // Card SVGs (3)
  // ---------------------------------------------------------------------------

  static const String cardSecretBacking =
      'assets/svg/game/cards/secret-backing.svg';
  static const String cardSecretFace = 'assets/svg/game/cards/secret-face.svg';
  static const String cardSecretSleeve =
      'assets/svg/game/cards/secret-sleeve.svg';

  // ---------------------------------------------------------------------------
  // Ornament SVGs (3)
  // ---------------------------------------------------------------------------

  static const String ornamentPointedFrame =
      'assets/svg/game/ornaments/pointed-frame.svg';
  static const String ornamentResultSeal =
      'assets/svg/game/ornaments/result-seal.svg';
  static const String ornamentTableOrbit =
      'assets/svg/game/ornaments/table-orbit.svg';

  // ---------------------------------------------------------------------------
  // Category SVGs (10)
  // ---------------------------------------------------------------------------

  static const String categoryAktivitasProfesi =
      'assets/svg/icons/categories/aktivitas-profesi.svg';
  static const String categoryBendaKendaraan =
      'assets/svg/icons/categories/benda-kendaraan.svg';
  static const String categoryEmosiSituasi =
      'assets/svg/icons/categories/emosi-situasi.svg';
  static const String categoryHewanAlam =
      'assets/svg/icons/categories/hewan-alam.svg';
  static const String categoryHiburanDigital =
      'assets/svg/icons/categories/hiburan-digital.svg';
  static const String categoryMakananMinuman =
      'assets/svg/icons/categories/makanan-minuman.svg';
  static const String categoryMisteriGotik =
      'assets/svg/icons/categories/misteri-gotik.svg';
  static const String categoryNegara = 'assets/svg/icons/categories/negara.svg';
  static const String categoryTempat = 'assets/svg/icons/categories/tempat.svg';
  static const String categoryTokoh = 'assets/svg/icons/categories/tokoh.svg';

  static String categoryIcon(String slug) {
    final normalized = slug.trim().toLowerCase().replaceAll('_', '-');
    return switch (normalized) {
      'aktivitas-profesi' => categoryAktivitasProfesi,
      'benda-kendaraan' => categoryBendaKendaraan,
      'emosi-situasi' => categoryEmosiSituasi,
      'hewan-alam' => categoryHewanAlam,
      'hiburan-digital' => categoryHiburanDigital,
      'makanan-minuman' => categoryMakananMinuman,
      'misteri-gotik' => categoryMisteriGotik,
      'negara' => categoryNegara,
      'tempat' => categoryTempat,
      'tokoh' => categoryTokoh,
      _ => icCards,
    };
  }

  // ---------------------------------------------------------------------------
  // UI Icon SVGs (35)
  // ---------------------------------------------------------------------------

  static const String icAdd = 'assets/svg/icons/ui/add.svg';
  static const String icArrowBack = 'assets/svg/icons/ui/arrow-back.svg';
  static const String icArrowUp = 'assets/svg/icons/ui/arrow-up.svg';
  static const String icCards = 'assets/svg/icons/ui/cards.svg';
  static const String icCheck = 'assets/svg/icons/ui/check.svg';
  static const String icChevronDown = 'assets/svg/icons/ui/chevron-down.svg';
  static const String icChevronRight = 'assets/svg/icons/ui/chevron-right.svg';
  static const String icClose = 'assets/svg/icons/ui/close.svg';
  static const String icEdit = 'assets/svg/icons/ui/edit.svg';
  static const String icEyeOff = 'assets/svg/icons/ui/eye-off.svg';
  static const String icEye = 'assets/svg/icons/ui/eye.svg';
  static const String icFirstSpeaker = 'assets/svg/icons/ui/first-speaker.svg';
  static const String icHelp = 'assets/svg/icons/ui/help.svg';
  static const String icHome = 'assets/svg/icons/ui/home.svg';
  static const String icInfo = 'assets/svg/icons/ui/info.svg';
  static const String icLock = 'assets/svg/icons/ui/lock.svg';
  static const String icMoreVert = 'assets/svg/icons/ui/more-vert.svg';
  static const String icOffline = 'assets/svg/icons/ui/offline.svg';
  static const String icPassDevice = 'assets/svg/icons/ui/pass-device.svg';
  static const String icPause = 'assets/svg/icons/ui/pause.svg';
  static const String icPlay = 'assets/svg/icons/ui/play.svg';
  static const String icPlayerOut = 'assets/svg/icons/ui/player-out.svg';
  static const String icPlayers = 'assets/svg/icons/ui/players.svg';
  static const String icPremium = 'assets/svg/icons/ui/premium.svg';
  static const String icRemove = 'assets/svg/icons/ui/remove.svg';
  static const String icReorder = 'assets/svg/icons/ui/reorder.svg';
  static const String icReset = 'assets/svg/icons/ui/reset.svg';
  static const String icRestore = 'assets/svg/icons/ui/restore.svg';
  static const String icScore = 'assets/svg/icons/ui/score.svg';
  static const String icSettings = 'assets/svg/icons/ui/settings.svg';
  static const String icShuffle = 'assets/svg/icons/ui/shuffle.svg';
  static const String icTimer = 'assets/svg/icons/ui/timer.svg';
  static const String icVolumeOff = 'assets/svg/icons/ui/volume-off.svg';
  static const String icVolumeOn = 'assets/svg/icons/ui/volume-on.svg';
  static const String icWarning = 'assets/svg/icons/ui/warning.svg';

  // ---------------------------------------------------------------------------
  // Active WebP Illustrations (9; phantom-blank is intentionally excluded)
  // ---------------------------------------------------------------------------

  static const String illusHomeNightTable =
      'assets/images/home-night-table.webp';
  static const String illusHowToPeek = 'assets/images/how-to-peek.webp';
  static const String illusJesterWin = 'assets/images/jester-win.webp';
  static const String illusMortalWin = 'assets/images/mortal-win.webp';
  static const String illusPhantomWin = 'assets/images/phantom-win.webp';
  static const String illusPremiumDeck = 'assets/images/premium-deck.webp';
  static const String illusReaperPull = 'assets/images/reaper-pull.webp';
  static const String illusReaperWin = 'assets/images/reaper-win.webp';
  static const String illusVampireWin = 'assets/images/vampire-win.webp';

  // ---------------------------------------------------------------------------
  // Verification Manifest (62 SVGs + 9 WebPs + 1 JSON = 72 runtime assets)
  // ---------------------------------------------------------------------------

  static const List<String> allRuntimeAssets = <String>[
    // Data (1)
    wordBank,
    // Brand SVGs (6)
    brandLockup,
    brandMark,
    brandWordmark,
    launcherBackground,
    launcherForeground,
    launcherMonochrome,
    // Role SVGs (5)
    roleMortal,
    roleVampire,
    rolePhantom,
    roleJester,
    roleReaper,
    // Card SVGs (3)
    cardSecretBacking,
    cardSecretFace,
    cardSecretSleeve,
    // Ornament SVGs (3)
    ornamentPointedFrame,
    ornamentResultSeal,
    ornamentTableOrbit,
    // Category SVGs (10)
    categoryAktivitasProfesi,
    categoryBendaKendaraan,
    categoryEmosiSituasi,
    categoryHewanAlam,
    categoryHiburanDigital,
    categoryMakananMinuman,
    categoryMisteriGotik,
    categoryNegara,
    categoryTempat,
    categoryTokoh,
    // UI Icon SVGs (35)
    icAdd,
    icArrowBack,
    icArrowUp,
    icCards,
    icCheck,
    icChevronDown,
    icChevronRight,
    icClose,
    icEdit,
    icEyeOff,
    icEye,
    icFirstSpeaker,
    icHelp,
    icHome,
    icInfo,
    icLock,
    icMoreVert,
    icOffline,
    icPassDevice,
    icPause,
    icPlay,
    icPlayerOut,
    icPlayers,
    icPremium,
    icRemove,
    icReorder,
    icReset,
    icRestore,
    icScore,
    icSettings,
    icShuffle,
    icTimer,
    icVolumeOff,
    icVolumeOn,
    icWarning,
    // Active WebP Illustrations (9)
    illusHomeNightTable,
    illusHowToPeek,
    illusJesterWin,
    illusMortalWin,
    illusPhantomWin,
    illusPremiumDeck,
    illusReaperPull,
    illusReaperWin,
    illusVampireWin,
  ];
}
