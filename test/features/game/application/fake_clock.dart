import 'package:hayooo/core/time/clock.dart';

final class FakeClock implements Clock {
  Duration time = Duration.zero;

  @override
  Duration elapsed() => time;

  @override
  DateTime nowUtc() => throw StateError('Timer accessed wall time');
}
