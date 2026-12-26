import 'package:exit_rush/controllers/app_controller.dart';
import 'package:exit_rush/controllers/game_session.dart';
import 'package:exit_rush/models/level_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Breadth-first search over non-wall cells (enemies ignored).
Set<GridPos> reachable(LevelData level, GridPos from) {
  final seen = <GridPos>{from};
  final queue = <GridPos>[from];
  while (queue.isNotEmpty) {
    final current = queue.removeAt(0);
    for (final dir in const [
      GridPos(1, 0),
      GridPos(-1, 0),
      GridPos(0, 1),
      GridPos(0, -1),
    ]) {
      final next = current + dir;
      if (!level.isWall(next) && !seen.contains(next)) {
        seen.add(next);
        queue.add(next);
      }
    }
  }
  return seen;
}

LevelData custom(List<String> rows, {int time = 30}) =>
    LevelData(number: 99, timeLimit: time, rows: rows);

void main() {
  group('level data validity', () {
    test('there are exactly 12 levels numbered 1..12', () {
      expect(kLevels.length, 12);
      for (var i = 0; i < kLevels.length; i++) {
        expect(kLevels[i].number, i + 1);
      }
    });

    for (final level in kLevels) {
      test('level ${level.number} is solvable and fully reachable', () {
        // Rectangular grid, exactly one start and one exit.
        for (final row in level.rows) {
          expect(row.length, level.width);
        }
        final all = level.rows.join();
        expect('S'.allMatches(all).length, 1);
        expect('E'.allMatches(all).length, 1);
        expect(level.coins, isNotEmpty);
        expect(level.timeLimit, greaterThan(0));

        final fromStart = reachable(level, level.start);
        // Every floor cell is reachable (no sealed pockets).
        for (var y = 0; y < level.height; y++) {
          for (var x = 0; x < level.width; x++) {
            final pos = GridPos(x, y);
            if (!level.isWall(pos)) {
              expect(
                fromStart,
                contains(pos),
                reason: 'cell $pos in level ${level.number} unreachable',
              );
            }
          }
        }
        // Exit, key and every coin reachable.
        expect(fromStart, contains(level.exit));
        for (final coin in level.coins) {
          expect(fromStart, contains(coin));
        }
        if (level.requiresKey) {
          expect(fromStart, contains(level.key));
          // And from the key the exit is reachable too.
          expect(reachable(level, level.key!), contains(level.exit));
        }
      });
    }

    test('later levels add keys and enemies', () {
      expect(kLevels.first.requiresKey, isFalse);
      expect(kLevels.first.enemies, isEmpty);
      expect(
        kLevels.where((l) => l.requiresKey).length,
        greaterThanOrEqualTo(6),
      );
      expect(kLevels.last.enemies.length, greaterThanOrEqualTo(3));
    });
  });

  group('game logic', () {
    test('walls block movement and do not count as moves', () {
      final session = GameSession(custom(['#####', '#S.E#', '#####']));
      expect(session.move(const GridPos(0, -1)), MoveResult.blockedWall);
      expect(session.moves, 0);
      expect(session.player, const GridPos(1, 1));
    });

    test('moving collects coins and reaching the exit wins', () {
      final session = GameSession(custom(['######', '#S.CE#', '######']));
      expect(session.move(const GridPos(1, 0)), MoveResult.moved);
      expect(session.move(const GridPos(1, 0)), MoveResult.collectedCoin);
      expect(session.coinsCollected, 1);
      expect(session.move(const GridPos(1, 0)), MoveResult.won);
      expect(session.status, GameStatus.won);
      expect(session.moves, 3);
      // Fast + all coins = 3 stars.
      expect(session.stars, 3);
    });

    test('locked exit blocks until the key is collected', () {
      final session = GameSession(custom(['#######', '#S.E.K#', '#######']));
      session.move(const GridPos(1, 0));
      expect(session.move(const GridPos(1, 0)), MoveResult.blockedLocked);
      expect(session.status, GameStatus.playing);
      // Walk around is impossible in this corridor, so use a loop level.
      final loop = GameSession(
        custom(['#######', '#S..KE#', '#.....#', '#######']),
      );
      loop.move(const GridPos(1, 0));
      loop.move(const GridPos(1, 0));
      expect(loop.move(const GridPos(1, 0)), MoveResult.collectedKey);
      expect(loop.hasKey, isTrue);
      expect(loop.move(const GridPos(1, 0)), MoveResult.won);
    });

    test('enemy touch costs a life and respawns; three hits lose', () {
      final session = GameSession(custom(['#######', '#S.>.E#', '#######']));
      session.move(const GridPos(1, 0));
      expect(session.move(const GridPos(1, 0)), MoveResult.hitEnemy);
      expect(session.lives, 2);
      expect(session.player, session.level.start);
      expect(session.status, GameStatus.playing);

      session.move(const GridPos(1, 0));
      session.move(const GridPos(1, 0));
      expect(session.lives, 1);
      session.move(const GridPos(1, 0));
      session.move(const GridPos(1, 0));
      expect(session.lives, 0);
      expect(session.status, GameStatus.lost);
    });

    test('enemies patrol, bounce off walls and can catch the player', () {
      final session = GameSession(custom(['########', '#S..>#.E', '########']));
      // Enemy at x=4 moving right hits the wall at x=5 and reverses.
      session.tickEnemies();
      expect(session.enemies.single.pos, const GridPos(3, 1));
      session.tickEnemies();
      expect(session.enemies.single.pos, const GridPos(2, 1));
      final caught = session.tickEnemies();
      expect(caught, isTrue);
      expect(session.lives, 2);
    });

    test('timer countdown loses at zero; pause freezes everything', () {
      final session = GameSession(custom(['#####', '#S.E#', '#####'], time: 2));
      session.pause();
      expect(session.tickSecond(), isFalse);
      expect(session.timeLeft, 2);
      expect(session.move(const GridPos(1, 0)), MoveResult.ignored);
      session.resume();
      expect(session.tickSecond(), isFalse);
      expect(session.tickSecond(), isTrue);
      expect(session.status, GameStatus.lost);
    });

    test('restart resets the attempt', () {
      final session = GameSession(kLevels.first);
      session.move(const GridPos(1, 0));
      session.tickSecond();
      session.reset();
      expect(session.player, kLevels.first.start);
      expect(session.moves, 0);
      expect(session.lives, 3);
      expect(session.timeLeft, kLevels.first.timeLimit);
      expect(session.status, GameStatus.playing);
    });

    test('slow win without all coins earns one star', () {
      final session = GameSession(
        custom(['#######', '#S..CE#', '#######'], time: 10),
      );
      for (var i = 0; i < 7; i++) {
        session.tickSecond();
      }
      session.move(const GridPos(1, 0));
      session.move(const GridPos(1, 0));
      // Skip the coin by... corridor forces it; instead verify star maths
      // on a level where the coin is off the path.
      final detour = GameSession(
        custom(['#######', '#S...E#', '#.C####', '#######'], time: 10),
      );
      for (var i = 0; i < 7; i++) {
        detour.tickSecond();
      }
      for (var i = 0; i < 4; i++) {
        detour.move(const GridPos(1, 0));
      }
      expect(detour.status, GameStatus.won);
      expect(detour.stars, 1);
      expect(session.status, GameStatus.playing);
    });
  });

  group('progression and settings persistence', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('winning unlocks the next level and keeps best stars/time', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(prefs);
      expect(controller.unlockedLevel, 1);
      expect(controller.isUnlocked(2), isFalse);
      expect(controller.nextPlayLevel, 1);

      await controller.recordWin(
        levelNumber: 1,
        earnedStars: 2,
        elapsedSeconds: 30,
      );
      expect(controller.unlockedLevel, 2);
      expect(controller.isUnlocked(2), isTrue);
      expect(controller.stars[1], 2);
      expect(controller.bestTimes[1], 30);
      expect(controller.nextPlayLevel, 2);

      // A worse replay does not lower stars or raise best time.
      await controller.recordWin(
        levelNumber: 1,
        earnedStars: 1,
        elapsedSeconds: 45,
      );
      expect(controller.stars[1], 2);
      expect(controller.bestTimes[1], 30);

      // Reload from the same store: everything persisted.
      final reloaded = AppController(prefs);
      expect(reloaded.unlockedLevel, 2);
      expect(reloaded.stars[1], 2);
      expect(reloaded.bestTimes[1], 30);
      expect(reloaded.totalStars, 2);
    });

    test('settings persist and reset clears only progress', () async {
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(prefs);
      await controller.setSound(false);
      await controller.setVibration(false);
      await controller.setBangla(true);
      await controller.recordWin(
        levelNumber: 1,
        earnedStars: 3,
        elapsedSeconds: 20,
      );

      final reloaded = AppController(prefs);
      expect(reloaded.sound, isFalse);
      expect(reloaded.vibration, isFalse);
      expect(reloaded.bangla, isTrue);
      expect(reloaded.strings.play, 'খেলো');

      await reloaded.resetProgress();
      expect(reloaded.unlockedLevel, 1);
      expect(reloaded.stars, isEmpty);
      expect(reloaded.bestTimes, isEmpty);
      expect(reloaded.bangla, isTrue);
    });
  });
}
