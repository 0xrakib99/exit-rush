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

class EnemyStart {
  const EnemyStart(this.pos, this.direction);
  final GridPos pos;
  final GridPos direction;
}

/// One hand-designed maze.
/// Legend: # wall, . floor, S start, E exit, K key, C coin,
/// > < ^ v enemy start moving in that direction.
class LevelData {
  const LevelData({
    required this.number,
    required this.timeLimit,
    required this.rows,
  });

  final int number;
  final int timeLimit;
  final List<String> rows;

  int get width => rows.first.length;
  int get height => rows.length;

  String cellAt(GridPos p) {
    if (p.x < 0 || p.y < 0 || p.y >= height || p.x >= width) return '#';
    return rows[p.y][p.x];
  }

  bool isWall(GridPos p) => cellAt(p) == '#';

  GridPos get start => _find('S');
  GridPos get exit => _find('E');
  GridPos? get key {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (rows[y][x] == 'K') return GridPos(x, y);
      }
    }
    return null;
  }

  bool get requiresKey => key != null;

  List<GridPos> get coins {
    final result = <GridPos>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (rows[y][x] == 'C') result.add(GridPos(x, y));
      }
    }
    return result;
  }

  List<EnemyStart> get enemies {
    final result = <EnemyStart>[];
    const dirs = {
      '>': GridPos(1, 0),
      '<': GridPos(-1, 0),
      '^': GridPos(0, -1),
      'v': GridPos(0, 1),
    };
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final d = dirs[rows[y][x]];
        if (d != null) result.add(EnemyStart(GridPos(x, y), d));
      }
    }
    return result;
  }

  GridPos _find(String ch) {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (rows[y][x] == ch) return GridPos(x, y);
      }
    }
    throw StateError('Level $number has no $ch');
  }
}

const List<LevelData> kLevels = [
  LevelData(
    number: 1,
    timeLimit: 60,
    rows: [
      '#########',
      '#S..#...#',
      '#.##.#C.#',
      '#....#..#',
      '####.##.#',
      '#C...#..#',
      '#.####..#',
      '#......E#',
      '#########',
    ],
  ),
  LevelData(
    number: 2,
    timeLimit: 55,
    rows: [
      '#########',
      '#...#..S#',
      '#.C#.##.#',
      '#.C#....#',
      '#.##.####',
      '#..#...C#',
      '#..####.#',
      '#E......#',
      '#########',
    ],
  ),
  LevelData(
    number: 3,
    timeLimit: 60,
    rows: [
      '#########',
      '#K.....E#',
      '#.####..#',
      '#C...#..#',
      '####.##.#',
      '#....#..#',
      '#.##.#C.#',
      '#S.C#...#',
      '#########',
    ],
  ),
  LevelData(
    number: 4,
    timeLimit: 75,
    rows: [
      '###########',
      '#S....#...#',
      '#.###.#.#.#',
      '#...#...#.#',
      '###.#####.#',
      '#C..#...#C#',
      '#.##.#.#..#',
      '#....#.#.##',
      '#.####....#',
      '#....C...E#',
      '###########',
    ],
  ),
  LevelData(
    number: 5,
    timeLimit: 70,
    rows: [
      '###########',
      '#...#K...S#',
      '#.#.#.###.#',
      '#.#...#...#',
      '#.#####.###',
      '#C#...#..C#',
      '#..#.#.##.#',
      '##.#.#....#',
      '#....####.#',
      '#E.>.C....#',
      '###########',
    ],
  ),
  LevelData(
    number: 6,
    timeLimit: 65,
    rows: [
      '###########',
      '#....C...E#',
      '#.####....#',
      '#....#.#.##',
      '#.##.#.#..#',
      '#C..#..<#C#',
      '###.#####.#',
      '#...#...#.#',
      '#.###.#.#.#',
      '#S...C#...#',
      '###########',
    ],
  ),
  LevelData(
    number: 7,
    timeLimit: 90,
    rows: [
      '#############',
      '#S....#....K#',
      '#.###.#.###.#',
      '#...#...#...#',
      '###.#####.#.#',
      '#C....#...#.#',
      '#.###.#.###.#',
      '#...#.#...#.#',
      '#.###.#####.#',
      '#.....#...#C#',
      '#.#####.#.#.#',
      '#..>.C.....E#',
      '#############',
    ],
  ),
  LevelData(
    number: 8,
    timeLimit: 85,
    rows: [
      '#############',
      '#K....#....S#',
      '#.###.#.###.#',
      '#...#...#...#',
      '#.#.#####.###',
      '#.#v..#....C#',
      '#.###.#.###.#',
      '#.#...#.#...#',
      '#.#####.###.#',
      '#C#...#.....#',
      '#.#.#.#####.#',
      '#E.....C.<..#',
      '#############',
    ],
  ),
  LevelData(
    number: 9,
    timeLimit: 80,
    rows: [
      '#############',
      '#..C.C.....E#',
      '#.#####.#.#.#',
      '#.....#..<#C#',
      '#.###.#####.#',
      '#...#.#...#.#',
      '#.###.#.###.#',
      '#C....#...#.#',
      '###.#####.#.#',
      '#..>#...#...#',
      '#.###.#.###.#',
      '#S....#..K..#',
      '#############',
    ],
  ),
  LevelData(
    number: 10,
    timeLimit: 75,
    rows: [
      '#############',
      '#S..#C.....K#',
      '#.#.#.#.#.#.#',
      '#.#...#.#.#.#',
      '#.###.###.#.#',
      '#...#....v#C#',
      '###.#######.#',
      '#...#...#...#',
      '#.###.#.#.#.#',
      '#.#..<#.#...#',
      '#.#.#######.#',
      '#..>.....C.E#',
      '#############',
    ],
  ),
  LevelData(
    number: 11,
    timeLimit: 70,
    rows: [
      '#############',
      '#E.C...C...K#',
      '#.#.#.#####.#',
      '#C#...#.....#',
      '#.#####.###.#',
      '#.#...#^#...#',
      '#.###.#.###.#',
      '#.#...#....C#',
      '#.#.#####.###',
      '#...#...#<..#',
      '#.###.#.###.#',
      '#....>#....S#',
      '#############',
    ],
  ),
  LevelData(
    number: 12,
    timeLimit: 65,
    rows: [
      '#############',
      '#S.C..#....K#',
      '#.###.#.###.#',
      '#...#...#C..#',
      '###.#####.#.#',
      '#C....#..v#.#',
      '#.###.#.###.#',
      '#..C#.#...#.#',
      '#.###.#####.#',
      '#..<..#...#C#',
      '#.#####.#.#.#',
      '#....C.>...E#',
      '#############',
    ],
  ),
];
