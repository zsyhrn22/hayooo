import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/composition.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/types.dart';

import 'fixtures.dart';

void main() {
  test('draws a new opener only when a reveal returns to the table', () {
    final game = Game(7, restartSpeakers: [2])..deal();
    expect(game.state.currentSpeaker, 'p0');
    game.choose(Role.mortal);
    game.send(DismissSheet(expectedRevision: game.rev));
    expect(game.state.currentSpeaker, 'p0');

    game.send(ChooseTarget('p1', expectedRevision: game.rev));
    game.confirm();
    expect(game.state.currentSpeaker, 'p0');
    game.advance();
    expect(game.state.phase, RoundPhase.tableClue);
    // After the reveal, Phantom is eligible and the draw skips p0 and p1.
    expect(game.state.currentSpeaker, game.active(Role.phantom));
    expect(game.state.firstSpeaker, 'p0');

    game.pick(Role.jester);
    expect(game.state.phase, RoundPhase.jesterWinSplash);
  });

  test('D14 only one confirmed active target per revision', () {
    final game = Game(5)..deal();
    final id = game.active(Role.vampire);
    game.reject(
      ChooseTarget('absent', expectedRevision: game.rev),
      Violation.inactiveTarget,
    );
    game.choose(Role.vampire);
    expect(game.state.candidate, id);
    expect(game.state.phase, RoundPhase.confirmEliminate);
    expect(game.state.eliminatedPlayers, isEmpty);
    game.reject(ChooseTarget(id, expectedRevision: game.rev));
    game.send(DismissSheet(expectedRevision: game.rev));
    expect(game.state.candidate, isNull);
    expect(game.state.turns, isEmpty);
    game.choose(Role.vampire);
    final confirm = ConfirmAction(expectedRevision: game.rev);
    game.send(confirm);
    expect(game.state.candidate, isNull);
    game.reject(confirm, Violation.staleRevision);
    game.reject(ConfirmAction(expectedRevision: game.rev));
    expect(game.state.turns, [Turn(picked: id)]);
    expect(game.state.eliminatedPlayers.single.id, id);
    game.advance();
    game.reject(
      ChooseTarget(id, expectedRevision: game.rev),
      Violation.inactiveTarget,
    );
  });

  test(
    'D15 D20 D21 roles are revealed in order, results only after splash',
    () {
      final game = Game(5);
      void hidden() =>
          expect(() => game.result, throwsA(Violation.resultUnavailable));
      hidden();
      game.deal();
      hidden();
      final vampire = game.active(Role.vampire);
      game
        ..choose(Role.vampire)
        ..confirm();
      expect(game.state.revealedRoles, {vampire: Role.vampire});
      expect(game.state.winner, isNull);
      hidden();
      game.advance();
      expect(game.state.phase, RoundPhase.tableClue);
      expect(game.state.activePlayers, hasLength(4));
      game
        ..choose(Role.phantom)
        ..confirm();
      expect(game.state.winner, Faction.good);
      expect(game.state.revealedRoles.values, [Role.vampire, Role.phantom]);
      hidden();
      game.advance();
      expect(game.state.phase, RoundPhase.factionWinSplash);
      hidden();
      game.reject(ShowScores(expectedRevision: game.rev));
      game.advance();
      final result = game.result;
      expect(result.roles, game.state.roles);
      expect(result.scores, hasLength(5));
      expect(result.roles.clear, throwsUnsupportedError);
      expect(result.scores.clear, throwsUnsupportedError);
      game.reject(ChooseTarget('p0', expectedRevision: game.rev));
      game.reject(CancelRound(expectedRevision: game.rev));
      game.send(ShowScores(expectedRevision: game.rev));
      expect(game.state.phase, RoundPhase.sessionScoreboard);
      expect(game.result, result);
      game.advance();
      expect(game.state.phase, RoundPhase.setup);
      hidden();
    },
  );

  test('D16 table Jester beats infiltrators at two remaining', () {
    final game = Game(6)
      ..deal()
      ..pick(Role.mortal)
      ..pick(Role.mortal)
      ..pick(Role.mortal)
      ..choose(Role.jester)
      ..confirm();
    expect(game.state.winner, Faction.solo);
    expect(game.state.activePlayers, hasLength(2));
    game.advance();
    expect(game.state.phase, RoundPhase.jesterWinSplash);
    game.advance();
    expect(game.totals(Role.jester), [200]);
    expect(game.totals(Role.vampire), [0]);
    expect(game.totals(Role.phantom), [0]);
  });

  test(
    'D17 D23 mandatory Reaper selection survives a resumed confirmation',
    () {
      final game = Game(7)
        ..deal()
        ..pick(Role.mortal)
        ..pick(Role.reaper);
      expect(game.state.phase, RoundPhase.reaperPickTarget);
      expect(game.state.winner, isNull);
      game.reject(AdvancePhase(expectedRevision: game.rev));
      game.reject(DismissSheet(expectedRevision: game.rev));
      game.reject(CancelRound(expectedRevision: game.rev));
      for (final id in game.state.eliminatedIds) {
        game.reject(
          ChooseTarget(id, expectedRevision: game.rev),
          Violation.inactiveTarget,
        );
      }
      game.choose(Role.mortal);
      expect(game.state.phase, RoundPhase.confirmReaperPull);
      game.send(DismissSheet(expectedRevision: game.rev));
      expect(game.state.phase, RoundPhase.reaperPickTarget);
      expect(game.state.candidate, isNull);
      final target = game.active(Role.phantom);
      game.choose(Role.phantom);
      final saved = game.state.copyWith();
      expect(saved.candidate, target);
      final restored = RoundEngine(SequenceRandom([]));
      final command = ConfirmAction(expectedRevision: game.rev);
      game.send(command);
      expect(restored.apply(saved, command), Accepted(game.state));
      expect(game.state.turns, hasLength(2));
      expect(game.state.turns.last.pulled, target);
      expect(game.state.revealedRoles[target], Role.phantom);
      expect(game.state.activePlayers, hasLength(4));
      game.reject(command, Violation.staleRevision);
      game.reject(ChooseTarget('p1', expectedRevision: game.rev));
      game.advance();
      expect(game.state.phase, RoundPhase.tableClue);
      expect(game.state.winner, isNull);
    },
  );

  for (final (remaining, target, winner, reaperTotal) in [
    (Role.mortal, Role.vampire, Faction.good, 150),
    (Role.mortal, Role.mortal, Faction.infiltrator, 0),
    (Role.jester, Role.vampire, Faction.good, 150),
    (Role.jester, Role.jester, Faction.infiltrator, 30),
  ]) {
    test('D18 D19 D20 at three with $remaining, pull $target', () {
      final hasJester = remaining == Role.jester;
      final game =
          (hasJester ? Game(7) : Game(6, config: preset(6, reaperAtSix: true)))
            ..deal()
            ..pick(Role.phantom)
            ..pick(Role.mortal)
            ..pick(Role.mortal);
      if (hasJester) game.pick(Role.mortal);
      _finishPull(game, target, winner, reaperTotal);
      if (hasJester) expect(game.totals(Role.jester), [0]);
    });
  }

  test('D19 pulling the last Phantom decides the round immediately', () {
    final game = Game(7)
      ..deal()
      ..pick(Role.vampire)
      ..pick(Role.reaper, pull: Role.phantom);
    expect(game.state.phase, RoundPhase.factionWinSplash);
    expect(game.state.winner, Faction.good);
    game.advance();
    expect(game.totals(Role.phantom), [30]);
    expect(game.totals(Role.reaper), [150]);
    expect(game.totals(Role.mortal), [100, 100, 100]);
  });

  test('D20 an active Phantom alone keeps infiltrators in contention', () {
    final game = Game(5)
      ..deal()
      ..pick(Role.vampire)
      ..pick(Role.mortal);
    expect(game.state.activePlayers, hasLength(3));
    expect(game.state.winner, isNull);
    game.pick(Role.mortal);
    expect(game.state.winner, Faction.infiltrator);
    game.advance();
    expect(game.totals(Role.vampire), [150]);
    expect(game.totals(Role.phantom), [270]);
  });

  test('D22 confirmed cancellation before or after a pull never scores', () {
    for (final afterPull in [false, true]) {
      final game = Game(7)..deal();
      if (afterPull) game.pick(Role.reaper, pull: Role.jester);
      game.send(CancelRound(expectedRevision: game.rev));
      expect(game.state.phase, RoundPhase.cancelled);
      expect(game.state.winner, isNull);
      expect(() => game.result, throwsA(Violation.resultUnavailable));
      game.reject(ShowScores(expectedRevision: game.rev));
      game.advance();
      expect(game.state.phase, RoundPhase.setup);
    }
  });
}

void _finishPull(Game game, Role target, Faction winner, int reaperTotal) {
  expect(game.state.activePlayers, hasLength(3));
  game.pick(Role.reaper);
  expect(game.state.activePlayers, hasLength(2));
  expect(game.state.winner, isNull);
  expect(game.state.phase, RoundPhase.reaperPickTarget);
  game
    ..choose(target)
    ..confirm();
  expect(game.state.activePlayers, hasLength(1));
  expect(game.state.phase, RoundPhase.revealPulledRole);
  expect(game.state.winner, winner);
  game
    ..advance()
    ..advance();
  expect(game.totals(Role.reaper), [reaperTotal]);
}
