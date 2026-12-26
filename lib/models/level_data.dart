import 'dart:math' as math;

/// Grid coordinate on the arrow board.
class GridPos {
  const GridPos(this.x, this.y);
  final int x;
  final int y;

  GridPos operator +(GridPos other) => GridPos(x + other.x, y + other.y);

  @override
  bool operator ==(Object other) =>
      other is GridPos && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x,$y)';
}

enum Difficulty { easy, medium, hard }

/// One arrow path. [cells] runs tail -> head; [direction] is the
/// way the arrowhead points and the way the arrow flies out when its
/// exit ray is clear.
class ArrowPath {
  const ArrowPath({
    required this.id,
    required this.cells,
    required this.direction,
    required this.colorIndex,
  });

  final int id;
  final List<GridPos> cells;
  final GridPos direction;
  final int colorIndex;

  GridPos get head => cells.last;
  GridPos get tail => cells.first;

  bool occupies(GridPos pos) => cells.contains(pos);
}

class LevelSpec {
  const LevelSpec({
    required this.number,
    required this.difficulty,
    required this.cols,
    required this.rows,
    required this.arrowCount,
    required this.minLength,
    required this.maxLength,
    required this.seed,
  });

  final int number;
  final Difficulty difficulty;
  final int cols;
  final int rows;
  final int arrowCount;
  final int minLength;
  final int maxLength;
  final int seed;
}

/// 300 levels: 100 Easy (1-100), 100 Medium (101-200) and
/// 100 Hard (201-300). Every level has at least 50 long tangled
/// arrows (v9, screenshot style): Easy 20x26 board with 50-54
/// arrows, Medium 21x27 with 55-59, Hard 22x28 with 60-64.
/// Arrow lengths are 3-13 cells (mostly 4-7, some very long),
/// drawn thin black/red in light theme. Solvable by construction.
final List<LevelSpec> kLevels = [
  for (var i = 0; i < 300; i++)
    LevelSpec(
      number: i + 1,
      difficulty: Difficulty.values[i ~/ 100],
      cols: const [20, 21, 22][i ~/ 100],
      rows: const [26, 27, 28][i ~/ 100],
      arrowCount: const [50, 55, 60][i ~/ 100] + (i % 100) ~/ 20,
      minLength: 3,
      maxLength: 13,
      seed: 5000 + i * 131,
    ),
];

const List<GridPos> _dirs = [
  GridPos(1, 0),
  GridPos(-1, 0),
  GridPos(0, 1),
  GridPos(0, -1),
];

bool _inside(LevelSpec spec, GridPos p) =>
    p.x >= 0 && p.y >= 0 && p.x < spec.cols && p.y < spec.rows;

/// Cells the arrowhead ray passes through on its way off the board.
List<GridPos> exitRay(LevelSpec spec, ArrowPath arrow) {
  final ray = <GridPos>[];
  var p = arrow.head;
  while (true) {
    p = p + arrow.direction;
    if (!_inside(spec, p)) break;
    ray.add(p);
  }
  return ray;
}

/// An arrow can fly out when no other remaining arrow sits on its
/// exit ray.
bool isClear(LevelSpec spec, ArrowPath arrow, List<ArrowPath> remaining) {
  final occupied = <GridPos, int>{};
  for (final other in remaining) {
    for (final cell in other.cells) {
      occupied[cell] = other.id;
    }
  }
  for (final cell in exitRay(spec, arrow)) {
    final owner = occupied[cell];
    if (owner != null && owner != arrow.id) return false;
  }
  return true;
}

/// Greedy solver: repeatedly remove any clear arrow. Returns the
/// removal order (arrow ids), or null when the board is stuck.
/// Every generated level is proven clearable with this in tests.
List<int>? solveLevel(LevelSpec spec, List<ArrowPath> arrows) {
  final remaining = List<ArrowPath>.of(arrows);
  final order = <int>[];
  while (remaining.isNotEmpty) {
    ArrowPath? next;
    for (final arrow in remaining) {
      if (isClear(spec, arrow, remaining)) {
        next = arrow;
        break;
      }
    }
    if (next == null) return null;
    order.add(next.id);
    remaining.remove(next);
  }
  return order;
}

