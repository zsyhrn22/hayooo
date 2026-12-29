import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/composition.dart' show preset;
import 'package:hayooo/features/game/domain/random_source.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/types.dart';

/// One free category for engine fixtures.
const category = Category(
  id: 'c',
  name: 'Minuman',
  premium: false,
  position: 1,
);

/// Known word direction for disclosure assertions.
const pair = WordPair(
  id: 'w',
  categoryId: 'c',
  a: 'Kopi',
  b: 'Teh',
  level: Level.sedang,
);

/// Stable IDs in seat order.
List<Player> roster(int total) => [
  for (var i = 0; i < total; i++) Player(id: 'p$i', name: 'Nama $i', seat: i),
];

/// Strict scripted draws fail on rerolls and out-of-bounds requests.
final class SequenceRandom implements RandomSource {
  new(List<int> draws) : _draws = draws.iterator;

  final Iterator<int> _draws;

  @override
  int nextInt(int upperExclusive) {
    if (!_draws.moveNext()) fail('Unexpected random draw');
    final value = _draws.current;
    if (value < 0 || value >= upperExclusive) fail('Invalid random bound');
    return value;
  }
}

/// Repeatable distribution tests.
final class SeededRandom implements RandomSource {
  new(int seed) : _random = Random(seed);

  final Random _random;

  @override
  int nextInt(int upperExclusive) => _random.nextInt(upperExclusive);
}

/// Drives the public API without constructing artificial turn histories.
final class Game {
  new(
    int count, {
    String id = 'r',
    RoleConfig? config,
    int direction = 0,
    int speaker = 0,
    int jesterWord = 0,
    List<int>? restartSpeakers,
    TimerDuration timer = TimerDuration.off,
    RandomSource? random,
  }) : engine = RoundEngine(
         random ??
             SequenceRandom([
               direction,
               for (var i = count - 1; i > 0; i--) i,
               speaker,
               if ((config ?? preset(count)).jester == 1) jesterWord,
               ...restartSpeakers ?? List<int>.filled(count, 0),
             ]),
       ) {
    state = engine.start(
      id,
      roster(count),
      config ?? engine.preset(count),
      timer,
      category,
      pair,
    );
  }

  final RoundEngine engine;
  late RoundState state;

  int get rev => state.revision;
  RoundResult get result => engine.result(state);

  String active(Role role) =>
      state.activePlayers.firstWhere((p) => state.roles[p.id] == role).id;

  void send(Command command) {
    final before = rev;
    switch (engine.apply(state, command)) {
      case Accepted(:final next):
        expect(next.revision, before + 1);
        state = next;
      case Rejected(:final violation):
        fail('Unexpected rejection: $violation in ${state.phase}');
    }
  }

  void reject(Command command, [Violation reason = Violation.invalidPhase]) {
    final before = state.copyWith();
    expect(engine.apply(state, command), Rejected(reason));
    expect(state, before);
  }

  void deal() {
    for (final _ in state.players) {
      send(OpenCard(expectedRevision: rev));
      send(PassCard(expectedRevision: rev));
    }
    expect(state.phase, RoundPhase.tableClue);
  }

  void choose(Role role) =>
      send(ChooseTarget(active(role), expectedRevision: rev));
  void confirm() => send(ConfirmAction(expectedRevision: rev));
  void advance() => send(AdvancePhase(expectedRevision: rev));

  void pick(Role role, {Role? pull}) {
    choose(role);
    confirm();
    expect(state.phase, RoundPhase.revealRole);
    advance();
    if (pull != null) {
      expect(state.phase, RoundPhase.reaperPickTarget);
      choose(pull);
      confirm();
      expect(state.phase, RoundPhase.revealPulledRole);
      advance();
    }
  }

  List<int> totals(Role role) => [
    for (final score in result.scores)
      if (state.roles[score.playerId] == role) score.total,
  ];
}
