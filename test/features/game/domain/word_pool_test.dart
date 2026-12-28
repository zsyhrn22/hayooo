import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/domain/word_pool.dart';

import 'fixtures.dart';

const _other = Category(id: 'b', name: 'Benda', premium: false, position: 2);
const _locked = Category(id: 'p', name: 'Tokoh', premium: true, position: 3);
const List<Category> _categories = [category, _other, _locked];

WordPair _word(String id, String categoryId) => WordPair(
  id: id,
  categoryId: categoryId,
  a: 'A$id',
  b: 'B$id',
  level: Level.sulit,
);

void main() {
  final bank = WordBankBundle(
    version: 1,
    categories: _categories,
    pairs: [pair, _word('w2', 'c'), _word('w3', 'b'), _word('w4', 'p')],
  );

  test('D07 D09 single, combined, random and expired premium selections', () {
    for (final (premium, selected, expected) in [
      (true, <String>{}, {'c', 'b', 'p'}),
      (false, <String>{}, {'c', 'b'}),
      (true, {'p'}, {'p'}),
      (true, {'c', 'p'}, {'c', 'p'}),
      (false, {'c', 'p'}, {'c'}),
      (false, {'p'}, {'c', 'b'}),
      (false, {'b'}, {'b'}),
    ]) {
      final ids = resolveEffectiveCategories(
        bank.categories,
        selected,
        premium: premium,
      );
      expect(ids, expected);
      final eligible = bank.eligiblePairs(ids);
      expect(eligible.map((p) => p.categoryId).toSet(), expected);
      expect(ids.clear, throwsUnsupportedError);
      expect(eligible.clear, throwsUnsupportedError);
      for (var i = 0; i < eligible.length; i++) {
        final drawn = RoundEngine(SequenceRandom([i])).draw(eligible, {});
        expect(drawn.pair, eligible[i]);
      }
    }
  });

  test('D08 30 unique draws then reset only the selected bank', () {
    final engine = RoundEngine(SeededRandom(42));
    final eligible = [for (var i = 0; i < 30; i++) _word('w$i', 'b')];
    final used = {'unrelated'};
    for (var i = 0; i < 30; i++) {
      final draw = engine.draw(eligible, used);
      expect(draw.clearUsed, isEmpty);
      expect(used.add(draw.pair.id), isTrue);
    }
    final reset = engine.draw(eligible, used);
    expect(reset.clearUsed, eligible.map((p) => p.id).toSet());
    expect(reset.clearUsed.clear, throwsUnsupportedError);
    expect(used.difference(reset.clearUsed), {'unrelated'});
    expect(used, hasLength(31));
  });

  test(
    'D08 changing categories preserves history across directions and restarts',
    () {
      final used = {'w', 'w2', 'w4'};
      final union = bank.eligiblePairs({'c', 'b'});
      final draw = RoundEngine(SequenceRandom([0])).draw(union, used);
      expect(draw.pair.id, 'w3');
      expect(draw.clearUsed, isEmpty);
      final restored = {...used, draw.pair.id};
      final reset = RoundEngine(SequenceRandom([1]))
          .draw(bank.eligiblePairs({'c'}), restored);
      expect(reset.clearUsed, {'w', 'w2'});
      expect(reset.pair.id, 'w2');
      expect(restored.difference(reset.clearUsed), {'w3', 'w4'});
      final reversed = Game(3, direction: 1);
      expect(reversed.state.pair.id, pair.id);
      expect(
        RoundEngine(SequenceRandom([0])).draw(union, {pair.id}).pair.id,
        'w2',
      );
    },
  );

  test('D22 leaked ID stays excluded before and after a cycle reset', () {
    final engine = RoundEngine(SequenceRandom([0, 0, 0]));
    final eligible = bank.eligiblePairs({'c'});
    expect(engine.draw(eligible, {}, 'w').pair.id, 'w2');
    expect(engine.draw(eligible, {'w'}, 'w').clearUsed, isEmpty);
    final draw = engine.draw(eligible, {'w', 'w2', 'w3'}, 'w');
    expect(draw.pair.id, 'w2');
    expect(draw.clearUsed, {'w', 'w2'});
    expect(
      () => engine.draw([pair], {'w'}, 'w'),
      throwsA(Violation.noEligiblePair),
    );
    expect(() => engine.draw([], {}), throwsA(Violation.noEligiblePair));
    expect(() => engine.draw([pair, pair], {}), throwsA(Violation.invalidPair));
  });

  test('invalid pairs fail before any random choice', () {
    const invalid = WordPair(
      id: 'bad',
      categoryId: 'c',
      a: ' Teh',
      b: 'teh ',
      level: Level.mudah,
    );
    final engine = RoundEngine(SequenceRandom([]));
    expect(() => engine.draw([invalid], {}), throwsA(Violation.invalidPair));
    expect(
      () => engine.start(
        'r',
        roster(3),
        engine.preset(3),
        TimerDuration.off,
        category,
        invalid,
      ),
      throwsA(Violation.invalidPair),
    );
  });

  test('D09 access changes affect only the next draw', () {
    final premiumPair = bank.pairs.last;
    final engine = RoundEngine(SeededRandom(3));
    final state = engine.start(
      'r',
      roster(3),
      engine.preset(3),
      TimerDuration.off,
      _locked,
      premiumPair,
    );
    final open = resolveEffectiveCategories(_categories, {'p'}, premium: false);
    expect(bank.eligiblePairs(open), isNot(contains(premiumPair)));
    expect(state.copyWith().pair, premiumPair);
    expect(state.category, _locked);
    expect(
      () => engine.start(
        'r',
        roster(3),
        engine.preset(3),
        TimerDuration.off,
        category,
        premiumPair,
      ),
      throwsA(Violation.invalidPair),
    );
    expect(
      () => engine.start(
        '',
        roster(3),
        engine.preset(3),
        TimerDuration.off,
        category,
        pair,
      ),
      throwsA(Violation.invalidRoundId),
    );
  });
}
