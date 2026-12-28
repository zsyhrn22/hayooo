import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/scoring.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/setup/application/setup_state.dart'
    show CategoryMode;

export 'package:hayooo/features/setup/application/setup_state.dart'
    show CategoryMode;

enum SetupStep { players, roles, category }

/// Private persistence model. Only phase projections belong in the UI.
final class SessionSnapshot {
  new({
    this.sessionId = 'session-0',
    this.title = '',
    this.sessionRevision = 0,
    List<Player> players = const [],
    Map<String, String> playerNames = const {},
    this.setupStep = SetupStep.players,
    this.config,
    this.timer = TimerDuration.seconds15,
    this.categoryMode = CategoryMode.random,
    Set<String> selectedCategoryIds = const {},
    this.activeRound,
    this.remainingMs,
    List<RoundResult> completedResults = const [],
    Set<String> usedPairIds = const {},
    this.cancelledPairId,
  }) : players = List.unmodifiable(players),
       playerNames = Map.unmodifiable({
         ...playerNames,
         for (final player in players) player.id: player.name,
       }),
       selectedCategoryIds = Set.unmodifiable(selectedCategoryIds),
       completedResults = List.unmodifiable(completedResults),
       usedPairIds = Set.unmodifiable(usedPairIds);

  final String sessionId;
  final String title;
  final int sessionRevision;
  final List<Player> players;
  final Map<String, String> playerNames;
  final SetupStep setupStep;
  final RoleConfig? config;
  final TimerDuration timer;
  final CategoryMode categoryMode;
  final Set<String> selectedCategoryIds;
  final RoundState? activeRound;
  final int? remainingMs;
  final List<RoundResult> completedResults;
  final Set<String> usedPairIds;
  final String? cancelledPairId;

  int get completedRounds => completedResults.length;
}

/// Session metadata without secret cards or round contents.
typedef SessionItem = ({
  String id,
  String title,
  bool isCurrent,
  bool hasRound,
  int playerCount,
  int completedRounds,
});

/// Finished-round totals and public player names for a saved session.
final class SessionScoreboard {
  new fromSnapshot(SessionSnapshot snapshot)
    : title = snapshot.title,
      summary = rankSession(
        snapshot.sessionId,
        snapshot.players,
        snapshot.completedResults,
      ),
      playerNames = snapshot.playerNames;

  final String title;
  final SessionSummary summary;
  final Map<String, String> playerNames;
}

/// Each write advances the revision exactly once. For round writes the
/// expected revision is always the proposed state's revision minus one.
abstract interface class SessionStore {
  Future<SessionSnapshot> load();
  Future<List<SessionItem>> listSessions();
  Future<SessionScoreboard?> loadSessionScoreboard(String id);
  Future<void> createSession(String title);
  Future<void> selectSession(String id);
  Future<void> renameSession(String id, String title);
  Future<void> deleteSession(String id);
  Future<void> saveSetup({
    required int expectedRevision,
    required List<Player> players,
    RoleConfig? config,
    TimerDuration timer = TimerDuration.seconds15,
    SetupStep setupStep = SetupStep.players,
    CategoryMode categoryMode = CategoryMode.random,
    Set<String> selectedCategoryIds = const {},
  });
  Future<void> commitRoundStart(
    RoundState next, {
    Set<String> clearUsed = const {},
  });
  Future<void> commitTransition(RoundState next, {int? remainingMs});
  Future<void> commitRoundFinish(RoundState next, RoundResult result);
  Future<void> cancelRound(int expectedRevision);
  Future<void> resetSessionKeepPlayers(int expectedRevision);
  Future<void> clearActivePointer(int expectedRevision);
}

class InMemorySessionStore implements SessionStore {
  new([SessionSnapshot? initial]) : _session = initial ?? SessionSnapshot();

  SessionSnapshot _session;
  final _otherSessions = <String, SessionSnapshot>{};
  var _nextId = 0;

  @override
  Future<List<SessionItem>> listSessions() async => [
    for (final item in [_session, ..._otherSessions.values])
      if (item.title.isNotEmpty ||
          item.players.isNotEmpty ||
          item.completedRounds > 0)
        (
          id: item.sessionId,
          title: item.title,
          isCurrent: item.sessionId == _session.sessionId,
          hasRound: item.activeRound != null,
          playerCount: item.players.length,
          completedRounds: item.completedRounds,
        ),
  ];

  @override
  Future<SessionScoreboard?> loadSessionScoreboard(String id) async {
    final saved = id == _session.sessionId ? _session : _otherSessions[id];
    return saved == null ? null : SessionScoreboard.fromSnapshot(saved);
  }

  @override
  Future<void> createSession(String title) async {
    _otherSessions[_session.sessionId] = _session;
    final id = 'saved-${_nextId++}';
    _session = SessionSnapshot(sessionId: id, title: title);
  }

  @override
  Future<void> selectSession(String id) async {
    if (id == _session.sessionId) return;
    final next = _otherSessions.remove(id) ?? (throw Violation.invalidPhase);
    _otherSessions[_session.sessionId] = _session;
    _session = next;
  }

