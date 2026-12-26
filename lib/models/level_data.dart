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
/// 100 Hard (201-300). More arrows per level than v5, on a board
/// one column/row bigger so cells stay usable tap targets:
/// Easy 10x13 with 25-29 arrows, Medium 11x14 with 33-37,
/// Hard 12x15 with 41-45. Arrow count rises a little inside
/// each band. Arrows are 2-4 cells and drawn thin (see
/// maze_board.dart), so the denser board stays readable and
/// solvable by construction.
final List<LevelSpec> kLevels = [
  for (var i = 0; i < 300; i++)
    LevelSpec(
      number: i + 1,
      difficulty: Difficulty.values[i ~/ 100],
      cols: const [10, 11, 12][i ~/ 100],
      rows: const [13, 14, 15][i ~/ 100],
      arrowCount: const [25, 33, 41][i ~/ 100] + (i % 100) ~/ 20,
      minLength: 2,
      maxLength: 4,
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
  while (placed.length < spec.arrowCount && attempts < 4000) {
    attempts++;
    final length =
        spec.minLength + rng.nextInt(spec.maxLength - spec.minLength + 1);
    final start = GridPos(rng.nextInt(spec.cols), rng.nextInt(spec.rows));
    if (occupied.contains(start)) continue;
    final cells = <GridPos>[start];
    GridPos? lastDir;
    var ok = true;
    for (var i = 0; i < length - 1; i++) {
      final options = <(GridPos, GridPos)>[];
      for (final dir in _dirs) {
        if (lastDir != null && dir.x == -lastDir.x && dir.y == -lastDir.y) {
          continue;
        }
        final next = cells.last + dir;
        if (!_inside(spec, next)) continue;
        if (cells.contains(next) || occupied.contains(next)) continue;
        options.add((dir, next));
      }
      if (options.isEmpty) {
        ok = false;
        break;
      }
      // Prefer going straight sometimes, for long tangled routes.
      final straight = options.where((o) => o.$1 == lastDir).toList();
      final chosen = (straight.isNotEmpty && rng.nextDouble() < 0.45)
          ? straight.first
          : options[rng.nextInt(options.length)];
      cells.add(chosen.$2);
      lastDir = chosen.$1;
    }
    if (!ok || cells.length < spec.minLength || lastDir == null) continue;
    final arrow = ArrowPath(
      id: placed.length,
      cells: cells,
      direction: lastDir,
      colorIndex: placed.length % 7,
    );
    final ray = exitRay(spec, arrow);
    if (ray.any(cells.contains)) continue;
    if (ray.any(occupied.contains)) continue;
    placed.add(arrow);
    occupied.addAll(cells);
  }
  return placed;
}
