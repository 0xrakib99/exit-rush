import 'dart:io';

import 'package:exit_rush/app/app.dart';
import 'package:exit_rush/controllers/app_controller.dart';
import 'package:exit_rush/models/level_data.dart';
import 'package:exit_rush/services/sound_service.dart';
import 'package:exit_rush/widgets/maze_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

/// v4 regression sweep: EVERY button on EVERY screen is tapped in
/// the real navigation flow (no stub callbacks). The v3 bug was
/// end-screen buttons capturing the disposed GameScreen context,
/// so Retry/Home/Next/Replay did nothing on the phone while the
/// old tests, which pumped those screens with `() {}` callbacks,
/// stayed green.

late Directory _dir;
late Box<dynamic> _box;
late AppController _app;

Future<void> pumpApp(WidgetTester tester) async {
  await tester.runAsync(() async {
    _dir = await Directory.systemTemp.createTemp('exit_rush_nav');
    Hive.init(_dir.path);
    _box = await Hive.openBox<dynamic>('exit_rush_nav');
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
  await tester.pump(const Duration(milliseconds: 1500));
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump();
  expect(find.byKey(const ValueKey('home-play')), findsOneWidget);
}

/// Let real Hive IO flush, then pump a frame.
Future<void> flush(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump();
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump();
}

Future<void> openPlay(WidgetTester tester) async {
  await tapKey(tester, 'home-play');
  expect(find.text('LEVEL'), findsOneWidget);
  expect(find.byType(ArrowBoard), findsOneWidget);
}

Future<void> tapCell(WidgetTester tester, GridPos cell) async {
  final spec = kLevels.first;
  final rect = tester.getRect(find.byType(ArrowBoard));
  await tester.tapAt(
    rect.topLeft +
        Offset(
          (cell.x + 0.5) * rect.width / spec.cols,
          (cell.y + 0.5) * rect.height / spec.rows,
        ),
  );
  await tester.pump();
}

/// Lose all 3 hearts on a blocked arrow -> Game Over screen.
Future<void> die(WidgetTester tester) async {
  final arrows = generateLevel(kLevels.first);
  final blocked = arrows.firstWhere((a) => !isClear(kLevels.first, a, arrows));
  for (var i = 0; i < 3; i++) {
    await tapCell(tester, blocked.head);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
  }
  expect(find.text('Game Over!'), findsOneWidget);
}

/// Clear level 1 with the solver -> Level Complete screen.
Future<void> winLevel1(WidgetTester tester) async {
  final remaining = generateLevel(kLevels.first).toList();
  while (remaining.isNotEmpty) {
    final free = remaining.firstWhere(
      (a) => isClear(kLevels.first, a, remaining),
    );
    await tapCell(tester, free.head);
    remaining.remove(free);
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pump();
  }
  // recordWin writes to Hive (real IO) before navigating.
  for (var i = 0; i < 10; i++) {
    if (find.text('Level Complete!').evaluate().isNotEmpty) break;
    await flush(tester);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
  }
  expect(find.text('Level Complete!'), findsOneWidget);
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

  testWidgets('home: settings gear top-right only, every button navigates', (
    tester,
  ) async {
    await pumpApp(tester);

    // No arrow icon above the EXIT RUSH title on Home (v7).
    expect(find.text('EXIT RUSH'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsNothing);

    // Exactly one settings entry, at the top-right corner.
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    final gear = tester.getRect(find.byKey(const ValueKey('home-settings')));
    expect(
      gear.center.dx,
      greaterThan(300),
      reason: 'settings gear must be right side',
    );
    expect(gear.center.dy, lessThan(80), reason: 'settings gear must be top');

    // Play -> game, back chevron -> home.
    await openPlay(tester);
    // Board uses nearly the full screen width (360 - 16 padding).
    expect(
      tester.getRect(find.byType(ArrowBoard)).width,
      greaterThanOrEqualTo(330),
    );
    await tapKey(tester, 'game-back');
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);

    // Levels -> filter chips, level tile -> game, back, back.
    await tapKey(tester, 'home-levels');
    expect(find.text('Level 1'), findsOneWidget);
    await tapText(tester, 'Medium');
    expect(find.text('Level 101'), findsNothing); // locked tiles hide number
    expect(find.text('Locked'), findsWidgets);
    await tapText(tester, 'Hard');
    expect(find.text('Locked'), findsWidgets);
    await tapText(tester, 'Easy');
    expect(find.text('Level 1'), findsOneWidget);
    await tapText(tester, 'Level 1');
    expect(find.text('LEVEL'), findsOneWidget);
    await tapKey(tester, 'game-back');
    expect(find.text('Level 1'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);

    // How to Play -> back.
    await tapKey(tester, 'home-how-to-play');
    expect(find.textContaining('Tap an arrow'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);

    // Settings gear -> switches, language, reset dialog, back.
    _app.unlockedLevel.value = 5;
    await tapKey(tester, 'home-settings');
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sound effects'), findsWidgets);
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(_app.sound.value, isFalse);
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(_app.sound.value, isTrue);
    await tester.tap(find.byType(Switch).at(1));
    await tester.pump();
    expect(_app.vibration.value, isFalse);
    await flush(tester);

    await tapText(tester, 'বাংলা');
    await flush(tester);
    expect(_app.bangla.value, isTrue);
    expect(find.text('সেটিংস'), findsOneWidget);
    await tapText(tester, 'English');
    await flush(tester);
    expect(_app.bangla.value, isFalse);

    // Reset: cancel keeps progress, confirm clears it.
    await tapText(tester, 'Reset Progress');
    expect(find.text('Reset progress?'), findsOneWidget);
    await tapText(tester, 'Cancel');
    expect(_app.unlockedLevel.value, 5);
    await tapText(tester, 'Reset Progress');
    await tapText(tester, 'Reset');
    await flush(tester);
    expect(_app.unlockedLevel.value, 1);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game: hint, restart, pause resume/restart/home all work', (
    tester,
  ) async {
    await pumpApp(tester);
    await openPlay(tester);

    await tapKey(tester, 'game-hint');
    expect(find.textContaining('Hint • 2'), findsOneWidget);

    // Blocked tap loses a heart; restart restores hearts and hints.
    final arrows = generateLevel(kLevels.first);
    final blocked = arrows.firstWhere(
      (a) => !isClear(kLevels.first, a, arrows),
    );
    await tapCell(tester, blocked.head);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    await tapKey(tester, 'game-restart');
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(find.textContaining('Hint • 3'), findsOneWidget);

    // Pause -> Resume returns to the same game.
    await tapKey(tester, 'game-pause');
    expect(find.text('Paused'), findsOneWidget);
    await tapKey(tester, 'pause-resume');
    expect(find.text('LEVEL'), findsOneWidget);

    // Pause -> Restart resets hearts.
    await tapCell(tester, blocked.head);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    await tapKey(tester, 'game-pause');
    await tapKey(tester, 'pause-restart');
    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));

    // Pause -> Home.
    await tapKey(tester, 'game-pause');
    await tapKey(tester, 'pause-home');
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game over: Retry restarts, Home returns, Play works again', (
    tester,
  ) async {
    await pumpApp(tester);
    await openPlay(tester);
    await die(tester);

    // THE v3 bug: this tap did nothing.
    await tapKey(tester, 'gameover-retry');
    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(find.textContaining('Clear arrows • 0/50'), findsOneWidget);

    await die(tester);
    await tapKey(tester, 'gameover-home');
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);

    // Play again after returning home (Rakib's reported sequence).
    await openPlay(tester);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('complete: Next opens level 2', (tester) async {
    await pumpApp(tester);
    await openPlay(tester);
    await winLevel1(tester);
    expect(find.text('Arrows: 50/50'), findsOneWidget);

    await tapKey(tester, 'complete-next');
    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('Clear arrows • 0/50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('complete: Replay restarts, then Home returns', (tester) async {
    await pumpApp(tester);
    await openPlay(tester);
    await winLevel1(tester);

    await tapKey(tester, 'complete-replay');
    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.textContaining('Clear arrows • 0/50'), findsOneWidget);

    await winLevel1(tester);
    await tapKey(tester, 'complete-home');
    expect(find.byKey(const ValueKey('home-play')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
