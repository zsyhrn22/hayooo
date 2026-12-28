// This layer must resolve with the Dart SDK alone.
// ignore_for_file: always_use_package_imports

import 'types.dart';

/// Recommended distribution, with a choice of special role at six seats.
RoleConfig preset(int total, {bool reaperAtSix = false}) {
  if (total < 3) throw Violation.tooFewPlayers;
  return RoleConfig(
    total: total,
    vampire: total < 9 ? 1 : 2 + (total - 9) ~/ 3,
    phantom: total >= 5 ? 1 : 0,
    jester: total >= 7 || (total == 6 && !reaperAtSix) ? 1 : 0,
    reaper: total >= 7 || (total == 6 && reaperAtSix) ? 1 : 0,
  );
}

/// Returns every setup issue so one edit need not hide another problem.
Set<Violation> validate(List<Player> players, RoleConfig config) {
  final ids = <String>{};
  final names = <String>{};
  final seats = <int>{};
  final issues = <Violation>{
    if (players.length != config.total) Violation.playerCountMismatch,
    if (config.total < 3) Violation.tooFewPlayers,
    if (config.vampire < 1) Violation.missingVampire,
    if (config.phantom < 0 || config.phantom > 1) Violation.invalidPhantom,
    if (config.jester < 0 || config.jester > 1) Violation.invalidJester,
    if (config.reaper < 0 || config.reaper > 1) Violation.invalidReaper,
    if (config.mortal < 2) Violation.tooFewMortals,
    if (config.mortal <= config.vampire) Violation.noMortalMajority,
  };
  for (final player in players) {
    final name = player.name.trim().toLowerCase();
    if (name.isEmpty) issues.add(Violation.emptyName);
    if (!names.add(name)) issues.add(Violation.duplicateName);
    if (player.id.trim().isEmpty) issues.add(Violation.invalidPlayerId);
    if (!ids.add(player.id)) issues.add(Violation.duplicateId);
    if (!seats.add(player.seat)) issues.add(Violation.duplicateSeat);
    if (player.seat < 0 || player.seat >= players.length) {
      issues.add(Violation.invalidSeat);
    }
  }
  return Set<Violation>.unmodifiable(issues);
}

/// Indonesian explanations without private card or participant data.
extension ViolationReason on Violation {
  /// Safe to show during setup or recovery.
  String get reason => switch (this) {
    Violation.tooFewPlayers => 'Butuh minimal 3 pemain.',
    Violation.playerCountMismatch => 'Sesuaikan peran dengan jumlah pemain.',
    Violation.emptyName => 'Isi nama setiap pemain.',
    Violation.duplicateName => 'Gunakan nama yang berbeda untuk tiap pemain.',
    Violation.invalidPlayerId => 'Data pemain tidak lengkap.',
    Violation.duplicateId => 'Pemain yang sama terdaftar dua kali.',
    Violation.duplicateSeat => 'Dua pemain menempati kursi yang sama.',
    Violation.invalidSeat => 'Periksa kembali urutan kursi.',
    Violation.missingVampire => 'Butuh minimal 1 Vampire.',
    Violation.invalidPhantom => 'Pilih 0 atau 1 Phantom.',
    Violation.invalidJester => 'Pilih 0 atau 1 Jester.',
    Violation.invalidReaper => 'Pilih 0 atau 1 Reaper.',
    Violation.tooFewMortals => 'Butuh minimal 2 Mortal.',
    Violation.noMortalMajority => 'Mortal harus lebih banyak dari Vampire.',
    Violation.noGoodMajority => 'Kubu Baik harus lebih banyak dari penyusup.',
    Violation.invalidRoundId => 'Data ronde tidak lengkap.',
    Violation.invalidPair => 'Data pasangan kata tidak valid.',
    Violation.noEligiblePair => 'Tidak ada pasangan kata lain. Ganti kategori.',
    Violation.staleRevision => 'Ronde sudah berubah. Periksa giliran terbaru.',
    Violation.invalidPhase => 'Aksi ini belum tersedia.',
    Violation.cardAlreadyOpened => 'Kartu ini sudah dibuka.',
    Violation.inactiveTarget => 'Pilih pemain yang masih aktif.',
    Violation.resultUnavailable => 'Hasil ronde belum tersedia.',
  };
}
