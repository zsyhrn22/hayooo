import 'dart:math';

import 'package:hayooo/features/game/domain/random_source.dart';

final class SecureRandom implements RandomSource {
  final _random = Random.secure();

  @override
  int nextInt(int upperExclusive) => _random.nextInt(upperExclusive);
}
