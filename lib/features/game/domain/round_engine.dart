// This layer must resolve with the Dart SDK alone.
// ignore_for_file: always_use_package_imports

import 'commands.dart';
import 'composition.dart' as composition;
import 'random_source.dart';
import 'round_state.dart';
import 'scoring.dart';
import 'types.dart';
import 'word_pool.dart';

/// Rules for one device, including draws for words, roles and clue openers.
final class RoundEngine {
  /// Inject a secure source in production or a fixed sequence in tests.
  const new(this._random);

  final RandomSource _random;

  /// Recommended roles for the current roster.
  RoleConfig preset(int total, {bool reaperAtSix = false}) =>
      composition.preset(total, reaperAtSix: reaperAtSix);

  /// All composition and participant issues.
  Set<Violation> validate(List<Player> players, RoleConfig config) =>
      composition.validate(players, config);

  /// Draw from the effective categories without mutating session history.
  Draw draw(
    List<WordPair> eligible,
    Set<String> used, [
    String? cancelledPair,
  ]) => drawWordPair(_random, eligible, used, cancelledPair);

  /// Freeze the deal after validating setup, before any card is opened.
  RoundState start(
    String id,
    List<Player> players,
    RoleConfig config,
    TimerDuration timer,
    Category category,
    WordPair pair, {
    int revision = 0,
  }) {
    final issues = validate(players, config);
    if (issues.isNotEmpty) throw issues.first;
    if (id.trim().isEmpty) throw Violation.invalidRoundId;
    if (pair.categoryId != category.id || !pair.isValid) {
      throw Violation.invalidPair;
    }

    final ordered = players.toList()..sort((a, b) => a.seat.compareTo(b.seat));
    final aIsOriginal = _random.nextInt(2) == 0;
    final deck = <Role>[
      ...List<Role>.filled(config.mortal, Role.mortal),
      ...List<Role>.filled(config.vampire, Role.vampire),
      if (config.phantom == 1) Role.phantom,
      if (config.jester == 1) Role.jester,
      if (config.reaper == 1) Role.reaper,
    ];
    for (var i = deck.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final swap = deck[i];
      deck[i] = deck[j];
      deck[j] = swap;
    }
    final roles = {
      for (final (seat, player) in ordered.indexed) player.id: deck[seat],
    };
    return RoundState(
      id: id,
      revision: revision,
      phase: RoundPhase.dealClosed,
      players: ordered,
      config: config,
      timer: timer,
      pair: pair,
      category: category,
      aIsOriginal: aIsOriginal,
      roles: roles,
      firstSpeaker: _drawOpener(
        ordered.where((player) => roles[player.id] != Role.phantom),
      ),
      jesterUsesSimilarWord: config.jester == 1 && _random.nextInt(2) == 1,
      nextSeat: 0,
      turns: const [],
    );
  }

  String _drawOpener(Iterable<Player> active, {String? previousSpeaker}) {
    final eligible = [for (final player in active) player.id];
    if (eligible.length > 1) eligible.remove(previousSpeaker);
    return eligible[_random.nextInt(eligible.length)];
  }

