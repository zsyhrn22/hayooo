import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/game/domain/composition.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/setup/application/setup_state.dart';

/// Pure presentation controller managing the 3-step setup flow (`P07`-`P12`).
///
/// Uses domain validators directly without duplicating composition rules.
class SetupController extends ChangeNotifier {
  new({required SetupState initialState, String Function()? idGenerator})
    : _state = initialState,
      _idGenerator = idGenerator ?? _defaultIdGenerator();

  SetupState _state;
  final String Function() _idGenerator;

  SetupState get state => _state;

  static String Function() _defaultIdGenerator() {
    var counter = 0;
    return () {
      counter += 1;
      return 'p-${DateTime.now().microsecondsSinceEpoch}-$counter';
    };
  }

  void loadFromState(SetupState next) {
    _state = next;
    notifyListeners();
  }

  /// Adds a player and returns an Indonesian error string on invalid input, or
  /// `null` on success.
  String? addPlayer(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      return AppStrings.playerNameEmptyError;
    }
    final duplicate = _state.players.any(
      (player) => player.name.trim().toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) {
      return AppStrings.playerNameDuplicateError;
    }

    final nextPlayers = <Player>[
      ..._state.players,
      Player(id: _idGenerator(), name: trimmed, seat: _state.players.length),
    ];
    final nextConfig = _reconcileConfigForCount(nextPlayers.length);
    _state = _state.copyWith(players: nextPlayers, config: nextConfig);
    notifyListeners();
    return null;
  }

  /// Renames an existing player while preserving their stable [Player.id].
  String? renamePlayer(String playerId, String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      return AppStrings.playerNameEmptyError;
    }
    final duplicate = _state.players.any(
      (player) =>
          player.id != playerId &&
          player.name.trim().toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) {
      return AppStrings.playerNameDuplicateError;
    }

    final nextPlayers = _state.players
        .map(
          (player) => player.id == playerId
              ? Player(id: player.id, name: trimmed, seat: player.seat)
              : player,
        )
        .toList(growable: false);
    _state = _state.copyWith(players: nextPlayers);
    notifyListeners();
    return null;
  }

  /// Edits the roster before the minimum player count is checked.
  void removePlayer(String playerId) {
    final filtered = _state.players
        .where((player) => player.id != playerId)
        .toList(growable: false);
    if (filtered.length == _state.players.length) return;
    final reindexed = <Player>[
      for (var i = 0; i < filtered.length; i++)
        Player(id: filtered[i].id, name: filtered[i].name, seat: i),
    ];
    final nextConfig = _reconcileConfigForCount(reindexed.length);
    _state = _state.copyWith(players: reindexed, config: nextConfig);
    notifyListeners();
  }

  /// Moves a player from [oldIndex] to [newIndex] (post-removal index).
  void reorderPlayer(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _state.players.length) {
      return;
    }
    if (newIndex < 0 || newIndex >= _state.players.length) {
      return;
    }
    final mutable = List<Player>.of(_state.players);
    final moved = mutable.removeAt(oldIndex);
    mutable.insert(newIndex, moved);
    final reindexed = <Player>[
      for (var i = 0; i < mutable.length; i++)
        Player(id: mutable[i].id, name: mutable[i].name, seat: i),
    ];
    _state = _state.copyWith(players: reindexed);
    notifyListeners();
  }

  /// Restores the recommended preset for the current player count.
  void applyPreset({bool? reaperAtSix}) {
    final total = _state.players.length;
    if (total < 3) {
      return;
    }
    final nextReaperAtSix = reaperAtSix ?? _state.reaperAtSix;
    _state = _state.copyWith(
      reaperAtSix: nextReaperAtSix,
      config: preset(total, reaperAtSix: nextReaperAtSix),
    );
    notifyListeners();
  }

  /// Adjusts one special role via `− n +` stepper while preserving bounds.
  void updateRoleCount({int? vampire, int? phantom, int? jester, int? reaper}) {
    final current = _state.config;
    final nextVampire = (vampire ?? current.vampire).clamp(1, current.total);
    final nextPhantom = (phantom ?? current.phantom).clamp(0, 1);
    final nextJester = (jester ?? current.jester).clamp(0, 1);
    final nextReaper = (reaper ?? current.reaper).clamp(0, 1);
    final next = RoleConfig(
      total: _state.players.length >= 3 ? _state.players.length : current.total,
      vampire: nextVampire,
      phantom: nextPhantom,
      jester: nextJester,
      reaper: nextReaper,
    );
    _state = _state.copyWith(config: next);
    notifyListeners();
  }

  /// True if adding +1 keeps `Mortal >= 2` and `Mortal > Vampire`.
  bool canIncrementRole(Role role) {
    final current = _state.config;
    final next = switch (role) {
      Role.vampire => RoleConfig(
        total: current.total,
        vampire: current.vampire + 1,
        phantom: current.phantom,
        jester: current.jester,
        reaper: current.reaper,
      ),
      Role.phantom =>
        current.phantom >= 1
            ? null
            : RoleConfig(
                total: current.total,
                vampire: current.vampire,
                phantom: 1,
                jester: current.jester,
                reaper: current.reaper,
              ),
      Role.jester =>
        current.jester >= 1
            ? null
            : RoleConfig(
                total: current.total,
                vampire: current.vampire,
                phantom: current.phantom,
                jester: 1,
                reaper: current.reaper,
              ),
      Role.reaper =>
        current.reaper >= 1
            ? null
            : RoleConfig(
                total: current.total,
                vampire: current.vampire,
                phantom: current.phantom,
                jester: current.jester,
                reaper: 1,
              ),
      Role.mortal => null,
    };
    if (next == null) {
      return false;
    }
    return next.mortal >= 2 && next.mortal > next.vampire;
  }

  /// Applies fallback to random open free categories when every previously
  /// chosen category is locked (`P12`).
  void reconcileCategoriesForEntitlement({
    required List<Category> categories,
    required bool isPremiumActive,
  }) {
    final openIds = categories
        .where((category) => !category.premium || isPremiumActive)
        .map((category) => category.id)
        .toSet();
    final selected = _state.selectedCategoryIds;
    if (selected.isEmpty) {
      if (_state.premiumFallbackTriggered) {
        _state = _state.copyWith(premiumFallbackTriggered: false);
        notifyListeners();
      }
      return;
    }

    final remainingOpen = selected.intersection(openIds);
    if (remainingOpen.isEmpty) {
      _state = _state.copyWith(
        categoryMode: CategoryMode.random,
        selectedCategoryIds: const <String>{},
        premiumFallbackTriggered: true,
      );
      notifyListeners();
    } else if (remainingOpen.length != selected.length) {
      _state = _state.copyWith(
        selectedCategoryIds: remainingOpen,
        premiumFallbackTriggered: false,
      );
      notifyListeners();
    }
  }

  void selectRandomCategories() {
    _state = _state.copyWith(
      categoryMode: CategoryMode.random,
      selectedCategoryIds: const <String>{},
      premiumFallbackTriggered: false,
    );
    notifyListeners();
  }

  void selectAllOpenCategories(List<Category> categories, bool isPremium) {
    final openIds = categories
        .where((category) => !category.premium || isPremium)
        .map((category) => category.id)
        .toSet();
    _state = _state.copyWith(
      categoryMode: CategoryMode.manual,
      selectedCategoryIds: openIds,
      premiumFallbackTriggered: false,
    );
    notifyListeners();
  }

  void toggleCategory(String categoryId, {required bool isOpen}) {
    if (!isOpen) {
      return;
    }
    final next = Set<String>.of(_state.selectedCategoryIds);
    if (next.contains(categoryId)) {
      next.remove(categoryId);
    } else {
      next.add(categoryId);
    }
    _state = _state.copyWith(
      categoryMode: next.isEmpty ? CategoryMode.random : CategoryMode.manual,
      selectedCategoryIds: next,
      premiumFallbackTriggered: false,
    );
    notifyListeners();
  }

  void setTimer(TimerDuration timer) {
    if (_state.timer == timer) {
      return;
    }
    _state = _state.copyWith(timer: timer);
    notifyListeners();
  }

  RoleConfig _reconcileConfigForCount(int nextTotal) {
    if (nextTotal < 3) {
      return const RoleConfig(
        total: 3,
        vampire: 1,
        phantom: 0,
        jester: 0,
        reaper: 0,
      );
    }
    if (_state.players.length < 3 || _state.isUsingPreset) {
      return preset(nextTotal, reaperAtSix: _state.reaperAtSix);
    }
    final maxVampire = ((nextTotal - 1) ~/ 2).clamp(1, nextTotal);
    var vampire = _state.config.vampire.clamp(1, maxVampire);
    var phantom = _state.config.phantom.clamp(0, 1);
    var jester = _state.config.jester.clamp(0, 1);
    var reaper = _state.config.reaper.clamp(0, 1);
    // Trim optional roles only if needed so Mortal stays >= 2 and > Vampire.
    int minMortal() => vampire + 1 > 2 ? vampire + 1 : 2;
    int mortalLeft() => nextTotal - vampire - phantom - jester - reaper;
    if (mortalLeft() < minMortal()) reaper = 0;
    if (mortalLeft() < minMortal()) jester = 0;
    if (mortalLeft() < minMortal()) phantom = 0;
    if (mortalLeft() < minMortal()) {
      vampire = ((nextTotal - 2) ~/ 2).clamp(1, nextTotal);
    }
    return RoleConfig(
      total: nextTotal,
      vampire: vampire,
      phantom: phantom,
      jester: jester,
      reaper: reaper,
    );
  }
}
