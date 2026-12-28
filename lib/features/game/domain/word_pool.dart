// This layer must resolve with the Dart SDK alone.
// ignore_for_file: always_use_package_imports
// All fields are final. The external immutable annotation is unavailable.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'random_source.dart';
import 'types.dart';

/// Pair to deal and the exact history entries to clear before adding it.
final class Draw {
  /// Creates a Draw value.
  new({required this.pair, required Set<String> clearUsed})
    : clearUsed = Set<String>.unmodifiable(clearUsed);

  /// Selected pair.
  final WordPair pair;

  /// IDs from the exhausted pool only.
  final Set<String> clearUsed;

  @override
  bool operator ==(Object other) =>
      other is Draw &&
      pair == other.pair &&
      clearUsed.length == other.clearUsed.length &&
      clearUsed.containsAll(other.clearUsed);

  @override
  int get hashCode => Object.hash(pair, Object.hashAllUnordered(clearUsed));
}

/// An empty selection means all open categories. A fully locked selection
/// falls back to the free bank, leaving the saved selection untouched.
Set<String> resolveEffectiveCategories(
  List<Category> categories,
  Set<String> selected, {
  required bool premium,
}) {
  final open = <String>{
    for (final category in categories)
      if (premium || !category.premium) category.id,
  };
  if (selected.isEmpty) return Set<String>.unmodifiable(open);
  final chosen = open.intersection(selected);
  if (chosen.isNotEmpty) return Set<String>.unmodifiable(chosen);
  return Set<String>.unmodifiable({
    for (final category in categories)
      if (!category.premium) category.id,
  });
}

/// Draws uniformly by pair ID. The cancelled ID belongs to the pool for
/// reset purposes but cannot be drawn on this retry, even in a new cycle.
Draw drawWordPair(
  RandomSource random,
  List<WordPair> eligible,
  Set<String> used, [
  String? cancelledPair,
]) {
  final pool = <String, WordPair>{};
  for (final pair in eligible) {
    if (!pair.isValid || pool.containsKey(pair.id)) {
      throw Violation.invalidPair;
    }
    pool[pair.id] = pair;
  }
  final available = pool.values.where((pair) => pair.id != cancelledPair);
  var choices = available.where((pair) => !used.contains(pair.id)).toList();
  final reset = choices.isEmpty;
  if (reset) choices = available.toList();
  if (choices.isEmpty) throw Violation.noEligiblePair;
  return Draw(
    pair: choices[random.nextInt(choices.length)],
    clearUsed: reset ? pool.keys.toSet() : const <String>{},
  );
}
