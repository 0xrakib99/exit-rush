import 'dart:io';

import 'package:exit_rush/controllers/app_controller.dart';
import 'package:exit_rush/controllers/level_timer.dart';
import 'package:exit_rush/core/time_format.dart';
import 'package:exit_rush/screens/end_screens.dart';
import 'package:exit_rush/screens/game_screen.dart';
import 'package:exit_rush/services/sound_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  group('time format mm:ss', () {
    test('formats zero, seconds, minutes and past an hour', () {
      expect(formatElapsed(Duration.zero), '00:00');
      expect(formatElapsed(const Duration(seconds: 9)), '00:09');
      expect(formatElapsed(const Duration(seconds: 65)), '01:05');
      expect(formatElapsed(const Duration(seconds: 600)), '10:00');
      expect(formatElapsed(const Duration(seconds: 3661)), '61:01');
      expect(formatElapsedMs(75400), '01:15');
      expect(formatElapsed(const Duration(seconds: -5)), '00:00');
    });
  });

  group('LevelTimer pause/resume/restart/stop', () {
    test('paused and background time never counts', () {
      var now = 100000;
      final timer = LevelTimer(nowMs: () => now)..start();

      now += 30000; // 30s of play
      expect(timer.elapsed, const Duration(seconds: 30));

      timer.pause(); // pause screen / app backgrounded
      now += 10 * 60 * 1000; // 10 minutes away
      expect(timer.elapsed, const Duration(seconds: 30));
      expect(timer.isRunning, isFalse);

      timer.resume();
      now += 15000;
      expect(timer.elapsed, const Duration(seconds: 45));

      // Double pause / double resume are harmless.
      timer.pause();
      timer.pause();
      now += 5000;
      timer.resume();
      timer.resume();
      now += 5000;
      expect(timer.elapsed, const Duration(seconds: 50));
    });

    test('restart resets to zero and runs; stop is final', () {
      var now = 0;
      final timer = LevelTimer(nowMs: () => now)..start();
      now += 90000;
      expect(timer.elapsed, const Duration(seconds: 90));

      timer.reset(); // restart button
      expect(timer.elapsed, Duration.zero);
      expect(timer.isRunning, isTrue);
      now += 12000;
      expect(timer.elapsed, const Duration(seconds: 12));

      final finalTime = timer.stop(); // win / game over
      expect(finalTime, const Duration(seconds: 12));
      now += 60000;
      timer.resume(); // must not restart a finished timer
      now += 60000;
      expect(timer.elapsed, const Duration(seconds: 12));
      expect(timer.isFinished, isTrue);
    });
  });

  group('best time persistence', () {
    late Directory dir;
    late Box<dynamic> box;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('exit_rush_timer');
      Hive.init(dir.path);
      box = await Hive.openBox<dynamic>('exit_rush_timer');
    });

    tearDown(() async {
      await box.close();
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('best time saves, only improves, persists, resets', () async {
      final app = AppController(box);
      expect(app.bestTimeMs(1), isNull);

      final first = await app.recordWin(
        levelNumber: 1,
        earnedStars: 3,
        elapsedMs: 90000,
      );
      expect(first.isNewBest, isTrue);
      expect(first.bestTimeMs, 90000);
      expect(app.bestTimeMs(1), 90000);

      // Slower replay: best stays, no new-best flag.
      final slower = await app.recordWin(
        levelNumber: 1,
        earnedStars: 3,
        elapsedMs: 120000,
      );
      expect(slower.isNewBest, isFalse);
      expect(slower.bestTimeMs, 90000);
      expect(app.bestTimeMs(1), 90000);

      // Faster replay: new best.
      final faster = await app.recordWin(
        levelNumber: 1,
        earnedStars: 2,
        elapsedMs: 80000,
      );
      expect(faster.isNewBest, isTrue);
      expect(app.bestTimeMs(1), 80000);

      // Another level has its own best time.
      await app.recordWin(levelNumber: 2, earnedStars: 3, elapsedMs: 45000);
      expect(app.bestTimeMs(2), 45000);
      expect(app.bestTimeMs(1), 80000);

      // Reload from the same Hive box: best times persisted.
      final reloaded = AppController(box);
      expect(reloaded.bestTimeMs(1), 80000);
      expect(reloaded.bestTimeMs(2), 45000);

      // Reset progress clears best times too.
      await reloaded.resetProgress();
      expect(reloaded.bestTimeMs(1), isNull);
      expect(AppController(box).bestTimesMs, isEmpty);
    });
  });

  group('timer UI', () {
    late Directory dir;
    late Box<dynamic> box;
    late AppController app;
    late SoundService sound;

    Future<void> initHive(WidgetTester tester) async {
      await tester.runAsync(() async {
        dir = await Directory.systemTemp.createTemp('exit_rush_timer_ui');
        Hive.init(dir.path);
        box = await Hive.openBox<dynamic>('exit_rush_timer_ui');
        app = AppController(box);
        sound = SoundService(enabled: () => false);
      });
    }

    tearDown(() async {
      try {
        await box.close().timeout(const Duration(seconds: 3));
      } catch (_) {}
      try {
        await Hive.close().timeout(const Duration(seconds: 3));
      } catch (_) {}
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
    });

    testWidgets('game screen shows live mm:ss timer in HUD', (tester) async {
      await initHive(tester);
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: GameScreen(app: app, sound: sound, levelNumber: 1),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('game-timer')), findsOneWidget);
      expect(find.text('00:00'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Restart keeps the timer at 00:00 and the screen intact.
      await tester.tap(find.byKey(const ValueKey('game-restart')));
      await tester.pump();
      expect(find.text('00:00'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('complete screen shows time, best and new-best', (
      tester,
    ) async {
      await initHive(tester);
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: CompleteScreen(
            app: app,
            sound: sound,
            levelNumber: 1,
            stars: 3,
            arrowsCleared: 25,
            totalArrows: 25,
            crownBonus: 0,
            finishedAll: false,
            completionTimeMs: 125000,
            bestTimeMs: 125000,
            isNewBest: true,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Time: 02:05'), findsOneWidget);
      expect(find.text('Best time: 02:05'), findsOneWidget);
      expect(find.text('New best time!'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Not a new best: no badge, best still shown.
      await tester.pumpWidget(
        MaterialApp(
          home: CompleteScreen(
            app: app,
            sound: sound,
            levelNumber: 1,
            stars: 2,
            arrowsCleared: 25,
            totalArrows: 25,
            crownBonus: 0,
            finishedAll: false,
            completionTimeMs: 150000,
            bestTimeMs: 125000,
            isNewBest: false,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Time: 02:30'), findsOneWidget);
      expect(find.text('Best time: 02:05'), findsOneWidget);
      expect(find.text('New best time!'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
