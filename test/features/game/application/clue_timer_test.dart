import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/application/clue_timer.dart';
import 'package:hayooo/features/game/domain/types.dart';

import 'fake_clock.dart';

void main() {
  test('start is idempotent, pause preserves time, reset waits for start', () {
    final clock = FakeClock();
    final timer = ClueTimer(clock: clock, duration: TimerDuration.seconds15);
    expect(timer.isRunning, isFalse);
    timer.start();
    clock.time = const Duration(milliseconds: 3001);
    timer.start();
    expect(timer.remainingMs, 11999);
    timer.pause();
    clock.time = const Duration(days: 2);
    expect(timer.remainingMs, 11999);
    timer.start();
    clock.time += const Duration(seconds: 12);
    expect(timer.remainingMs, 0);
    expect(timer.isTimeUp, isTrue);
    expect(timer.isRunning, isFalse);
    timer.start();
    expect(timer.remainingMs, 0);
    timer.reset();
    expect(timer.remainingMs, 15000);
    expect(timer.isRunning, isFalse);
    expect(timer.isTimeUp, isFalse);
  });

  test('off never expires, restored countdown never autostarts', () {
    final clock = FakeClock();
    final off = ClueTimer(clock: clock, duration: TimerDuration.off)..start();
    expect(off.isRunning, isFalse);
    expect(off.isTimeUp, isFalse);
    final restored = ClueTimer(
      clock: clock,
      duration: TimerDuration.seconds20,
      remainingMs: 100,
    );
    clock.time = const Duration(days: 1);
    expect(restored.remainingMs, 100);
    restored.start();
    clock.time += const Duration(microseconds: 99999);
    expect(restored.remainingMs, 1);
    clock.time += const Duration(microseconds: 1);
    expect(restored.isTimeUp, isTrue);
  });
}
