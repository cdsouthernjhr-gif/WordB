/// Time sources and tamper-resistant elapsed-time tracking.
///
/// Policy (documented in docs/game_rules.md):
///  * Elapsed time = max(monotonic elapsed, wall-clock elapsed, checkpoint).
///    Moving the device clock backwards can never add time; moving it forward
///    can only shorten the game. Android's monotonic clock pauses in deep
///    sleep, and the wall clock covers that gap.
///  * The timer keeps running while the app is in the background, unless
///    pausing is enabled, in which case backgrounding pauses the game.
///  * Paused time is excluded from game time, capped by [PausePolicy].
library;

/// Abstract time source so engines are testable with a fake clock.
abstract class TimeSource {
  /// Wall-clock time.
  DateTime now();

  /// Monotonic time since an arbitrary origin.
  Duration monotonic();
}

class SystemTimeSource implements TimeSource {
  SystemTimeSource() : _stopwatch = Stopwatch()..start();
  final Stopwatch _stopwatch;

  @override
  DateTime now() => DateTime.now();

  @override
  Duration monotonic() => _stopwatch.elapsed;
}

/// Limits applied when the player enables pausing.
class PausePolicy {
  const PausePolicy({this.maxPauses = 3, this.maxTotalPause = const Duration(seconds: 60)});
  final int maxPauses;
  final Duration maxTotalPause;
}

class GameTimer {
  GameTimer({
    required this.source,
    required this.duration,
    required this.startedAt,
    Duration restoredElapsed = Duration.zero,
    Duration restoredPaused = Duration.zero,
    this.pauseEnabled = false,
    this.pausePolicy = const PausePolicy(),
    int restoredPauseCount = 0,
  })  : _monoOrigin = source.monotonic(),
        _restoredRaw = restoredElapsed + restoredPaused,
        _pausedTotal = restoredPaused,
        _pauseCount = restoredPauseCount;

  final TimeSource source;
  final Duration duration;
  final DateTime startedAt;
  final bool pauseEnabled;
  final PausePolicy pausePolicy;

  final Duration _monoOrigin;
  final Duration _restoredRaw;
  Duration _pausedTotal;
  Duration? _pauseStartedRaw;
  int _pauseCount;

  /// Raw elapsed time including pauses.
  Duration get _raw {
    final mono = _restoredRaw + (source.monotonic() - _monoOrigin);
    final wall = source.now().difference(startedAt);
    return mono > wall ? mono : wall;
  }

  bool get isPaused => _pauseStartedRaw != null && !_pauseBudgetExhausted;

  bool get _pauseBudgetExhausted =>
      _pauseStartedRaw != null && _pausedTotal + (_raw - _pauseStartedRaw!) >= pausePolicy.maxTotalPause;

  Duration get pausedTotal {
    if (_pauseStartedRaw == null) return _pausedTotal;
    final current = _pausedTotal + (_raw - _pauseStartedRaw!);
    return current > pausePolicy.maxTotalPause ? pausePolicy.maxTotalPause : current;
  }

  int get pauseCount => _pauseCount;

  bool get canPause =>
      pauseEnabled &&
      _pauseStartedRaw == null &&
      _pauseCount < pausePolicy.maxPauses &&
      _pausedTotal < pausePolicy.maxTotalPause &&
      !isExpired;

  /// Game time elapsed (excludes paused time), clamped to [duration].
  Duration get elapsed {
    final value = _raw - pausedTotal;
    if (value < Duration.zero) return Duration.zero;
    return value > duration ? duration : value;
  }

  Duration get remaining => duration - elapsed;
  bool get isExpired => elapsed >= duration;

  bool pause() {
    if (!canPause) return false;
    _pauseStartedRaw = _raw;
    _pauseCount++;
    return true;
  }

  void resume() {
    if (_pauseStartedRaw == null) return;
    _pausedTotal = pausedTotal;
    _pauseStartedRaw = null;
  }
}
