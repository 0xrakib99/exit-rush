import '../models/level_data.dart';

enum GameStatus { playing, won, lost }

enum TapResult { cleared, blocked, ignored }

/// Pure Neon Arrow Maze logic for one attempt. No widgets, no timers,
/// so every rule is unit-testable.
///
/// Tap an arrow: if its exit ray is clear it flies out and pops its
/// balloon; if another arrow blocks the ray it stays and you lose a
/// heart. Clear every arrow to win; lose all 3 hearts and it is over.
class GameSession {
  GameSession(this.spec, {List<ArrowPath>? arrows})
      : _allArrows = arrows ?? generateLevel(spec) {
    reset();
  }

  final LevelSpec spec;
  final List<ArrowPath> _allArrows;

  late List<ArrowPath> remaining;
  late int hearts;
  late int streak;
  late int bestStreak;
  late int heartsLost;
  late int hintsLeft;
  late GameStatus status;

  /// Arrow currently highlighted by a hint, if any.
  int? hintArrowId;

  int get totalArrows => _allArrows.length;
  int get cleared => totalArrows - remaining.length;

  /// Balloons pop one per cleared arrow.
  int get balloonsPopped => cleared;
  int get totalBalloons => totalArrows;

  /// 0..100, shown in the header progress pill.
  int get progressPercent =>
      totalArrows == 0 ? 100 : (cleared * 100) ~/ totalArrows;

  /// The (+3 crown) bonus: earned with a streak of 5 or more.
  int get crownBonus => bestStreak >= 5 ? 3 : 0;

  /// 3 stars with no heart lost, 2 with one lost, 1 otherwise.
  int get stars {
    if (status != GameStatus.won) return 0;
    if (heartsLost == 0) return 3;
    if (heartsLost == 1) return 2;
    return 1;
  }

  void reset() {
    remaining = List<ArrowPath>.of(_allArrows);
    hearts = 3;
    streak = 0;
    bestStreak = 0;
    heartsLost = 0;
    hintsLeft = 3;
    status = GameStatus.playing;
    hintArrowId = null;
  }

  ArrowPath? arrowAt(GridPos pos) {
    for (final arrow in remaining) {
      if (arrow.occupies(pos)) return arrow;
    }
    return null;
  }

  bool canClear(ArrowPath arrow) => isClear(spec, arrow, remaining);

  /// Tap an arrow by id. A clear arrow is removed at once in the
  /// model; the widget animates a copy flying out.
  TapResult tapArrow(int arrowId) {
    if (status != GameStatus.playing) return TapResult.ignored;
    final arrow = remaining.where((a) => a.id == arrowId).firstOrNull;
    if (arrow == null) return TapResult.ignored;
    if (!canClear(arrow)) {
      hearts--;
      heartsLost++;
      streak = 0;
      if (hearts <= 0) {
        hearts = 0;
        status = GameStatus.lost;
      }
      return TapResult.blocked;
    }
    remaining.remove(arrow);
    if (hintArrowId == arrowId) hintArrowId = null;
    streak++;
    if (streak > bestStreak) bestStreak = streak;
    if (remaining.isEmpty) status = GameStatus.won;
    return TapResult.cleared;
  }

  /// Highlight one arrow that can clear right now. Returns its id,
  /// or null when no hints are left / nothing can move.
  int? useHint() {
    if (status != GameStatus.playing || hintsLeft <= 0) return null;
    for (final arrow in remaining) {
      if (canClear(arrow)) {
        hintsLeft--;
        hintArrowId = arrow.id;
        return arrow.id;
      }
    }
    return null;
  }
}
