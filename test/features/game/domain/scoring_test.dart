import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/composition.dart' show preset;
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/scoring.dart';
import 'package:hayooo/features/game/domain/types.dart';

import 'fixtures.dart';

void main() {
  test('S01 S03 S04 seven players, clean good victory', () {
    final game = Game(7)
      ..deal()
      ..pick(Role.vampire)
      ..pick(Role.phantom)
      ..advance();
    expect(game.result.winner, Faction.good);
    expect(game.totals(Role.mortal), [140, 140, 140]);
    expect(game.totals(Role.reaper), [140]);
    expect(game.totals(Role.vampire), [0]);
    expect(game.totals(Role.phantom), [30]);
    expect(game.totals(Role.jester), [0]);
    expect(
      game.result.scores.where((s) => s.won).map((s) => s.clean),
      everyElement(40),
    );
  });

  test('S01 S02 S05 one pull, four picks, eliminated Phantom wins too', () {
    final game = Game(7)
      ..deal()
      ..pick(Role.mortal)
      ..pick(Role.phantom)
      ..pick(Role.mortal)
      ..pick(Role.reaper, pull: Role.jester)
      ..advance();
    expect(game.result.winner, Faction.infiltrator);
    expect(game.totals(Role.vampire), [230]);
    expect(game.totals(Role.phantom), [210]);
    expect(game.totals(Role.reaper), [30]);
    expect(game.totals(Role.mortal), [0, 0, 0]);
    expect(game.totals(Role.jester), [0]);
    expect(game.result.scores.singleWhere((s) => s.pull > 0).won, isFalse);
  });

  test('S06 Jester wins 200 and every player gets zero bonus', () {
    for (final withPull in [false, true]) {
      final game = Game(7)..deal();
      if (withPull) game.pick(Role.reaper, pull: Role.vampire);
      game
        ..pick(Role.jester)
        ..advance();
      expect(game.result.winner, Faction.solo);
      expect(game.result.scores.singleWhere((s) => s.won).base, 200);
      expect(game.totals(Role.jester), [200]);
      expect(game.result.scores.map((s) => s.bonus), everyElement(0));
      expect(
        game.result.scores.where((s) => !s.won).map((s) => s.total),
        everyElement(0),
      );
    }
  });

  test('S07 five players, three consecutive Mortals', () {
    final game = Game(5)
      ..deal()
      ..pick(Role.mortal)
      ..pick(Role.mortal)
      ..pick(Role.mortal)
      ..advance();
    expect(game.totals(Role.vampire), [210]);
    expect(game.totals(Role.phantom), [270]);
    expect(game.totals(Role.mortal), [0, 0, 0]);
  });

  test('S08 three players, both outcomes at two remaining', () {
    final good = Game(3)
      ..deal()
      ..pick(Role.vampire)
      ..advance();
    expect(good.totals(Role.mortal), [140, 140]);
    expect(good.totals(Role.vampire), [0]);
    final infiltrator = Game(3)
      ..deal()
      ..pick(Role.mortal)
      ..advance();
    expect(infiltrator.totals(Role.mortal), [0, 0]);
    expect(infiltrator.totals(Role.vampire), [170]);
  });

  test('S02 fifth survival is capped even for multiple Vampires on a loss', () {
    final game = Game(10)..deal();
    for (var i = 0; i < 5; i++) {
      game.pick(Role.mortal);
    }
    game
      ..pick(Role.vampire)
      ..pick(Role.vampire)
      ..pick(Role.phantom)
      ..advance();
    expect(game.totals(Role.vampire), [80, 80]);
    expect(game.totals(Role.phantom), [120]);
  });

  test('S02 S03 Reaper retains 50 on a loss, pull adds no survival turn', () {
    final game = Game(6, config: preset(6, reaperAtSix: true))
      ..deal()
      ..pick(Role.reaper, pull: Role.vampire)
      ..pick(Role.mortal)
      ..pick(Role.mortal)
      ..advance();
    expect(game.result.winner, Faction.infiltrator);
    expect(game.totals(Role.reaper), [50]);
    expect(game.totals(Role.vampire), [150]);
    expect(game.totals(Role.phantom), [270]);
    final good = Game(4)
      ..deal()
      ..pick(Role.mortal)
      ..pick(Role.vampire)
      ..advance();
    expect(good.totals(Role.mortal), [100, 100, 100]);
  });

  test(
    'S09 sort by total, wins, bonus, then share rank regardless of seat',
    () {
      final players = roster(6).reversed.toList();
      final rounds = [
        _scores('a', [
          _delta('p0', 150, 50),
          _delta('p1', 100, 0),
          _delta('p2', 180, 20),
          _delta('p3', 200, 0),
          _delta('p4', 200, 0),
          _delta('p5', 100, 0),
        ]),
        _scores('b', [_delta('p1', 100, 0), _delta('p5', 100, 40)]),
      ];
      final summary = rankSession('s', players, rounds);
      expect(summary.standings.map((s) => s.playerId), [
        'p5',
        'p1',
        'p0',
        'p2',
        'p3',
        'p4',
      ]);
      expect(summary.standings.map((s) => s.rank), [1, 2, 3, 4, 5, 5]);
      expect(summary.standings.first.total, 240);
      expect(summary.standings.first.wins, 2);
      expect(summary.standings.first.bonus, 40);
      final ties = rankSession('s', roster(3), [
        _scores('c', [_delta('p1', 100, 40), _delta('p0', 100, 40)]),
      ]);
      expect(ties.standings.map((s) => s.rank), [1, 1, 3]);
    },
  );

  test('D23 rerunning results, renaming, departures and session reset', () {
    final game = Game(3)
      ..deal()
      ..pick(Role.vampire)
      ..advance();
    final first = game.result;
    game.send(ShowScores(expectedRevision: game.rev));
    expect(game.state.phase, RoundPhase.sessionScoreboard);
    final second = Game(3, id: 'r2')
      ..deal()
      ..pick(Role.mortal)
      ..advance();
    const changed = [
      Player(id: 'p1', name: 'Baru', seat: 0),
      Player(id: 'p3', name: 'Nama 1', seat: 1),
      Player(id: 'p2', name: 'Nama 2', seat: 2),
    ];
    final summary = game.engine.rank('s', changed, [
      first,
      game.result,
      second.result,
    ]);
    expect(summary.completedRounds, 2);
    expect(summary.standings.map((s) => s.rank), [1, 2, 2, 4]);
    expect(summary.standings.map((s) => s.playerId), ['p2', 'p1', 'p0', 'p3']);
    expect(summary.standings.map((s) => s.total), [170, 140, 140, 0]);
    expect(summary.standings.clear, throwsUnsupportedError);
    final reset = game.engine.rank('new', changed, []);
    expect(reset.completedRounds, 0);
    expect(reset.standings.map((s) => s.total), [0, 0, 0]);
    expect(reset.standings.map((s) => s.playerId), ['p1', 'p3', 'p2']);
  });
}

ScoreDelta _delta(String id, int base, int bonus) => ScoreDelta(
  playerId: id,
  won: true,
  base: base,
  survival: bonus,
  clean: 0,
  pull: 0,
);

RoundResult _scores(String id, List<ScoreDelta> scores) => RoundResult(
  roundId: id,
  winner: Faction.good,
  original: pair.a,
  similar: pair.b,
  category: category,
  roles: const {},
  scores: scores,
);