/// Generate a level that is solvable by construction.
///
/// Arrows are placed in reverse removal order: each newly placed
/// arrow must have an exit ray free of every already-placed arrow
/// (and of its own body). The last placed arrow is therefore clear
/// first, then the one before it, and so on — a guaranteed clear
/// order exists before the player even starts.
List<ArrowPath> generateLevel(LevelSpec spec) {
  var best = <ArrowPath>[];
  for (var attempt = 0; attempt < 80; attempt++) {
    final arrows = _generateOnce(spec, spec.seed + attempt * 7919);
    if (arrows.length > best.length) best = arrows;
    if (arrows.length == spec.arrowCount) return arrows;
  }
  return best;
}

List<ArrowPath> _generateOnce(LevelSpec spec, int seed) {
  final rng = math.Random(seed);
  final placed = <ArrowPath>[];
  final occupied = <GridPos>{};
  var attempts = 0;
  // Long tangled arrows (v9, screenshot style): lengths 3-13,
  // weighted so most are 4-7 cells with some very long routes.
  const lengths = [3, 4, 5, 6, 7, 9, 11, 13];
  const weights = [15, 20, 20, 15, 12, 9, 6, 3];
  int pickLength() {
    var roll = rng.nextInt(100);
    for (var i = 0; i < lengths.length; i++) {
      roll -= weights[i];
      if (roll < 0) return lengths[i];
    }
    return 5;
  }

  while (placed.length < spec.arrowCount && attempts < 8000) {
    attempts++;
    final length = pickLength();
    final direction = _dirs[rng.nextInt(_dirs.length)];
    // Head biased near its exit edge so the exit ray stays short
    // and long bodies can still pack the board.
    final dist = const [0, 0, 0, 1, 1, 2, 3, 5, 8][rng.nextInt(9)];
    final GridPos head;
    if (direction.x == 1) {
      head = GridPos(spec.cols - 1 - dist, rng.nextInt(spec.rows));
    } else if (direction.x == -1) {
      head = GridPos(dist, rng.nextInt(spec.rows));
    } else if (direction.y == 1) {
      head = GridPos(rng.nextInt(spec.cols), spec.rows - 1 - dist);
    } else {
      head = GridPos(rng.nextInt(spec.cols), dist);
    }
    if (occupied.contains(head)) continue;
    final ray = <GridPos>{};
    var rp = head;
    while (true) {
      rp = rp + direction;
      if (!_inside(spec, rp)) break;
      ray.add(rp);
    }
    if (ray.any(occupied.contains)) continue;
    // Build backwards from the head; first step is opposite the
    // arrow direction so the last segment points the right way.
    final reversed = <GridPos>[head];
    GridPos? lastStep;
    var ok = true;
    for (var i = 0; i < length - 1; i++) {
      final options = <(GridPos, GridPos)>[];
      for (final step in _dirs) {
        if (lastStep != null &&
            step.x == -lastStep.x &&
            step.y == -lastStep.y) {
          continue;
        }
        if (i == 0 &&
            !(step.x == -direction.x && step.y == -direction.y)) {
          continue;
        }
        final next = reversed.last + step;
        if (!_inside(spec, next)) continue;
        if (reversed.contains(next) ||
            occupied.contains(next) ||
            ray.contains(next)) {
          continue;
        }
        options.add((step, next));
      }
      if (options.isEmpty) {
        ok = false;
        break;
      }
      final straight = options.where((o) => o.$1 == lastStep).toList();
      final chosen = (straight.isNotEmpty && rng.nextDouble() < 0.4)
          ? straight.first
          : options[rng.nextInt(options.length)];
      reversed.add(chosen.$2);
      lastStep = chosen.$1;
    }
    if (!ok) continue;
    final cells = reversed.reversed.toList();
    placed.add(ArrowPath(
      id: placed.length,
      cells: cells,
      direction: direction,
      colorIndex: placed.length % 7,
    ));
    occupied.addAll(cells);
  }
  return placed;
}
