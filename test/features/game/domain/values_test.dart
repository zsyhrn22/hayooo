import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/domain/word_pool.dart';

import 'fixtures.dart';

void _sameValue(Object first, Object second) {
  expect(first, second);
  expect(first.hashCode, second.hashCode);
  expect({first, second}, hasLength(1));
}

void main() {
  test('command identity includes revision, action and target', () {
    final game = Game(3);
    final first = ChooseTarget('p0', expectedRevision: game.rev);
    final second = ChooseTarget('p0', expectedRevision: game.rev);
    _sameValue(first, second);
    expect(first, isNot(const ChooseTarget('p0', expectedRevision: 1)));
    expect(first, isNot(const ChooseTarget('p1', expectedRevision: 0)));
    expect(first, isNot(const Peek(expectedRevision: 0)));
    expect(
      const Peek(expectedRevision: 0),
      isNot(const PassCard(expectedRevision: 0)),
    );
    _sameValue(
      game.engine.apply(game.state, first),
      const Rejected(Violation.invalidPhase),
    );
    _sameValue(Accepted(game.state), Accepted(game.state.copyWith()));
  });

  test('bundle and draw snapshots freeze inputs and compare by content', () {
    final categories = [category];
    final pairs = [pair];
    final bundle = WordBankBundle(
      version: 1,
      categories: categories,
      pairs: pairs,
    );
    categories.clear();
    pairs.clear();
    _sameValue(
      bundle,
      WordBankBundle(
        version: 1,
        categories: const [category],
        pairs: const [pair],
      ),
    );
    expect(bundle.categories.clear, throwsUnsupportedError);
    expect(bundle.pairs.clear, throwsUnsupportedError);
    final used = {'one', 'two'};
    final first = Draw(pair: pair, clearUsed: used);
    used.clear();
    _sameValue(first, Draw(pair: pair, clearUsed: {'two', 'one'}));
    expect(first, isNot(Draw(pair: pair, clearUsed: {'one', 'other'})));
  });

  test('a restored round and scoreboard retain value identity', () {
    final game = Game(7)
      ..deal()
      ..pick(Role.reaper, pull: Role.jester)
      ..pick(Role.phantom)
      ..pick(Role.vampire)
      ..advance();
    final state = game.state;
    _sameValue(state, state.copyWith());
    final result = game.result;
    final roles = Map<String, Role>.fromEntries(
      result.roles.entries.toList().reversed,
    );
    final scores = result.scores.toList();
    final restored = RoundResult(
      roundId: state.id,
      winner: result.winner,
      original: result.original,
      similar: result.similar,
      category: category,
      roles: roles,
      scores: scores,
    );
    roles.clear();
    scores.clear();
    _sameValue(result, restored);
    _sameValue(
      game.engine.rank('s', state.players, [result]),
      game.engine.rank('s', state.players, [restored]),
    );
    expect(state.revealedRoles.clear, throwsUnsupportedError);
    expect(state.eliminatedIds.clear, throwsUnsupportedError);
    expect(state.activePlayers.clear, throwsUnsupportedError);
    expect(state.eliminatedPlayers.clear, throwsUnsupportedError);
  });
}
