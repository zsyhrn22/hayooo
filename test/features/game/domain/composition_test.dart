import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/domain/composition.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/game/domain/types.dart';

import 'fixtures.dart';

void main() {
  final engine = RoundEngine(SequenceRandom([]));

  test('D01 exact presets, optional swap and unlimited growth', () {
    const expected = {
      3: (2, 1, 0, 0, 0),
      4: (3, 1, 0, 0, 0),
      5: (3, 1, 1, 0, 0),
      6: (3, 1, 1, 1, 0),
      7: (3, 1, 1, 1, 1),
      8: (4, 1, 1, 1, 1),
      9: (4, 2, 1, 1, 1),
      10: (5, 2, 1, 1, 1),
      11: (6, 2, 1, 1, 1),
      12: (6, 3, 1, 1, 1),
      13: (7, 3, 1, 1, 1),
      15: (8, 4, 1, 1, 1),
      20: (12, 5, 1, 1, 1),
      300: (198, 99, 1, 1, 1),
    };
    for (final entry in expected.entries) {
      final c = engine.preset(entry.key);
      expect((c.mortal, c.vampire, c.phantom, c.jester, c.reaper), entry.value);
      expect(engine.validate(roster(entry.key), c), isEmpty);
      if (entry.key != 6) expect(preset(entry.key, reaperAtSix: true), c);
    }
    final alt = preset(6, reaperAtSix: true);
    expect(
      (alt.mortal, alt.vampire, alt.phantom, alt.jester, alt.reaper),
      (3, 1, 1, 0, 1),
    );
    expect(validate(roster(6), alt), isEmpty);
    expect(() => preset(2), throwsA(Violation.tooFewPlayers));
  });

  test('D02 all custom counts across both sides of each boundary', () {
    for (var n = 0; n <= 10; n++) {
      final players = roster(n);
      for (var v = -1; v <= 6; v++) {
        for (var mask = 0; mask < 64; mask++) {
          final p = mask % 4 - 1;
          final j = mask ~/ 4 % 4 - 1;
          final r = mask ~/ 16 - 1;
          final c = RoleConfig(
            total: n,
            vampire: v,
            phantom: p,
            jester: j,
            reaper: r,
          );
          final m = n - v - p - j - r;
          expect(c.mortal, m);
          expect(validate(players, c), {
            if (n < 3) Violation.tooFewPlayers,
            if (v <= 0) Violation.missingVampire,
            if (p != 0 && p != 1) Violation.invalidPhantom,
            if (j != 0 && j != 1) Violation.invalidJester,
            if (r != 0 && r != 1) Violation.invalidReaper,
            if (m < 2) Violation.tooFewMortals,
            if (m <= v) Violation.noMortalMajority,
          });
        }
      }
    }
    for (final issue in Violation.values) {
      expect(issue.reason.trim(), isNotEmpty);
    }
  });

  test(
    'D03 changing the roster invalidates stale settings before any draw',
    () {
      final players = roster(4);
      expect(validate(players, preset(7)), {Violation.playerCountMismatch});
      expect(
        () => engine.start(
          'r',
          players,
          preset(7),
          TimerDuration.off,
          category,
          pair,
        ),
        throwsA(Violation.playerCountMismatch),
      );
      expect(validate(players, preset(4)), isEmpty);
      const broken = [
        Player(id: 'a', name: ' A ', seat: 0),
        Player(id: 'a', name: 'a', seat: 0),
        Player(id: '', name: ' ', seat: 3),
      ];
      final issues = validate(broken, preset(3));
      expect(issues, {
        Violation.duplicateId,
        Violation.duplicateName,
        Violation.emptyName,
        Violation.invalidPlayerId,
        Violation.duplicateSeat,
        Violation.invalidSeat,
      });
      expect(issues.clear, throwsUnsupportedError);
    },
  );

  test(
    'D03 stable IDs are dealt in seat order without mutating the roster',
    () {
      final players = roster(3).reversed.toList();
      final state = RoundEngine(SequenceRandom([0, 2, 1, 0])).start(
        'r',
        players,
        preset(3),
        TimerDuration.off,
        category,
        pair,
        revision: 41,
      );
      expect(state.players, roster(3));
      expect(state.revision, 41);
      expect(players.first.seat, 2);
      players.clear();
      expect(state.players, hasLength(3));
      expect(state.players.clear, throwsUnsupportedError);
      expect(state.roles.clear, throwsUnsupportedError);
      expect(state.turns.clear, throwsUnsupportedError);
      expect(state.copyWith(), state);
      expect(state.copyWith().hashCode, state.hashCode);
    },
  );

  test('D04 optional roles are independent', () {
    for (var mask = 0; mask < 8; mask++) {
      final config = RoleConfig(
        total: 7,
        vampire: 1,
        phantom: mask & 1,
        jester: (mask >> 1) & 1,
        reaper: (mask >> 2) & 1,
      );
      final game = Game(7, config: config)
        ..deal()
        ..pick(Role.vampire);
      if (config.phantom == 1) game.pick(Role.phantom);
      expect(game.state.winner, Faction.good);
      expect(game.state.turns.length, 1 + config.phantom);
    }
  });
}