  /// Reject stale actions before any phase-specific processing.
  Transition apply(RoundState state, Command action) {
    if (state.revision != action.expectedRevision) {
      return const Rejected(Violation.staleRevision);
    }
    Accepted move(
      RoundPhase phase, {
      int? nextSeat,
      String? currentSpeaker,
      String? candidate,
      List<Turn>? turns,
      Faction? winner,
    }) => Accepted(
      state.copyWith(
        revision: state.revision + 1,
        phase: phase,
        nextSeat: nextSeat,
        currentSpeaker: currentSpeaker,
        candidate: candidate,
        clearCandidate: candidate == null,
        turns: turns,
        winner: winner,
      ),
    );

    switch ((state.phase, action)) {
      case (RoundPhase.dealClosed, Peek()):
        return move(RoundPhase.dealPeeking);
      case (RoundPhase.dealPeeking, ClosePeek()):
        return move(RoundPhase.dealClosed);
      case (RoundPhase.dealOpen, OpenCard()):
        return const Rejected(Violation.cardAlreadyOpened);
      case (RoundPhase.dealClosed || RoundPhase.dealPeeking, OpenCard()):
        if (state.nextSeat >= state.players.length) {
          return const Rejected(Violation.cardAlreadyOpened);
        }
        return move(RoundPhase.dealOpen, nextSeat: state.nextSeat + 1);
      case (RoundPhase.dealOpen, PassCard()):
        return move(
          state.nextSeat == state.players.length
              ? RoundPhase.tableClue
              : RoundPhase.dealClosed,
        );
      case (
        RoundPhase.tableClue || RoundPhase.reaperPickTarget,
        ChooseTarget(:final playerId),
      ):
        if (!state.activePlayers.any((player) => player.id == playerId)) {
          return const Rejected(Violation.inactiveTarget);
        }
        return move(
          state.phase == RoundPhase.tableClue
              ? RoundPhase.confirmEliminate
              : RoundPhase.confirmReaperPull,
          candidate: playerId,
        );
      case (RoundPhase.confirmEliminate, DismissSheet()):
        return move(RoundPhase.tableClue);
      case (RoundPhase.confirmReaperPull, DismissSheet()):
        return move(RoundPhase.reaperPickTarget);
      case (
        RoundPhase.confirmEliminate || RoundPhase.confirmReaperPull,
        ConfirmAction(),
      ):
        final target = state.candidate;
        final active = state.activePlayers.map((player) => player.id).toSet();
        if (target == null || !active.remove(target)) {
          return const Rejected(Violation.inactiveTarget);
        }
        final pulling = state.phase == RoundPhase.confirmReaperPull;
        final turns = state.turns.toList();
        final picked = pulling ? turns.removeLast().picked : target;
        turns.add(Turn(picked: picked, pulled: pulling ? target : null));
        final pending = !pulling && state.roles[picked] == Role.reaper;
        return move(
          pulling ? RoundPhase.revealPulledRole : RoundPhase.revealRole,
          turns: turns,
          winner: pending ? null : _winner(state.roles, picked, active),
        );
      case (
        RoundPhase.revealRole || RoundPhase.revealPulledRole,
        AdvancePhase(),
      ):
        if (state.phase == RoundPhase.revealRole &&
            state.roles[state.turns.last.picked] == Role.reaper) {
          return move(RoundPhase.reaperPickTarget);
        }
        final phase = _afterReveal(state.winner);
        return move(
          phase,
          currentSpeaker: phase == RoundPhase.tableClue
              ? _drawOpener(
                  state.activePlayers,
                  previousSpeaker: state.currentSpeaker,
                )
              : null,
        );
      case (
        RoundPhase.jesterWinSplash || RoundPhase.factionWinSplash,
        AdvancePhase(),
      ):
        return move(RoundPhase.roundResult);
      case (RoundPhase.roundResult, ShowScores()):
        return move(RoundPhase.sessionScoreboard);
      case (
        RoundPhase.dealClosed ||
            RoundPhase.dealPeeking ||
            RoundPhase.dealOpen ||
            RoundPhase.tableClue,
        CancelRound(),
      ):
        return move(RoundPhase.cancelled);
      case (
        RoundPhase.cancelled ||
            RoundPhase.roundResult ||
            RoundPhase.sessionScoreboard,
        AdvancePhase(),
      ):
        return move(RoundPhase.setup);
      default:
        return const Rejected(Violation.invalidPhase);
    }
  }

  static Faction? _winner(
    Map<String, Role> roles,
    String picked,
    Set<String> active,
  ) {
    if (roles[picked] == Role.jester) return Faction.solo;
    if (!active.any((id) => roles[id]!.faction == Faction.infiltrator)) {
      return Faction.good;
    }
    return active.length <= 2 ? Faction.infiltrator : null;
  }

  static RoundPhase _afterReveal(Faction? winner) => switch (winner) {
    null => RoundPhase.tableClue,
    Faction.solo => RoundPhase.jesterWinSplash,
    _ => RoundPhase.factionWinSplash,
  };

  /// Reveal final words, roles and points only from the results onward.
  RoundResult result(RoundState state) => calculateRoundResult(state);

  /// Aggregate distinct completed rounds.
  SessionSummary rank(
    String sessionId,
    List<Player> roster,
    List<RoundResult> results,
  ) => rankSession(sessionId, roster, results);
}
