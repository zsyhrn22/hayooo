import 'package:flutter/foundation.dart' show immutable;
import 'package:hayooo/features/game/domain/composition.dart';
import 'package:hayooo/features/game/domain/types.dart';

/// How category selection resolves when starting a round.
enum CategoryMode {
  /// Draw from all open categories if manual selection is empty, otherwise
  /// from the open subset of [SetupState.selectedCategoryIds].
  random,

  /// Draw only from the open subset of [SetupState.selectedCategoryIds].
  manual,
}

/// Immutable state driving the 3-step setup flow (`P07`-`P12`).
@immutable
class SetupState {
  new({
    required List<Player> players,
    required this.config,
    required this.reaperAtSix,
    required this.timer,
    required this.categoryMode,
    required Set<String> selectedCategoryIds,
    this.premiumFallbackTriggered = false,
  }) : players = List<Player>.unmodifiable(players),
       selectedCategoryIds = Set<String>.unmodifiable(selectedCategoryIds);

  /// Initial empty-safe setup state with default preset for [players].
  factory fromPlayers(
    List<Player> players, {
    TimerDuration timer = TimerDuration.seconds15,
    CategoryMode categoryMode = CategoryMode.random,
    Set<String> selectedCategoryIds = const <String>{},
    bool reaperAtSix = false,
    RoleConfig? config,
    bool premiumFallbackTriggered = false,
  }) {
    final normalized = _reindexSeats(players);
    final resolvedConfig = normalized.length >= 3
        ? (config ?? preset(normalized.length, reaperAtSix: reaperAtSix))
        : const RoleConfig(
            total: 3,
            vampire: 1,
            phantom: 0,
            jester: 0,
            reaper: 0,
          );
    return SetupState(
      players: normalized,
      config: resolvedConfig,
      reaperAtSix: reaperAtSix,
      timer: timer,
      categoryMode: categoryMode,
      selectedCategoryIds: selectedCategoryIds,
      premiumFallbackTriggered: premiumFallbackTriggered,
    );
  }

  final List<Player> players;
  final RoleConfig config;
  final bool reaperAtSix;
  final TimerDuration timer;
  final CategoryMode categoryMode;
  final Set<String> selectedCategoryIds;

  /// True when every previously selected category became locked after Premium
  /// expired and the setup fell back to random open free categories (`P12`).
  final bool premiumFallbackTriggered;

  /// Current domain violations for [players] and [config].
  Set<Violation> get violations => validate(players, config);

  bool get canProceedFromPlayers =>
      players.length >= 3 &&
      !violations.contains(Violation.emptyName) &&
      !violations.contains(Violation.duplicateName);

  bool get isRoleConfigValid =>
      players.length >= 3 &&
      config.total == players.length &&
      violations.isEmpty;

  /// True when [config] matches the recommended preset for the player count.
  bool get isUsingPreset =>
      players.length >= 3 &&
      config == preset(players.length, reaperAtSix: reaperAtSix);

  /// Minimum Mortal count required given [config]'s vampire count.
  int get minRequiredMortals {
    final aboveVampire = config.vampire + 1;
    return aboveVampire > 2 ? aboveVampire : 2;
  }

  bool get isMortalLimitedByVampire => config.vampire >= 2;

  /// Resolves the open category IDs that will be eligible for word drawing.
  Set<String> effectiveOpenCategoryIds(
    List<Category> categories,
    bool premium,
  ) {
    final openIds = categories
        .where((category) => !category.premium || premium)
        .map((category) => category.id)
        .toSet();
    final intersection = selectedCategoryIds.intersection(openIds);
    if (categoryMode == CategoryMode.random && intersection.isEmpty) {
      return openIds;
    }
    return intersection;
  }

  SetupState copyWith({
    List<Player>? players,
    RoleConfig? config,
    bool? reaperAtSix,
    TimerDuration? timer,
    CategoryMode? categoryMode,
    Set<String>? selectedCategoryIds,
    bool? premiumFallbackTriggered,
  }) {
    return SetupState(
      players: players ?? this.players,
      config: config ?? this.config,
      reaperAtSix: reaperAtSix ?? this.reaperAtSix,
      timer: timer ?? this.timer,
      categoryMode: categoryMode ?? this.categoryMode,
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      premiumFallbackTriggered:
          premiumFallbackTriggered ?? this.premiumFallbackTriggered,
    );
  }
}

List<Player> _reindexSeats(List<Player> players) {
  return List<Player>.unmodifiable(<Player>[
    for (var i = 0; i < players.length; i++)
      Player(id: players[i].id, name: players[i].name, seat: i),
  ]);
}
