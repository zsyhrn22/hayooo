// This layer must resolve with the Dart SDK alone.
// ignore_for_file: always_use_package_imports

import 'dart:math' show min;

import 'round_state.dart';
import 'types.dart';

/// Computes all points from confirmed turns, only once results are public.
RoundResult calculateRoundResult(RoundState state) {
  final winner = state.winner;
  if (winner == null ||
      (state.phase != RoundPhase.roundResult &&
          state.phase != RoundPhase.sessionScoreboard)) {
    throw Violation.resultUnavailable;
  }

  // A player eliminated on zero-based turn i survived exactly i turns.
  // Both eliminations in a Reaper turn therefore share one index.
  final survived = <String, int>{};
  var pullBonus = 0;
  for (final (index, turn) in state.turns.indexed) {
    survived[turn.picked] = index;
    if (turn.pulled case final pulled?) {
      survived[pulled] = index;
      pullBonus = switch (state.roles[pulled]!) {
        Role.vampire || Role.phantom => 50,
        Role.jester => 30,
        Role.mortal || Role.reaper => 0,
      };
    }
  }

  final awardBonuses = winner != Faction.solo;
  final clean =
      winner == Faction.good &&
      !survived.keys.any((id) => state.roles[id]!.faction == Faction.good);
  ScoreDelta score(Player player) {
    final role = state.roles[player.id]!;
    final won =
        role.faction == winner &&
        (role != Role.jester || state.turns.last.picked == player.id);
    final base = switch (role) {
      Role.mortal || Role.reaper => 100,
      Role.vampire => 150,
      Role.phantom => 180,
      Role.jester => 200,
    };
    final count = awardBonuses
        ? min(survived[player.id] ?? state.turns.length, 4)
        : 0;
    return ScoreDelta(
      playerId: player.id,
      won: won,
      base: won ? base : 0,
      survival: switch (role) {
        Role.vampire => count * 20,
        Role.phantom => count * 30,
        _ => 0,
      },
      clean: clean && won ? 40 : 0,
      pull: awardBonuses && role == Role.reaper ? pullBonus : 0,
    );
  }

  return RoundResult(
    roundId: state.id,
    winner: winner,
    original: state.aIsOriginal ? state.pair.a : state.pair.b,
    similar: state.aIsOriginal ? state.pair.b : state.pair.a,
    category: state.category,
    roles: state.roles,
    scores: state.players.map(score).toList(),
  );
}

typedef _Points = ({int total, int wins, int bonus});
const _Points _zero = (total: 0, wins: 0, bonus: 0);

/// Ranks distinct rounds by player ID, keeping prior players after departure.
/// Seat order resolves display order only and never breaks a shared rank.
SessionSummary rankSession(
  String sessionId,
  List<Player> roster,
  List<RoundResult> results,
) {
  final seats = {for (final player in roster) player.id: player.seat};
  final points = <String, _Points>{for (final id in seats.keys) id: _zero};
  final counted = <String>{};
  for (final result in results) {
    if (!counted.add(result.roundId)) continue;
    for (final delta in result.scores) {
      final old = points[delta.playerId] ?? _zero;
      points[delta.playerId] = (
        total: old.total + delta.total,
        wins: old.wins + (delta.won ? 1 : 0),
        bonus: old.bonus + delta.bonus,
      );
    }
  }

  final ids = points.keys.toList()
    ..sort((a, b) {
      final left = points[a]!;
      final right = points[b]!;
      if (left.total != right.total) return right.total.compareTo(left.total);
      if (left.wins != right.wins) return right.wins.compareTo(left.wins);
      if (left.bonus != right.bonus) return right.bonus.compareTo(left.bonus);
      final seat = (seats[a] ?? roster.length).compareTo(
        seats[b] ?? roster.length,
      );
      return seat == 0 ? a.compareTo(b) : seat;
    });

  final standings = <Standing>[];
  _Points? previous;
  var rank = 0;
  for (final (index, id) in ids.indexed) {
    final current = points[id]!;
    if (current != previous) rank = index + 1;
    standings.add(
      Standing(
        playerId: id,
        total: current.total,
        wins: current.wins,
        bonus: current.bonus,
        rank: rank,
      ),
    );
    previous = current;
  }
  return SessionSummary(
    sessionId: sessionId,
    completedRounds: counted.length,
    standings: standings,
  );
}
