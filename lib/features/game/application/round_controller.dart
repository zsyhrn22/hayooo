import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/game/application/clue_timer.dart';
import 'package:hayooo/features/game/application/round_view.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/domain/word_pool.dart';

/// Commands are rejected while another write is in flight. A caller can
/// retry a failed write against the same committed revision.
final class RoundController extends ChangeNotifier {
  new({required this._engine, required this._store, required this._clock});

  final RoundEngine _engine;
  final SessionStore _store;
  final Clock _clock;
  RoundState? _state;
  RoundResult? _committedResult;
  RoundPhase _phase = RoundPhase.setup;
  int _revision = 0;
  int _roundNumber = 0;
  bool _busy = false;
  bool _disposed = false;
  bool _showCard = false;
  bool _showPeek = false;
  bool _choosing = false;
  int _privacyEpoch = 0;
  late ClueTimer _timer;
  Timer? _ticker;
  int _timerPauseRequests = 0;
  int _timerExpirations = 0;

  int get revision => _revision;
  RoundPhase get phase => _phase;
  bool get isBusy => _busy;

  Future<bool> _run(Future<bool> Function() operation) async {
    if (_busy || _disposed) return false;
    _busy = true;
    try {
      return await operation();
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  void _install(RoundState? state, {int? remainingMs}) {
    _ticker?.cancel();
    _state = state;
    _committedResult = null;
    _showCard = false;
    _choosing = false;
    _phase = state?.phase ?? RoundPhase.setup;
    if (state != null) {
      _revision = state.revision;
      _timer = ClueTimer(
        clock: _clock,
        duration: state.timer,
        remainingMs: remainingMs,
      );
    }
  }

  Future<bool> restore() => _run(() async {
    concealCard();
    await _restoreSelectedSession();
    return true;
  });

  /// Freeze the outgoing round before selecting another session.
  Future<bool> changeSession(Future<void> Function() change) => _run(() async {
    concealCard();
    if (_phase == RoundPhase.tableClue &&
        (_timer.isRunning || _timer.isTimeUp)) {
      await _savePausedTimer();
    }
    await change();
    await _restoreSelectedSession();
    return true;
  });

  Future<void> _restoreSelectedSession() async {
    final saved = await _store.load();
    final active = saved.activeRound;
    _revision = saved.sessionRevision;
    _roundNumber =
        saved.completedRounds +
        (active?.phase == RoundPhase.roundResult ? 0 : 1);
    _install(
      active?.phase == RoundPhase.dealPeeking
          ? active!.copyWith(phase: RoundPhase.dealClosed)
          : active,
      remainingMs: saved.remainingMs,
    );
    if (active != null && active.phase == RoundPhase.roundResult) {
      _committedResult = saved.completedResults
          .where((result) => result.roundId == active.id)
          .firstOrNull;
    }
  }

  Future<bool> startRound({
    required String id,
    required WordBankBundle bank,
    required bool premium,
  }) => _run(() async {
    final saved = await _store.load();
    if (saved.activeRound != null || saved.config == null) return false;
    final categories = resolveEffectiveCategories(
      bank.categories,
      saved.selectedCategoryIds,
      premium: premium,
    );
    final draw = _engine.draw(
      bank.eligiblePairs(categories),
      saved.usedPairIds,
      saved.cancelledPairId,
    );
    final next = _engine.start(
      id,
      saved.players,
      saved.config!,
      saved.timer,
      bank.categories.singleWhere((c) => c.id == draw.pair.categoryId),
      draw.pair,
      revision: saved.sessionRevision + 1,
    );
    await _store.commitRoundStart(next, clearUsed: draw.clearUsed);
    _roundNumber = saved.completedRounds + 1;
    _install(next);
    return true;
  });

  Future<bool> dispatch(Command command) => _run(() async {
    final before = _state;
    if (before == null) return false;
    final transition = _engine.apply(before, command);
    if (transition is! Accepted) return false;
    final next = transition.next;
    if (_showCard) concealCard();
    final epoch = _privacyEpoch;
    RoundResult? committedResult;
    switch (next.phase) {
      case RoundPhase.cancelled:
        await _store.cancelRound(before.revision);
      case RoundPhase.sessionScoreboard || RoundPhase.setup:
        await _store.clearActivePointer(before.revision);
      case RoundPhase.roundResult:
        committedResult = _engine.result(next);
        await _store.commitRoundFinish(next, committedResult);
      case _:
        final keepTimer =
            next.phase == RoundPhase.confirmEliminate ||
            command is DismissSheet && next.phase == RoundPhase.tableClue;
        await _store.commitTransition(
          next,
          remainingMs: keepTimer ? _timer.remainingMs : null,
        );
    }
    _committedResult = committedResult;
    _revision = next.revision;
    _phase = next.phase;
    _choosing = false;
    _stopTicking();
    if (next.phase == RoundPhase.tableClue && command is! DismissSheet) {
      _timer.reset();
    }
    _showPeek = false;
    _showCard = next.phase == RoundPhase.dealOpen && epoch == _privacyEpoch;
    _state = switch (next.phase) {
      RoundPhase.cancelled ||
      RoundPhase.setup ||
      RoundPhase.sessionScoreboard => null,
      _ => next,
    };
    return true;
  });

  /// Synchronous so an interrupted opening cannot publish a late card.
  void concealCard() {
    _privacyEpoch++;
    if (!_showCard && !_showPeek) return;
    _showCard = false;
    _showPeek = false;
    if (!_disposed) notifyListeners();
  }

  /// Only the current seat can preview a word during a deliberate lift.
  void beginCardPeek() {
    if (_disposed ||
        _busy ||
        _showPeek ||
        (_phase != RoundPhase.dealClosed &&
            _phase != RoundPhase.dealPeeking &&
            _phase != RoundPhase.dealOpen)) {
      return;
    }
    _showPeek = true;
    notifyListeners();
  }

  void endCardPeek() {
    if (!_showPeek) return;
    _showPeek = false;
    notifyListeners();
  }

  DealOpenView? get cardPeek {
    final state = _state;
    if (!_showPeek || state == null) return null;
    final seat = state.phase == RoundPhase.dealOpen
        ? state.nextSeat - 1
        : state.nextSeat;
    return _cardForSeat(state, seat);
  }

  DealOpenView _cardForSeat(RoundState state, int seat) {
    final card = state.cardForSeat(seat);
    return DealOpenView(
      playerName: state.players[seat].name,
      seatIndex: seat,
      totalSeats: state.players.length,
      isLast: seat + 1 == state.players.length,
      word: card.word,
      role: card.label,
      note: switch (card.label) {
        Role.phantom => AppStrings.cardPhantomHint,
        Role.jester => AppStrings.cardJesterHint,
        Role.reaper => AppStrings.cardReaperHint,
        _ => '',
      },
    );
  }

  Future<bool> back() async {
    if (_phase == RoundPhase.dealOpen ||
        _busy &&
            (_phase == RoundPhase.dealClosed ||
                _phase == RoundPhase.dealPeeking)) {
      concealCard();
      return true;
    }
    if (_phase == RoundPhase.dealPeeking) {
      return await dispatch(ClosePeek(expectedRevision: revision));
    }
    if (_phase == RoundPhase.confirmEliminate ||
        _phase == RoundPhase.confirmReaperPull) {
      return await dispatch(DismissSheet(expectedRevision: revision));
    }
    if (!_choosing || _busy) return false;
    _choosing = false;
    notifyListeners();
    return true;
  }

  void beginElimination() {
    if (_busy || _phase != RoundPhase.tableClue) return;
    _stopTicking();
    _choosing = true;
    notifyListeners();
  }

  void _stopTicking() {
    _ticker?.cancel();
    _timer.pause();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (ticker) {
      if (_timer.isTimeUp) {
        ticker.cancel();
        _timerExpirations++;
        unawaited(_advanceExpiredTimer());
        return;
      }
      notifyListeners();
    });
  }

  Future<void> _advanceExpiredTimer() async {
    try {
      await nextSpeaker();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          context: ErrorDescription('advancing after the clue timer expired'),
        ),
      );
    }
  }

  void startTimer() {
    if (_busy || _phase != RoundPhase.tableClue || _choosing) return;
    _timer.start();
    if (!_timer.isRunning) return;
    _startTicker();
    notifyListeners();
  }

  /// Advances clockwise and starts a fresh clue countdown when enabled.
  Future<bool> nextSpeaker() => _run(() async {
    final state = _state;
    if (state == null || _phase != RoundPhase.tableClue || _choosing) {
      return false;
    }
    final active = state.activePlayers;
    if (active.length < 2) return false;
    final pauseRequests = _timerPauseRequests;
    final currentId = _resolveCurrentSpeakerId(state);
    final ordered = state.players.toList()
      ..sort((a, b) => a.seat.compareTo(b.seat));
    final startIdx = ordered.indexWhere((p) => p.id == currentId);
    final activeIds = active.map((p) => p.id).toSet();
    var nextId = currentId;
    for (var offset = 1; offset <= ordered.length; offset++) {
      final candidate = ordered[(startIdx + offset) % ordered.length];
      if (activeIds.contains(candidate.id)) {
        nextId = candidate.id;
        break;
      }
    }
    final next = state.copyWith(revision: revision + 1, currentSpeaker: nextId);
    await _store.commitTransition(next);
    if (_disposed) return true;

    _stopTicking();
    _timer.reset();
    _state = next;
    _revision = next.revision;
    if (pauseRequests == _timerPauseRequests) {
      _timer.start();
      if (_timer.isRunning) _startTicker();
    }
    return true;
  });

  String _resolveCurrentSpeakerId(RoundState state) {
    final active = state.activePlayers;
    if (active.isEmpty) return state.firstSpeaker;
    final activeIds = active.map((p) => p.id).toSet();
    final preferred = state.currentSpeaker;
    if (activeIds.contains(preferred)) return preferred;
    final ordered = state.players.toList()
      ..sort((a, b) => a.seat.compareTo(b.seat));
    final startIdx = ordered.indexWhere((p) => p.id == preferred);
    final safeStart = startIdx < 0 ? 0 : startIdx;
    for (var offset = 1; offset <= ordered.length; offset++) {
      final candidate = ordered[(safeStart + offset) % ordered.length];
      if (activeIds.contains(candidate.id)) return candidate.id;
    }
    return active.first.id;
  }

  /// Save paused time without issuing an elimination or phase command.
  Future<bool> pauseTimer({bool reset = false}) {
    // A foreground pause or navigation away can arrive during a turn write.
    _timerPauseRequests++;
    return _run(() async {
      if (_phase != RoundPhase.tableClue) return false;
      await _savePausedTimer(reset: reset);
      return true;
    });
  }

  Future<void> _savePausedTimer({bool reset = false}) async {
    _stopTicking();
    final next = _state!.copyWith(revision: revision + 1);
    await _store.commitTransition(
      next,
      remainingMs: reset ? null : _timer.remainingMs,
    );
    if (reset) _timer.reset();
    _state = next;
    _revision = next.revision;
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _state = null;
    _privacyEpoch++;
    super.dispose();
  }

  WinHeadline _winHeadline(RoundState state) => switch (state.winner!) {
    Faction.solo => WinHeadline.jester,
    Faction.good =>
      state.turns.last.pulled == null ? WinHeadline.mortal : WinHeadline.reaper,
    Faction.infiltrator =>
      state.activePlayers.any((p) => state.roles[p.id] == Role.vampire)
          ? WinHeadline.vampire
          : WinHeadline.phantom,
  };

  RoundView? get view {
    final state = _state;
    if (state == null || _disposed) return null;
    final players = state.players;
    final count = players.length;
    final seat = state.nextSeat;
    Player player(String id) => players.firstWhere((p) => p.id == id);
    Player? candidate() =>
        state.candidate == null ? null : player(state.candidate!);

    switch (state.phase) {
      case RoundPhase.dealClosed || RoundPhase.dealPeeking:
        return DealClosedView(
          playerName: players[seat].name,
          seatIndex: seat,
          totalSeats: count,
          progress: seat / count,
        );
      case RoundPhase.dealOpen:
        final name = players[seat - 1].name;
        if (!_showCard) {
          return DealConsumedView(
            playerName: name,
            seatIndex: seat - 1,
            totalSeats: count,
            isLast: seat == count,
          );
        }
        return _cardForSeat(state, seat - 1);
      case RoundPhase.tableClue when !_choosing:
        final speaker = player(_resolveCurrentSpeakerId(state));
        return TableView(
          roundNumber: _roundNumber,
          firstSpeakerName: speaker.name,
          currentSpeakerId: speaker.id,
          activePlayers: state.activePlayers,
          eliminatedPlayers: [
            for (final p in state.eliminatedPlayers)
              (player: p, role: state.roles[p.id]!),
          ],
          timerDuration: state.timer,
          timerRemainingMs: _timer.remainingMs,
          isTimerRunning: _timer.isRunning,
          isTimeUp: _timer.isTimeUp,
          timerExpirations: _timerExpirations,
        );
      case RoundPhase.tableClue || RoundPhase.confirmEliminate:
        return EliminatePickView(
          activePlayers: state.activePlayers,
          eliminatedPlayers: [
            for (final p in state.eliminatedPlayers)
              (player: p, role: state.roles[p.id]!),
          ],
          candidate: candidate(),
        );
      case RoundPhase.revealRole || RoundPhase.revealPulledRole:
        final turn = state.turns.last;
        final id = turn.pulled ?? turn.picked;
        return RevealView(
          playerName: player(id).name,
          role: state.roles[id]!,
          activeRemainingCount: state.activePlayers.length,
          isPulled: turn.pulled != null,
        );
      case RoundPhase.reaperPickTarget || RoundPhase.confirmReaperPull:
        return ReaperPickView(
          reaperName: player(state.turns.last.picked).name,
          activeTargets: state.activePlayers,
          candidate: candidate(),
        );
      case RoundPhase.jesterWinSplash || RoundPhase.factionWinSplash:
        return WinSplashView(
          winnerFaction: state.winner!,
          headlineKey: _winHeadline(state),
        );
      case RoundPhase.roundResult:
        return ResultView(
          roundNumber: _roundNumber,
          result: _committedResult ?? _engine.result(state),
          headlineKey: _winHeadline(state),
        );
      case RoundPhase.setup ||
          RoundPhase.cancelled ||
          RoundPhase.sessionScoreboard:
        return null;
    }
  }
}
