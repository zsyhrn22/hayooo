import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/types.dart';

import 'fixtures.dart';

void main() {
  test('D05 D06 deterministic multi-Vampire distribution across seats', () {
    const seeds = 2000;
    final bySeat = List.generate(9, (_) => <Role, int>{});
    var originalA = 0;
    for (var seed = 0; seed < seeds; seed++) {
      final state = Game(9, random: SeededRandom(seed)).state;
      if (state.aIsOriginal) originalA++;
      expect(state.roles, hasLength(9));
      final counts = <Role, int>{};
      for (final player in state.players) {
        final role = state.roles[player.id]!;
        final frequencies = bySeat[player.seat];
        frequencies[role] = (frequencies[role] ?? 0) + 1;
        counts[role] = (counts[role] ?? 0) + 1;
      }
      expect(counts, {
        Role.mortal: 4,
        Role.vampire: 2,
        Role.phantom: 1,
        Role.jester: 1,
        Role.reaper: 1,
      });
    }
    expect(originalA, closeTo(seeds / 2, 100));
    for (final seat in bySeat) {
      for (final role in Role.values) {
        final count = switch (role) {
          Role.mortal => 4,
          Role.vampire => 2,
          _ => 1,
        };
        expect(seat[role], closeTo(seeds * count / 9, 90));
      }
    }
  });

  test('D06 D10 D21 each fully opened card discloses only its own content', () {
    for (final (direction, jesterWord) in [(0, 0), (0, 1), (1, 0), (1, 1)]) {
      final game = Game(7, direction: direction, jesterWord: jesterWord);
      final original = direction == 0 ? pair.a : pair.b;
      final similar = direction == 0 ? pair.b : pair.a;
      for (final player in game.state.players) {
        expect(game.state.nextSeat, player.seat);
        expect(game.state.openCard, isNull);
        game.send(Peek(expectedRevision: game.rev));
        expect(game.state.openCard, isNull);
        game.send(ClosePeek(expectedRevision: game.rev));
        expect(game.state.nextSeat, player.seat);
        game.send(Peek(expectedRevision: game.rev));
        final open = OpenCard(expectedRevision: game.rev);
        game.send(open);
        expect(game.state.nextSeat, player.seat + 1);
        final role = game.state.roles[player.id]!;
        expect(game.state.openCard, switch (role) {
          Role.mortal => (word: original, label: null),
          Role.vampire => (word: similar, label: null),
          Role.phantom => (word: null, label: Role.phantom),
          Role.jester => (
            word: jesterWord == 0 ? original : similar,
            label: role,
          ),
          Role.reaper => (word: original, label: role),
        });
        game.reject(
          OpenCard(expectedRevision: game.rev),
          Violation.cardAlreadyOpened,
        );
        game.reject(ClosePeek(expectedRevision: game.rev));
        game.send(PassCard(expectedRevision: game.rev));
        expect(game.state.openCard, isNull);
        game.reject(open, Violation.staleRevision);
        game.reject(PassCard(expectedRevision: game.rev));
      }
      expect(game.state.phase, RoundPhase.tableClue);
      expect(game.state.nextSeat, 7);
      game.reject(OpenCard(expectedRevision: game.rev));
      game.reject(Peek(expectedRevision: game.rev));
      game
        ..pick(Role.jester)
        ..advance();
      expect(game.result.original, original);
      expect(game.result.similar, similar);
      expect(game.result.category, category);
    }
  });

  test(
    'D11 every eligible speaker is reachable, including Jester and Reaper',
    () {
      for (final n in [3, 4, 5, 7]) {
        final state = Game(n).state;
        final allowed = state.roles.keys.where(
          (id) => state.roles[id] != Role.phantom,
        );
        expect({
          for (var i = 0; i < allowed.length; i++)
            Game(n, speaker: i).state.firstSpeaker,
        }, allowed.toSet());
      }
      for (var seed = 0; seed < 100; seed++) {
        final game = Game(7, random: SeededRandom(seed));
        final speaker = game.state.firstSpeaker;
        expect(game.state.roles[speaker], isNot(Role.phantom));
        game.deal();
        expect(game.state.firstSpeaker, speaker);
      }
    },
  );

  test('D12 D13 clue timing and discussion never advance the table', () {
    expect(TimerDuration.values.map((timer) => timer.seconds), [0, 10, 15, 20]);
    for (final timer in TimerDuration.values) {
      final game = Game(5, timer: timer)..deal();
      expect(game.state.timer, timer);
      game.reject(AdvancePhase(expectedRevision: game.rev));
      game.reject(ConfirmAction(expectedRevision: game.rev));
      expect(game.state.phase, RoundPhase.tableClue);
      expect(game.state.turns, isEmpty);
      expect(game.state.revealedRoles, isEmpty);
      expect(game.state.winner, isNull);
    }
  });

  test('D23 a restored open seat permits pass or confirmed cancellation', () {
    final game = Game(3)..send(const OpenCard(expectedRevision: 0));
    final saved = game.state.copyWith();
    game.reject(
      OpenCard(expectedRevision: game.rev),
      Violation.cardAlreadyOpened,
    );
    game.send(PassCard(expectedRevision: game.rev));
    expect(game.state.nextSeat, 1);
    final cancelled = game.engine.apply(
      saved,
      CancelRound(expectedRevision: saved.revision),
    ) as Accepted;
    expect(cancelled.next.phase, RoundPhase.cancelled);
    expect(cancelled.next.openCard, isNull);
  });
}
