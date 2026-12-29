import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/game/domain/types.dart';

/// A passive countdown. The round controller decides when to start it.
final class ClueTimer {
  new({required this._clock, required this.duration, int? remainingMs})
    : _remaining = Duration(
        milliseconds: (remainingMs ?? duration.seconds * 1000).clamp(
          0,
          duration.seconds * 1000,
        ),
      );

  final Clock _clock;
  final TimerDuration duration;
  Duration _remaining;
  Duration? _started;

  Duration get _left {
    final start = _started;
    if (start == null) return _remaining;
    final left = _remaining - (_clock.elapsed() - start);
    return left.isNegative ? Duration.zero : left;
  }

  int get remainingMs => (_left.inMicroseconds + 999) ~/ 1000;
  bool get isRunning => _started != null && remainingMs > 0;
  bool get isTimeUp => duration != TimerDuration.off && remainingMs == 0;

  void start() {
    if (remainingMs > 0) _started ??= _clock.elapsed();
  }

  void pause() {
    _remaining = _left;
    _started = null;
  }

  void reset() {
    _started = null;
    _remaining = Duration(seconds: duration.seconds);
  }
}
