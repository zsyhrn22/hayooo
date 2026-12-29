import 'dart:async';

import 'package:hayooo/core/privacy/privacy_shield.dart';
import 'package:hayooo/features/game/application/round_controller.dart';
import 'package:hayooo/features/game/application/round_view.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:material_ui/material_ui.dart';

/// Coordinates window protection (`FLAG_SECURE`), `P06` privacy curtain state,
/// card concealment, and clue timer pausing across app lifecycle transitions.
///
/// Leaves `/premium` and `/premium/status` completely uninterrupted on
/// `AppLifecycleState.inactive` so Google Play Billing sheets operate cleanly.
class HayoooLifecycleGuard extends ChangeNotifier with WidgetsBindingObserver {
  new({
    required this.privacyShield,
    required this.roundController,
    required this.isPremiumRoute,
    this.isDealRoute,
    this.onPauseChanged,
  }) {
    WidgetsBinding.instance.addObserver(this);
    roundController.addListener(_syncWindowProtection);
    _syncWindowProtection();
  }

  final PrivacyShield privacyShield;
  final RoundController roundController;
  final bool Function() isPremiumRoute;
  final bool Function()? isDealRoute;
  final ValueChanged<bool>? onPauseChanged;

  bool _showCurtain = false;
  bool _protectedApplied = false;
  bool _disposed = false;

  bool get showCurtain => _showCurtain;

  /// Player name shown on `P06` without leaking roles, words, or categories.
  String? get curtainPlayerName {
    final currentView = roundController.view;
    return switch (currentView) {
      DealClosedView(:final playerName) => playerName,
      DealOpenView(:final playerName) => playerName,
      DealConsumedView(:final playerName) => playerName,
      _ => null,
    };
  }

  bool get _isDealPhase =>
      roundController.phase == RoundPhase.dealClosed ||
      roundController.phase == RoundPhase.dealPeeking ||
      roundController.phase == RoundPhase.dealOpen;

  void _syncWindowProtection() {
    if (_disposed) {
      return;
    }
    final shouldProtect = _isDealPhase || _showCurtain;
    if (shouldProtect == _protectedApplied) {
      return;
    }
    _protectedApplied = shouldProtect;
    unawaited(privacyShield.setProtected(enabled: shouldProtect));
  }

  /// Called by the router whenever navigation changes.
  void notifyRouteChanged() {
    _syncWindowProtection();
  }

  /// Dismisses `P06` only after an explicit user tap.
  void dismissCurtain() {
    if (!_showCurtain) {
      return;
    }
    _showCurtain = false;
    _syncWindowProtection();
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      if (isPremiumRoute()) {
        return;
      }
      if (_isDealPhase) {
        roundController.concealCard();
      }
      return;
    }
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      onPauseChanged?.call(true);
      if (isPremiumRoute() && !_isDealPhase) {
        return;
      }
      if (_isDealPhase) {
        roundController.concealCard();
        if ((isDealRoute?.call() ?? true) && !_showCurtain) {
          _showCurtain = true;
          _syncWindowProtection();
          notifyListeners();
        }
      } else if (roundController.phase == RoundPhase.tableClue) {
        final currentView = roundController.view;
        if (currentView is TableView &&
            (currentView.isTimerRunning ||
                currentView.isTimeUp ||
                roundController.isBusy)) {
          unawaited(roundController.pauseTimer());
        }
      }
      return;
    }
    if (state == AppLifecycleState.resumed) {
      onPauseChanged?.call(false);
      _syncWindowProtection();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    roundController.removeListener(_syncWindowProtection);
    WidgetsBinding.instance.removeObserver(this);
    unawaited(privacyShield.setProtected(enabled: false));
    super.dispose();
  }
}
