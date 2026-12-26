import 'dart:io';

import 'package:exit_rush/app/app.dart';
import 'package:exit_rush/controllers/app_controller.dart';
import 'package:exit_rush/services/sound_service.dart';
import 'package:exit_rush/widgets/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

late Directory _dir;
late Box<dynamic> _box;
late AppController _app;

Future<void> _pump(WidgetTester tester, Map<String, Object> values) async {
  await tester.runAsync(() async {
    _dir = await Directory.systemTemp.createTemp('exit_rush_settings');
    Hive.init(_dir.path);
    _box = await Hive.openBox<dynamic>('exit_rush_settings');
    for (final e in values.entries) {
      await _box.put(e.key, e.value);
    }
    _app = AppController(_box);
  });
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ExitRushApp(
      app: _app,
      sound: SoundService(enabled: () => false),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1500));
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump();
}

Future<void> _flush(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();
  }
}

void main() {
  tearDown(() async {
    try {
      await _box.close().timeout(const Duration(seconds: 3));
    } catch (_) {}
    try {
      await Hive.close().timeout(const Duration(seconds: 3));
    } catch (_) {}
    try {
      await _dir.delete(recursive: true);
    } catch (_) {}
  });

  test('all settings persist and reset keeps settings', () async {
    _dir = await Directory.systemTemp.createTemp('exit_rush_settings_unit');
    Hive.init(_dir.path);
    _box = await Hive.openBox<dynamic>('exit_rush_settings_unit');
    final app = AppController(_box);
    expect(app.darkTheme.value, isTrue);
    await app.setDarkTheme(false);
    await app.setSoundVolume(0.4);
    await app.setShowTimer(false);
    await app.setConfirmRestart(true);
    await app.recordWin(levelNumber: 1, earnedStars: 3, elapsedMs: 5000);
    expect(app.completedLevels, 1);

    final reloaded = AppController(_box);
    expect(reloaded.darkTheme.value, isFalse);
    expect(reloaded.soundVolume.value, closeTo(0.4, 0.001));
    expect(reloaded.showTimer.value, isFalse);
    expect(reloaded.confirmRestart.value, isTrue);

    await reloaded.resetProgress();
    expect(reloaded.completedLevels, 0);
    expect(reloaded.darkTheme.value, isFalse);
    expect(reloaded.confirmRestart.value, isTrue);
  });

  testWidgets('settings: light theme applies everywhere and back works', (
    tester,
  ) async {
    await _pump(tester, const {});
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Gameplay'), findsOneWidget);
    expect(find.text('Show timer'), findsOneWidget);
    expect(find.text('Confirm before restart'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('theme-light')));
    await tester.pump();
    await _flush(tester);
    expect(_app.darkTheme.value, isFalse);
    final ctx = tester.element(find.text('Settings'));
    expect(Theme.of(ctx).brightness, Brightness.light);
    expect(paletteOf(ctx).background, AppPalette.light.background);
    expect(tester.takeException(), isNull);

    // Navigation survives the theme change: back to Home, open a level.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('EXIT RUSH'), findsOneWidget);
    await tester.tap(find.textContaining('Play •'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('LEVEL'), findsOneWidget);
    final gameCtx = tester.element(find.text('LEVEL'));
    expect(Theme.of(gameCtx).brightness, Brightness.light);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light theme preset and hidden timer', (tester) async {
    await _pump(tester, const {'dark_theme': false, 'show_timer': false});
    final homeCtx = tester.element(find.text('EXIT RUSH'));
    expect(Theme.of(homeCtx).brightness, Brightness.light);
    await tester.tap(find.textContaining('Play •'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.text('00:00'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirm restart asks before restarting', (tester) async {
    await _pump(tester, const {'confirm_restart': true});
    await tester.tap(find.textContaining('Play •'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.byKey(const ValueKey('game-restart')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Restart this level?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Restart this level?'), findsNothing);
    expect(find.text('LEVEL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game: stars top, settings right, zoom slider bottom', (
    tester,
  ) async {
    await _pump(tester, const {});
    await tester.tap(find.textContaining('Play •'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('game-star-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('game-star-2')), findsOneWidget);
    final gear = tester.getRect(find.byKey(const ValueKey('game-settings')));
    expect(gear.center.dx, greaterThan(300), reason: 'settings top-right');
    expect(gear.center.dy, lessThan(90), reason: 'settings top');

    // Zoom slider + buttons work.
    await tester.ensureVisible(find.byKey(const ValueKey('board-zoom')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('board-zoom-in')));
    await tester.pump();
    final slider = tester.widget<Slider>(
      find.byKey(const ValueKey('board-zoom')),
    );
    expect(slider.value, greaterThan(1));
    await tester.tap(find.byKey(const ValueKey('board-zoom-reset')));
    await tester.pump();
    final reset = tester.widget<Slider>(
      find.byKey(const ValueKey('board-zoom')),
    );
    expect(reset.value, 1);

    // Settings gear opens Settings and back returns to the game.
    await tester.ensureVisible(find.byKey(const ValueKey('game-settings')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('game-settings')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('LEVEL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('coins on win and daily reward cycle persist', () async {
    _dir = await Directory.systemTemp.createTemp('exit_rush_coins');
    Hive.init(_dir.path);
    _box = await Hive.openBox<dynamic>('exit_rush_coins');
    final app = AppController(_box);
    final win = await app.recordWin(
      levelNumber: 1,
      earnedStars: 3,
      crownBonus: 3,
    );
    // Easy base 20 + 3 stars*10 + crown 3*5 = 65.
    expect(win.coinsEarned, 65);
    expect(win.coinBalance, 65);
    final replay = await app.recordWin(levelNumber: 1, earnedStars: 3);
    expect(replay.coinsEarned, 13); // replay pays a quarter, rounded up

    final day1 = DateTime(2026, 12, 26);
    expect(app.dailyRewardAvailable(now: day1), isTrue);
    expect(await app.claimDailyReward(now: day1), 50);
    expect(await app.claimDailyReward(now: day1), 0);
    final day2 = DateTime(2026, 12, 27);
    expect(app.nextDailyRewardDay(now: day2), 2);
    expect(await app.claimDailyReward(now: day2), 60);
    // Skipping a day restarts the cycle.
    final day4 = DateTime(2026, 12, 29);
    expect(app.nextDailyRewardDay(now: day4), 1);

    final reloaded = AppController(_box);
    expect(reloaded.coins.value, 65 + 13 + 50 + 60);
    expect(reloaded.dailyRewardAvailable(now: day2), isFalse);
  });

  testWidgets('home daily reward claim adds coins', (tester) async {
    await _pump(tester, const {});
    expect(find.text('0'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('home-daily')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('home-daily')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Day 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('daily-claim')));
    await tester.pump();
    await _flush(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('50 coins added'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(_app.coins.value, 50);
    expect(find.text('50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
