import 'package:word_battle/core/time/game_clock.dart';

/// Controllable clock: monotonic and wall time can move independently.
class FakeTimeSource implements TimeSource {
  FakeTimeSource(this._wall);

  DateTime _wall;
  Duration _mono = Duration.zero;

  @override
  DateTime now() => _wall;

  @override
  Duration monotonic() => _mono;

  void advance(Duration d) {
    _wall = _wall.add(d);
    _mono += d;
  }

  /// Device asleep: wall time moves, monotonic clock does not.
  void advanceWallOnly(Duration d) => _wall = _wall.add(d);

  void setWall(DateTime wall) => _wall = wall;
}
