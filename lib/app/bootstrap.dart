import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/game/application/round_controller.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/application/word_bank_repository.dart';
import 'package:hayooo/features/game/domain/scoring.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/premium/application/entitlement_controller.dart';
import 'package:hayooo/features/setup/application/setup_controller.dart';
import 'package:hayooo/features/setup/application/setup_state.dart';

/// Coordinates startup loading, word-bank synchronization, session recovery,
/// and deferred bank updates after a round finishes or cancels.
class AppBootstrapController extends ChangeNotifier {
  new({
    required this.sessionStore,
    required this.wordBankAsset,
    required this.roundController,
    required this.setupController,
    required this.entitlementController,
    this.syncWordBank,
    this.savedWordBank,
  });

  final SessionStore sessionStore;
  final WordBankRepository wordBankAsset;
  final RoundController roundController;
  final SetupController setupController;
  final EntitlementController entitlementController;
  final Future<void> Function(WordBankBundle bundle)? syncWordBank;
  final WordBankRepository? savedWordBank;

  bool _isReady = false;
  bool _isInitializing = false;
  bool _bankSyncDeferred = false;
  Future<void> _persistQueue = Future<void>.value();
  String? _errorMessage;
  WordBankBundle? _wordBank;
  WordBankBundle? _assetBank;
  SessionSnapshot? _snapshot;

  bool get isReady => _isReady;
  String? get errorMessage => _errorMessage;
  WordBankBundle? get wordBank => _wordBank;
  SessionSnapshot? get snapshot => _snapshot;

  List<Category> get categories => _wordBank?.categories ?? const <Category>[];

  int get completedRounds => _snapshot?.completedRounds ?? 0;

  bool get hasActiveRound => _snapshot?.activeRound != null;

  bool get hasActiveSession =>
      hasActiveRound ||
      completedRounds > 0 ||
      (_snapshot?.players.isNotEmpty ?? false) ||
      (_snapshot?.title.isNotEmpty ?? false);

  int? get activeRoundNumber => hasActiveRound ? completedRounds + 1 : null;

  /// Loads and validates the word bank, restores the saved session, and
  /// hydrates [setupController]. Never blocks startup on Play Billing network
  /// calls.
  Future<void> initialize() async {
    if (_isInitializing) {
      return;
    }
    _isInitializing = true;
    _errorMessage = null;
    notifyListeners();

    var bankLoaded = false;
    try {
      final loadedBank = await wordBankAsset.readBundle();
      _assetBank = loadedBank;
      _wordBank = loadedBank;
      bankLoaded = true;
      _bankSyncDeferred = syncWordBank != null;
      await syncBankIfDeferred();

      await roundController.restore();
      await reloadSnapshot();

      // Reconcile Play Billing asynchronously so offline launches stay instant.
      unawaited(
        entitlementController.ready.then(
          (_) => entitlementController.loadOffers(),
        ),
      );

      _isReady = true;
      _errorMessage = null;
    } on Object {
      _errorMessage = bankLoaded
          ? AppStrings.sessionDataCorruptError
          : 'Bank kata gagal dimuat. Pastikan aplikasi utuh lalu coba lagi.';
      _isReady = false;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  /// Re-reads the latest committed session snapshot from [sessionStore] and
  /// keeps [setupController] synchronized.
  Future<SessionSnapshot> reloadSnapshot() async {
    final loaded = await sessionStore.load();
    _snapshot = loaded;
    setupController.loadFromState(
      SetupState.fromPlayers(
        loaded.players,
        config: loaded.config,
        timer: loaded.timer,
        categoryMode: loaded.categoryMode,
        selectedCategoryIds: _wordBank == null
            ? loaded.selectedCategoryIds
            : loaded.selectedCategoryIds.intersection(
                _wordBank!.categories.map((category) => category.id).toSet(),
              ),
      ),
    );
    if (_wordBank != null) {
      setupController.reconcileCategoriesForEntitlement(
        categories: _wordBank!.categories,
        isPremiumActive: entitlementController.state.isPremiumActive,
      );
    }
    notifyListeners();
    return loaded;
  }

  /// Persists the current [setupController] state against the latest session
  /// revision, serialized so rapid navigation never collides on revisions.
  Future<void> persistSetup({SetupStep step = SetupStep.category}) {
    final setup = setupController.state;
    final sessionId = _snapshot?.sessionId;
    final op = _persistQueue.then((_) async {
      final latest = await sessionStore.load();
      if (latest.activeRound != null || latest.sessionId != sessionId) return;
      await sessionStore.saveSetup(
        expectedRevision: latest.sessionRevision,
        players: setup.players,
        config: setup.players.length >= 3 ? setup.config : null,
        timer: setup.timer,
        setupStep: step,
        categoryMode: setup.categoryMode,
        selectedCategoryIds: setup.selectedCategoryIds,
      );
      _snapshot = await sessionStore.load();
      notifyListeners();
    });
    _persistQueue = op.catchError((Object _) {});
    return op;
  }

  Future<void> changeSession(Future<void> Function() change) async {
    await _persistQueue;
    if (!await roundController.changeSession(change)) {
      throw StateError('A game action is still running');
    }
    await syncBankIfDeferred();
    await reloadSnapshot();
  }

  /// Runs a deferred word-bank sync after a round finishes or is cancelled.
  Future<void> syncBankIfDeferred() async {
    final bank = _assetBank;
    if (syncWordBank == null || bank == null || !_bankSyncDeferred) return;
    try {
      await syncWordBank!(bank);
    } on Object {
      if (savedWordBank == null) return;
    }
    final installed = await savedWordBank?.readBundle() ?? bank;
    _wordBank = installed;
    _bankSyncDeferred = installed.version < bank.version;
    notifyListeners();
  }

  /// Computes the session summary leaderboard using the pure domain engine.
  SessionSummary buildSummary() {
    final snap = _snapshot;
    if (snap == null) {
      return SessionSummary(
        sessionId: 'session-0',
        completedRounds: 0,
        standings: const <Standing>[],
      );
    }
    return rankSession(snap.sessionId, snap.players, snap.completedResults);
  }

  /// Name lookup includes players who left after scoring.
  Map<String, String> buildPlayerNames() => _snapshot?.playerNames ?? const {};
}