  @override
  Future<void> renameSession(String id, String title) async {
    final current = id == _session.sessionId;
    final saved = current ? _session : _otherSessions[id];
    if (saved == null) throw Violation.invalidPhase;
    final renamed = SessionSnapshot(
      sessionId: id,
      title: title,
      sessionRevision: saved.sessionRevision,
      players: saved.players,
      playerNames: saved.playerNames,
      setupStep: saved.setupStep,
      config: saved.config,
      timer: saved.timer,
      categoryMode: saved.categoryMode,
      selectedCategoryIds: saved.selectedCategoryIds,
      activeRound: saved.activeRound,
      remainingMs: saved.remainingMs,
      completedResults: saved.completedResults,
      usedPairIds: saved.usedPairIds,
      cancelledPairId: saved.cancelledPairId,
    );
    if (current) {
      _session = renamed;
    } else {
      _otherSessions[id] = renamed;
    }
  }

  @override
  Future<void> deleteSession(String id) async {
    if (id == _session.sessionId) {
      _session = _otherSessions.isEmpty
          ? SessionSnapshot(sessionId: 'saved-${_nextId++}')
          : _otherSessions.remove(_otherSessions.keys.first)!;
    } else {
      _otherSessions.remove(id);
    }
  }

  @override
  Future<SessionSnapshot> load() async => _session;

  void _check(int revision, {bool active = false}) {
    if (_session.sessionRevision != revision) throw Violation.staleRevision;
    if ((_session.activeRound != null) != active) throw Violation.invalidPhase;
  }

  @override
  Future<void> saveSetup({
    required int expectedRevision,
    required List<Player> players,
    RoleConfig? config,
    TimerDuration timer = TimerDuration.seconds15,
    SetupStep setupStep = SetupStep.players,
    CategoryMode categoryMode = CategoryMode.random,
    Set<String> selectedCategoryIds = const {},
  }) async {
    _check(expectedRevision);
    _session = SessionSnapshot(
      sessionId: _session.sessionId,
      title: _session.title,
      playerNames: _session.playerNames,
      sessionRevision: expectedRevision + 1,
      players: players.toList()..sort((a, b) => a.seat.compareTo(b.seat)),
      setupStep: setupStep,
      config: config,
      timer: timer,
      categoryMode: categoryMode,
      selectedCategoryIds: selectedCategoryIds,
      completedResults: _session.completedResults,
      usedPairIds: _session.usedPairIds,
      cancelledPairId: _session.cancelledPairId,
    );
  }

  void _write(
    RoundState? next, {
    int? remainingMs,
    RoundResult? result,
    Set<String>? used,
    String? cancelled,
  }) {
    _session = SessionSnapshot(
      sessionId: _session.sessionId,
      title: _session.title,
      playerNames: _session.playerNames,
      sessionRevision: _session.sessionRevision + 1,
      players: _session.players,
      config: _session.config,
      timer: _session.timer,
      categoryMode: _session.categoryMode,
      selectedCategoryIds: _session.selectedCategoryIds,
      setupStep: _session.setupStep,
      activeRound: next,
      remainingMs: remainingMs,
      completedResults: [..._session.completedResults, ?result],
      usedPairIds: used ?? _session.usedPairIds,
      cancelledPairId: cancelled,
    );
  }

  @override
  Future<void> commitRoundStart(
    RoundState next, {
    Set<String> clearUsed = const {},
  }) async {
    _check(next.revision - 1);
    if (next.phase != RoundPhase.dealClosed ||
        next.pair.id == _session.cancelledPairId ||
        !sameItems(next.players, _session.players) ||
        next.timer != _session.timer ||
        next.config != _session.config) {
      throw Violation.invalidPhase;
    }
    _write(
      next,
      used: _session.usedPairIds.difference(clearUsed)..add(next.pair.id),
    );
  }

  @override
  Future<void> commitTransition(RoundState next, {int? remainingMs}) async {
    _check(next.revision - 1, active: true);
    if (_session.activeRound!.id != next.id ||
        _session.activeRound!.phase == RoundPhase.roundResult) {
      throw Violation.invalidPhase;
    }
    _write(next, remainingMs: remainingMs);
  }

  @override
  Future<void> commitRoundFinish(RoundState next, RoundResult result) async {
    if (_session.completedResults.any((r) => r.roundId == next.id)) return;
    _check(next.revision - 1, active: true);
    if (next.phase != RoundPhase.roundResult ||
        result.roundId != next.id ||
        _session.activeRound!.id != next.id) {
      throw Violation.invalidPhase;
    }
    _write(next, result: result);
  }

  @override
  Future<void> cancelRound(int expectedRevision) async {
    _check(expectedRevision, active: true);
    if (_session.activeRound!.phase == RoundPhase.roundResult) {
      throw Violation.invalidPhase;
    }
    _write(null, cancelled: _session.activeRound!.pair.id);
  }

  @override
  Future<void> clearActivePointer(int expectedRevision) async {
    _check(expectedRevision, active: true);
    if (_session.activeRound!.phase != RoundPhase.roundResult) {
      throw Violation.invalidPhase;
    }
    _write(null);
  }

  @override
  Future<void> resetSessionKeepPlayers(int expectedRevision) async {
    _check(expectedRevision);
    _session = SessionSnapshot(
      sessionId: 'saved-${_nextId++}',
      title: _session.title,
      sessionRevision: expectedRevision + 1,
      players: _session.players,
    );
  }
}
