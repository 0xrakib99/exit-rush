import 'dart:io';

import 'package:exit_rush/controllers/app_controller.dart';
import 'package:exit_rush/controllers/game_session.dart';
import 'package:exit_rush/models/level_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

LevelSpec spec({int cols = 5, int rows = 4, int arrows = 2}) => LevelSpec(
  number: 99,
  difficulty: Difficulty.easy,
  cols: cols,
  rows: rows,
  arrowCount: arrows,
  minLength: 2,
  maxLength: 3,
  seed: 1,
);

ArrowPath arrow(int id, List<GridPos> cells, GridPos dir) =>
    ArrowPath(id: id, cells: cells, direction: dir, colorIndex: id % 7);

void main() {
  group('level generation and solver', () {
    test('300 levels: 100 Easy, 100 Medium, 100 Hard', () {
      expect(kLevels.length, 300);
      for (var i = 0; i < 300; i++) {
        expect(kLevels[i].number, i + 1);
        expect(kLevels[i].difficulty, Difficulty.values[i ~/ 100]);
      }
      // v7: minimum 50 arrows in every level, all bands; the
      // board grew so tap targets stay usable.
      for (final level in kLevels) {
        expect(
          level.arrowCount,
          greaterThanOrEqualTo(50),
          reason: 'level ${level.number} must have 50+ arrows',
        );
      }
      expect(kLevels.first.arrowCount, 50);
      expect(kLevels.first.cols, 20);
      expect(kLevels.first.rows, 26);
      expect(kLevels[99].arrowCount, 54);
      expect(kLevels[100].arrowCount, 55);
      expect(kLevels[199].arrowCount, 59);
      expect(kLevels[200].arrowCount, 60);
      expect(kLevels[299].arrowCount, 64);
      expect(kLevels[299].cols, 22);
      expect(kLevels[299].rows, 28);
    });

    for (final level in kLevels) {
      test('level ${level.number} (${level.difficulty.name}) is clearable', () {
        final arrows = generateLevel(level);
        expect(arrows.length, level.arrowCount);
        // v10 denser board: tails grow into empty cells, so
        // average length is at least 7 cells and at least 75%
        // of the board is covered (v9 covered about 54%).
        final occupiedCells =
            arrows.fold<int>(0, (s, a) => s + a.cells.length);
        final avgLen = occupiedCells / arrows.length;
        expect(avgLen, greaterThanOrEqualTo(7.0), reason: 'level ${level.number} arrows too short');
        expect(
          occupiedCells / (level.cols * level.rows),
          greaterThanOrEqualTo(0.75),
          reason: 'level ${level.number} board too empty',
        );
        // No two arrows share a cell; every cell is on the board.
        final seen = <GridPos>{};
        for (final a in arrows) {
          expect(a.cells.length, greaterThanOrEqualTo(level.minLength));
          expect(a.cells.length, lessThanOrEqualTo(level.maxLength));
          for (final cell in a.cells) {
            expect(seen.add(cell), isTrue, reason: 'overlap at $cell');
            expect(cell.x, inInclusiveRange(0, level.cols - 1));
            expect(cell.y, inInclusiveRange(0, level.rows - 1));
          }
          // Every step of the path (including grown tails)
          // moves to a neighbouring cell.
          for (var i = 1; i < a.cells.length; i++) {
            final step = (a.cells[i].x - a.cells[i - 1].x).abs() +
                (a.cells[i].y - a.cells[i - 1].y).abs();
            expect(step, 1, reason: 'level ${level.number} arrow ${a.id}');
          }
          // Head direction matches the last step of the path.
          final step = GridPos(
            a.head.x - a.cells[a.cells.length - 2].x,
            a.head.y - a.cells[a.cells.length - 2].y,
          );
          expect(step, a.direction);
        }
        // Solver proves the level clearable...
        final order = solveLevel(level, arrows);
        expect(order, isNotNull);
        expect(order!.length, arrows.length);
        // ...and replaying that order through the real game wins
        // without losing a heart.
        final session = GameSession(level, arrows: arrows);
        for (final id in order) {
          expect(session.tapArrow(id), TapResult.cleared);
        }
        expect(session.status, GameStatus.won);
        expect(session.hearts, 3);
        expect(session.arrowsCleared, session.totalArrows);
        expect(session.progressPercent, 100);
        expect(session.stars, 3);
      });
    }

    test('generation is deterministic per level', () {
      final a = generateLevel(kLevels[20]);
      final b = generateLevel(kLevels[20]);
      expect(a.length, b.length);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].cells, b[i].cells);
        expect(a[i].direction, b[i].direction);
      }
    });
  });

  group('tap rules', () {
    // A points right but B sits on its exit ray; B points down, free.
    GameSession blockedSetup() => GameSession(
      spec(),
      arrows: [
        arrow(0, const [
          GridPos(0, 1),
          GridPos(1, 1),
          GridPos(2, 1),
        ], const GridPos(1, 0)),
        arrow(1, const [GridPos(4, 0), GridPos(4, 1)], const GridPos(0, 1)),
      ],
    );

    test('blocked tap stays and loses a heart', () {
      final session = blockedSetup();
      expect(session.tapArrow(0), TapResult.blocked);
      expect(session.hearts, 2);
      expect(session.remaining.length, 2);
      expect(session.arrowsCleared, 0);
      expect(session.progressPercent, 0);
      expect(session.status, GameStatus.playing);
    });

    test('clear tap removes the arrow', () {
      final session = blockedSetup();
      expect(session.tapArrow(1), TapResult.cleared);
      expect(session.remaining.length, 1);
      expect(session.arrowsCleared, 1);
      expect(session.totalArrows, 2);
      expect(session.progressPercent, 50);
      expect(session.streak, 1);
      // Now A's ray is free.
      expect(session.tapArrow(0), TapResult.cleared);
      expect(session.status, GameStatus.won);
      expect(session.stars, 3);
    });

    test('three blocked taps lose the game', () {
      final session = blockedSetup();
      session.tapArrow(0);
      session.tapArrow(0);
      expect(session.status, GameStatus.playing);
      expect(session.tapArrow(0), TapResult.blocked);
      expect(session.hearts, 0);
      expect(session.status, GameStatus.lost);
      expect(session.tapArrow(1), TapResult.ignored);
    });

    test('hint highlights a free arrow and runs out', () {
      final session = blockedSetup();
      expect(session.hintsLeft, 3);
      final hinted = session.useHint();
      expect(hinted, 1); // only B can clear
      expect(session.hintArrowId, 1);
      expect(session.hintsLeft, 2);
      session.tapArrow(1);
      expect(session.hintArrowId, isNull);
      session.useHint();
      session.useHint();
      expect(session.hintsLeft, 0);
      expect(session.useHint(), isNull);
    });

    test('streak builds, blocked resets, 5 earns crown +3', () {
      final arrows = [
        for (var r = 0; r < 6; r++)
          arrow(r, [
            GridPos(0, r),
            GridPos(1, r),
            GridPos(2, r),
          ], const GridPos(1, 0)),
      ];
      final session = GameSession(
        spec(cols: 6, rows: 6, arrows: 6),
        arrows: arrows,
      );
      for (var r = 0; r < 5; r++) {
        expect(session.tapArrow(r), TapResult.cleared);
      }
      expect(session.streak, 5);
      expect(session.crownBonus, 3);
      expect(session.progressPercent, 83);
      expect(session.tapArrow(5), TapResult.cleared);
      expect(session.status, GameStatus.won);
      expect(session.bestStreak, 6);

      final reset = blockedSetup();
      reset.tapArrow(1);
      expect(reset.streak, 1);
      // A is free now, so craft a fresh blocked case for the reset:
      final again = blockedSetup();
      again.tapArrow(0); // blocked from streak 0
      expect(again.streak, 0);
      again.tapArrow(1); // clear, streak 1
      expect(again.streak, 1);
    });

    test('stars drop with hearts lost; restart resets', () {
      final session = blockedSetup();
      session.tapArrow(0); // lose a heart
      session.tapArrow(1);
      session.tapArrow(0);
      expect(session.status, GameStatus.won);
      expect(session.stars, 2);

      session.reset();
      expect(session.hearts, 3);
      expect(session.remaining.length, 2);
      expect(session.streak, 0);
      expect(session.hintsLeft, 3);
      expect(session.status, GameStatus.playing);
    });
  });

  group('Hive persistence and settings', () {
    late Directory dir;
    late Box<dynamic> box;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('exit_rush_test');
      Hive.init(dir.path);
      box = await Hive.openBox<dynamic>('exit_rush_test');
    });

    tearDown(() async {
      await box.close();
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('winning unlocks the next level and keeps best stars', () async {
      final app = AppController(box);
      expect(app.unlockedLevel.value, 1);
      expect(app.isUnlocked(2), isFalse);
      expect(app.nextPlayLevel, 1);

      await app.recordWin(levelNumber: 1, earnedStars: 2);
      expect(app.unlockedLevel.value, 2);
      expect(app.stars[1], 2);
      expect(app.nextPlayLevel, 2);

      // A worse replay does not lower the stars.
      await app.recordWin(levelNumber: 1, earnedStars: 1);
      expect(app.stars[1], 2);

      // Reload from the same Hive box: everything persisted.
      final reloaded = AppController(box);
      expect(reloaded.unlockedLevel.value, 2);
      expect(reloaded.stars[1], 2);
      expect(reloaded.totalStars, 2);
    });

    test('settings persist and reset clears only progress', () async {
      final app = AppController(box);
      await app.setSound(false);
      await app.setVibration(false);
      await app.setBangla(true);
      await app.recordWin(levelNumber: 1, earnedStars: 3);

      final reloaded = AppController(box);
      expect(reloaded.sound.value, isFalse);
      expect(reloaded.vibration.value, isFalse);
      expect(reloaded.bangla.value, isTrue);
      expect(reloaded.strings.play, 'খেলো');
      expect(reloaded.strings.streakMessage(10), 'অসাধারণ! টানা 10টা!');

      await reloaded.resetProgress();
      expect(reloaded.unlockedLevel.value, 1);
      expect(reloaded.stars, isEmpty);
      expect(reloaded.bangla.value, isTrue);
    });
  });
}
