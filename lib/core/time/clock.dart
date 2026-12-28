/// Abstract clock providing UTC wall-clock time and monotonic elapsed time.
abstract interface class Clock {
  /// Returns the current wall-clock timestamp in UTC.
  DateTime nowUtc();

  /// Returns monotonic elapsed time since clock creation (immune to wall-clock
  /// adjustments), used for clue timers and durations.
  Duration elapsed();
}

/// Production [Clock] backed by [DateTime.now] and a monotonic [Stopwatch].
final class SystemClock implements Clock {
  new() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  Duration elapsed() => _stopwatch.elapsed;
}
