/// Elapsed-time clock for one level attempt.
///
/// Time is accumulated in segments: [pause] folds the running
/// segment into the total and [resume] starts a new segment, so
/// paused time (pause screen, app in background) never counts.
/// The clock source is injectable for tests; by default it is a
/// monotonic [Stopwatch], so wall-clock changes cannot skew it.
class LevelTimer {
  LevelTimer({int Function()? nowMs}) : _nowMs = nowMs ?? _monotonicMs;

  static final Stopwatch _stopwatch = Stopwatch()..start();
  static int _monotonicMs() => _stopwatch.elapsedMilliseconds;

  final int Function() _nowMs;

  int _accumulatedMs = 0;
  int? _segmentStartMs;
  bool _finished = false;

  bool get isRunning => _segmentStartMs != null;
  bool get isFinished => _finished;

  Duration get elapsed {
    var ms = _accumulatedMs;
    final start = _segmentStartMs;
    if (start != null) {
      final delta = _nowMs() - start;
      if (delta > 0) ms += delta;
    }
    return Duration(milliseconds: ms);
  }

  int get elapsedMs => elapsed.inMilliseconds;

  /// Start (or restart from zero) and run.
  void start() {
    _accumulatedMs = 0;
    _finished = false;
    _segmentStartMs = _nowMs();
  }

  /// Freeze the clock; time spent paused does not count.
  void pause() {
    final start = _segmentStartMs;
    if (start == null) return;
    final delta = _nowMs() - start;
    if (delta > 0) _accumulatedMs += delta;
    _segmentStartMs = null;
  }

  /// Continue after [pause]. Does nothing once [stop] was called.
  void resume() {
    if (_finished || isRunning) return;
    _segmentStartMs = _nowMs();
  }

  /// Stop for good (level won / game over) and return the final time.
  Duration stop() {
    pause();
    _finished = true;
    return elapsed;
  }

  /// Back to 00:00 and running again (restart button).
  void reset() => start();
}
