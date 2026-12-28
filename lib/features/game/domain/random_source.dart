/// Supplies independent uniform draws for role and word selection.
abstract interface class RandomSource {
  /// Returns an integer in [0, upperExclusive).
  int nextInt(int upperExclusive);
}
