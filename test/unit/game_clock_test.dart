import 'package:flutter_test/flutter_test.dart';
import 'package:word_battle/core/time/game_clock.dart';

import '../support/fake_time.dart';

void main() {
  late FakeTimeSource t;
  setUp(() => t = FakeTimeSource(DateTime(2026, 1, 1, 12)));

  GameTimer timer({bool pause = false, Duration duration = const Duration(seconds: 60)}) =>
      GameTimer(source: t, duration: duration, startedAt: t.now(), pauseEnabled: pause);

  test('elapsed follows monotonic time without drift', () {
    final g = timer();
    t.advance(const Duration(seconds: 15, milliseconds: 250));
    expect(g.elapsed, const Duration(seconds: 15, milliseconds: 250));
    expect(g.remaining, const Duration(seconds: 44, milliseconds: 750));
  });

  test('expires at the deadline and clamps', () {
    final g = timer(duration: const Duration(seconds: 30));
    t.advance(const Duration(seconds: 29));
    expect(g.isExpired, isFalse);
    t.advance(const Duration(seconds: 5));
    expect(g.isExpired, isTrue);
    expect(g.remaining, Duration.zero);
  });

  test('moving the wall clock backwards never adds time', () {
    final g = timer();
    t.advance(const Duration(seconds: 20));
    t.setWall(t.now().subtract(const Duration(hours: 1)));
    expect(g.elapsed, const Duration(seconds: 20));
  });

  test('deep sleep (monotonic paused) is covered by wall clock', () {
    final g = timer();
    t.advanceWallOnly(const Duration(seconds: 40));
    expect(g.elapsed, const Duration(seconds: 40));
  });

  test('background without pause enabled keeps the clock running', () {
    final g = timer();
    expect(g.pause(), isFalse);
    t.advance(const Duration(seconds: 10));
    expect(g.elapsed, const Duration(seconds: 10));
  });

  test('pause excludes paused time, within policy limits', () {
    final g = timer(pause: true);
    t.advance(const Duration(seconds: 10));
    expect(g.pause(), isTrue);
    t.advance(const Duration(seconds: 20));
    expect(g.isPaused, isTrue);
    expect(g.elapsed, const Duration(seconds: 10));
    g.resume();
    t.advance(const Duration(seconds: 5));
    expect(g.elapsed, const Duration(seconds: 15));
  });

  test('pause budget is capped at 60 seconds total', () {
    final g = timer(pause: true, duration: const Duration(seconds: 300));
    g.pause();
    t.advance(const Duration(seconds: 90));
    expect(g.isPaused, isFalse, reason: 'auto-resumes when budget is used');
    expect(g.elapsed, const Duration(seconds: 30));
    expect(g.canPause, isFalse);
  });

  test('maximum number of pauses', () {
    final g = timer(pause: true);
    for (var i = 0; i < 3; i++) {
      expect(g.pause(), isTrue);
      t.advance(const Duration(seconds: 1));
      g.resume();
    }
    expect(g.pause(), isFalse);
  });

  test('restore after process death counts the time the app was dead', () {
    final started = t.now();
    t.advance(const Duration(seconds: 20));
    // App killed: new time source origin, 30s pass on the wall clock.
    final t2 = FakeTimeSource(started.add(const Duration(seconds: 50)));
    final restored = GameTimer(
      source: t2,
      duration: const Duration(seconds: 60),
      startedAt: started,
      restoredElapsed: const Duration(seconds: 20),
    );
    expect(restored.elapsed, const Duration(seconds: 50));
  });

  test('restore with rolled-back clock uses the checkpoint', () {
    final started = t.now();
    final t2 = FakeTimeSource(started.subtract(const Duration(minutes: 5)));
    final restored = GameTimer(
      source: t2,
      duration: const Duration(seconds: 60),
      startedAt: started,
      restoredElapsed: const Duration(seconds: 25),
    );
    expect(restored.elapsed, const Duration(seconds: 25));
  });
}
