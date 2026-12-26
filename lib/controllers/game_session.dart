import '../models/level_data.dart';

enum GameStatus { playing, paused, won, lost }

enum MoveResult {
  moved,
  blockedWall,
  blockedLocked,
  collectedCoin,
  collectedKey,
  hitEnemy,
  won,
  ignored,
}

class Enemy {
  Enemy(this.pos, this.direction);
  GridPos pos;
  GridPos direction;
}

/// Pure game logic for one attempt at a level. No timers, no widgets,
/// so every rule is unit-testable.
class GameSession {
  GameSession(this.level) {
    reset();
  }

  final LevelData level;

  late GridPos player;
  late List<Enemy> enemies;
  late Set<GridPos> collectedCoins;
  late bool hasKey;
  late int moves;
  late int lives;
  late int timeLeft;
  late GameStatus status;

  int get coinsCollected => collectedCoins.length;
  int get totalCoins => level.coins.length;
  int get elapsed => level.timeLimit - timeLeft;

  /// 1 star for escaping, +1 for every coin, +1 for finishing fast
  /// (at least 40% of the time left).
  int get stars {
    if (status != GameStatus.won) return 0;
    var s = 1;
    if (totalCoins > 0 && coinsCollected == totalCoins) s++;
    if (timeLeft * 5 >= level.timeLimit * 2) s++;
    return s;
  }

  void reset() {
    player = level.start;
    enemies = level.enemies.map((e) => Enemy(e.pos, e.direction)).toList();
    collectedCoins = <GridPos>{};
    hasKey = false;
    moves = 0;
    lives = 3;
    timeLeft = level.timeLimit;
    status = GameStatus.playing;
  }

  void pause() {
    if (status == GameStatus.playing) status = GameStatus.paused;
  }

  void resume() {
    if (status == GameStatus.paused) status = GameStatus.playing;
  }

  MoveResult move(GridPos dir) {
    if (status != GameStatus.playing) return MoveResult.ignored;
    final next = player + dir;
    if (level.isWall(next)) return MoveResult.blockedWall;
    if (next == level.exit && level.requiresKey && !hasKey) {
      return MoveResult.blockedLocked;
    }
    player = next;
    moves++;

    if (enemies.any((e) => e.pos == player)) {
      return _hitEnemy();
    }
    if (next == level.key && !hasKey) {
      hasKey = true;
      return MoveResult.collectedKey;
    }
    if (level.cellAt(next) == 'C' && !collectedCoins.contains(next)) {
      collectedCoins.add(next);
      return MoveResult.collectedCoin;
    }
    if (next == level.exit) {
      status = GameStatus.won;
      return MoveResult.won;
    }
    return MoveResult.moved;
  }

  /// One second of countdown. Returns true when time ran out.
  bool tickSecond() {
    if (status != GameStatus.playing) return false;
    timeLeft--;
    if (timeLeft <= 0) {
      timeLeft = 0;
      status = GameStatus.lost;
      return true;
    }
    return false;
  }

  /// Move every enemy one step, bouncing off walls.
  /// Returns true when an enemy caught the player.
  bool tickEnemies() {
    if (status != GameStatus.playing) return false;
    for (final enemy in enemies) {
      var next = enemy.pos + enemy.direction;
      if (level.isWall(next) || next == level.exit) {
        enemy.direction = GridPos(-enemy.direction.x, -enemy.direction.y);
        next = enemy.pos + enemy.direction;
        if (level.isWall(next) || next == level.exit) continue;
      }
      enemy.pos = next;
    }
    if (enemies.any((e) => e.pos == player)) {
      _hitEnemy();
      return true;
    }
    return false;
  }

  MoveResult _hitEnemy() {
    lives--;
    if (lives <= 0) {
      status = GameStatus.lost;
    } else {
      // Respawn at the start; coins and key already earned are kept.
      player = level.start;
    }
    return MoveResult.hitEnemy;
  }
}
