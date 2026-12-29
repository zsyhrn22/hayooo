// This layer must resolve with the Dart SDK alone.
// ignore_for_file: always_use_package_imports
// All fields are final. The external immutable annotation is unavailable.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'types.dart';

/// Logical phases persisted independently of transient privacy overlays.
enum RoundPhase {
  setup,
  dealClosed,
  dealPeeking,
  dealOpen,
  tableClue,
  confirmEliminate,
  revealRole,
  reaperPickTarget,
  confirmReaperPull,
  revealPulledRole,
  jesterWinSplash,
  factionWinSplash,
  roundResult,
  sessionScoreboard,
  cancelled,
}

/// Private round snapshot. Only explicit projections belong on screen.
final class RoundState {
  /// Creates a RoundState value.
  new({
    required this.id,
    required this.revision,
    required this.phase,
    required List<Player> players,
    required this.config,
    required this.timer,
    required this.pair,
    required this.category,
    required this.aIsOriginal,
    required Map<String, Role> roles,
    required this.firstSpeaker,
    required this.nextSeat,
    required List<Turn> turns,
    this.jesterUsesSimilarWord = false,
    String? currentSpeaker,
    this.candidate,
    this.winner,
  }) : currentSpeaker = currentSpeaker ?? firstSpeaker,
       players = List<Player>.unmodifiable(players),
       roles = Map<String, Role>.unmodifiable(roles),
       turns = List<Turn>.unmodifiable(turns);

  /// Stable round key.
  final String id;

  /// Optimistic concurrency token.
  final int revision;

  /// Last committed logical phase.
  final RoundPhase phase;

  /// Participants in seat order.
  final List<Player> players;

  /// Frozen role distribution.
  final RoleConfig config;

  /// Manual clue timer setting.
  final TimerDuration timer;

  /// Private word pair.
  final WordPair pair;

  /// Private category.
  final Category category;

  /// Direction chosen once at the deal.
  final bool aIsOriginal;

  /// Jester's word assignment, fixed for the lifetime of the round.
  final bool jesterUsesSimilarWord;

  /// Private assignment by player ID.
  final Map<String, Role> roles;

  /// ID announced after the last pass.
  final String firstSpeaker;

  /// Active clue speaker persisted across restarts and session switches.
  final String currentSpeaker;

  /// First unopened index, or the player count if all have opened.
  final int nextSeat;

  /// Pending choice, not yet eliminated.
  final String? candidate;

  /// Confirmed picks, including an outstanding Reaper if any.
  final List<Turn> turns;

  /// Decided on confirmation and disclosed after the reveal.
  final Faction? winner;

  /// All confirmed eliminations, including incomplete Reaper turns.
  Set<String> get eliminatedIds => Set<String>.unmodifiable({
    for (final turn in turns) ...[turn.picked, ?turn.pulled],
  });

  /// Participants eligible for the next table choice or pull.
  List<Player> get activePlayers {
    final out = eliminatedIds;
    return List<Player>.unmodifiable(players.where((p) => !out.contains(p.id)));
  }

  /// Eliminated players in seating order.
  List<Player> get eliminatedPlayers {
    final out = eliminatedIds;
    return List<Player>.unmodifiable(players.where((p) => out.contains(p.id)));
  }

  /// The public table can only disclose roles of eliminated players.
  Map<String, Role> get revealedRoles => Map<String, Role>.unmodifiable(
    <String, Role>{for (final id in eliminatedIds) id: roles[id]!},
  );

  /// The only content to render on the current fully opened card.
  ({String? word, Role? label})? get openCard {
    if (phase != RoundPhase.dealOpen) return null;
    return cardForSeat(nextSeat - 1);
  }

  ({String? word, Role? label}) cardForSeat(int seat) {
    final role = roles[players[seat].id]!;
    final original = aIsOriginal ? pair.a : pair.b;
    final similar = aIsOriginal ? pair.b : pair.a;
    return switch (role) {
      Role.mortal => (word: original, label: null),
      Role.vampire => (word: similar, label: null),
      Role.phantom => (word: null, label: role),
      Role.jester => (
        word: jesterUsesSimilarWord ? similar : original,
        label: role,
      ),
      Role.reaper => (word: original, label: role),
    };
  }

  /// Carries the original deal through transitions and recovery.
  RoundState copyWith({
    int? revision,
    RoundPhase? phase,
    int? nextSeat,
    String? currentSpeaker,
    String? candidate,
    bool clearCandidate = false,
    List<Turn>? turns,
    Faction? winner,
  }) => RoundState(
    id: id,
    revision: revision ?? this.revision,
    phase: phase ?? this.phase,
    players: players,
    config: config,
    timer: timer,
    pair: pair,
    category: category,
    aIsOriginal: aIsOriginal,
    jesterUsesSimilarWord: jesterUsesSimilarWord,
    roles: roles,
    firstSpeaker: firstSpeaker,
    currentSpeaker: currentSpeaker ?? this.currentSpeaker,
    nextSeat: nextSeat ?? this.nextSeat,
    candidate: clearCandidate ? null : candidate ?? this.candidate,
    turns: turns ?? this.turns,
    winner: winner ?? this.winner,
  );

  @override
  bool operator ==(Object other) =>
      other is RoundState &&
      id == other.id &&
      revision == other.revision &&
      phase == other.phase &&
      sameItems(players, other.players) &&
      config == other.config &&
      timer == other.timer &&
      pair == other.pair &&
      category == other.category &&
      aIsOriginal == other.aIsOriginal &&
      jesterUsesSimilarWord == other.jesterUsesSimilarWord &&
      sameRoles(roles, other.roles) &&
      firstSpeaker == other.firstSpeaker &&
      currentSpeaker == other.currentSpeaker &&
      nextSeat == other.nextSeat &&
      candidate == other.candidate &&
      sameItems(turns, other.turns) &&
      winner == other.winner;

  @override
  int get hashCode => Object.hash(
    id,
    revision,
    phase,
    Object.hashAll(players),
    config,
    timer,
    pair,
    category,
    aIsOriginal,
    jesterUsesSimilarWord,
    rolesHash(roles),
    firstSpeaker,
    currentSpeaker,
    nextSeat,
    candidate,
    Object.hashAll(turns),
    winner,
  );
}
