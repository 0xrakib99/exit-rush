import 'dart:io';

import 'package:exit_rush/app/app.dart';
import 'package:exit_rush/controllers/app_controller.dart';
import 'package:exit_rush/models/level_data.dart';
import 'package:exit_rush/screens/end_screens.dart';
import 'package:exit_rush/services/sound_service.dart';
import 'package:exit_rush/widgets/maze_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

late Directory _dir;
late Box<dynamic> _box;
late AppController _app;
late SoundService _sound;

Future<void> _initHive(Map<String, Object> values) async {
  _dir = await Directory.systemTemp.createTemp('exit_rush_widget');
  Hive.init(_dir.path);
  _box = await Hive.openBox<dynamic>('exit_rush_widget');
  for (final entry in values.entries) {
    await _box.put(entry.key, entry.value);
  }
  _app = AppController(_box);
  _sound = SoundService(enabled: () => false);
}

/// Pump the full app and wait out the splash into Home.
Future<void> pumpApp(
  WidgetTester tester, {
  Map<String, Object> values = const {},
  Size size = const Size(360, 740),
}) async {
  // Hive does real file IO, which must run outside the fake-async zone.
  await tester.runAsync(() => _initHive(values));
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ExitRushApp(app: _app, sound: _sound));
  await tester.pump();
  // Splash shows first, then Home after its timer.
  expect(find.text('EXIT RUSH'), findsOneWidget);
  await tester.pump(const Duration(milliseconds: 1500));
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump();
}

Future<void> _closeHive() async {
  try {
    await _box.close().timeout(const Duration(seconds: 3));
  } catch (_) {
    // A Hive write started in the fake-async zone may never flush;
    // the temp directory cleanup below is best effort.
  }
  try {
    await Hive.close().timeout(const Duration(seconds: 3));
  } catch (_) {}
  try {
    await _dir.delete(recursive: true);
  } catch (_) {}
}

void main() {
  tearDown(() async {
    await _closeHive();
  });

  testWidgets('splash leads to home with all buttons and version',
      (tester) async {
    await pumpApp(tester);
    expect(find.text('EXIT RUSH'), findsOneWidget);
    expect(find.textContaining('Play •'), findsOneWidget);
    expect(find.textContaining('Easy'), findsOneWidget);
    expect(find.text('Levels'), findsOneWidget);
    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.textContaining('v1.0.0+3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home in Bangla on a narrow short screen has no overflow',
      (tester) async {
    await pumpApp(tester, values: {'bangla': true}, size: const Size(320, 560));
    expect(find.text('EXIT RUSH'), findsOneWidget);
    expect(find.textContaining('খেলো'), findsOneWidget);
    expect(find.textContaining('সহজ'), findsOneWidget);
    expect(find.text('লেভেল'), findsOneWidget);
    expect(find.text('কীভাবে খেলবে'), findsOneWidget);
    expect(find.text('সেটিংস'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('levels screen filters difficulty, settings switch language',
      (tester) async {
    await pumpApp(tester, size: const Size(320, 640));

    await tester.tap(find.text('Levels'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Locked'), findsWidgets);

    await tester.tap(find.text('Hard'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Level 1'), findsNothing);
    expect(find.text('Locked'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);
    expect(find.textContaining('v1.0.0+3'), findsOneWidget);

    await tester.tap(find.text('বাংলা'));
    await tester.pump();
    // Let the Hive write flush: alternate real IO and fake-zone pumps.
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump();
    }
    expect(_app.bangla.value, isTrue);
    expect(find.text('সেটিংস'), findsOneWidget);
    expect(find.text('শব্দ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('how to play lists the arrow rules', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('How to Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.textContaining('Tap any neon arrow'), findsOneWidget);
    expect(find.textContaining('lose a heart'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('36 levels'),
      120,
    );
    await tester.pump();
    expect(find.textContaining('36 levels'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  Future<void> openLevel1(WidgetTester tester) async {
    await tester.ensureVisible(find.textContaining('Play •'));
    await tester.pump();
    await tester.tap(find.textContaining('Play •'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> tapBoardCell(WidgetTester tester, GridPos cell) async {
    final spec = kLevels.first;
    final rect = tester.getRect(find.byType(ArrowBoard));
    final cellW = rect.width / spec.cols;
    final cellH = rect.height / spec.rows;
    await tester.tapAt(
      rect.topLeft + Offset((cell.x + 0.5) * cellW, (cell.y + 0.5) * cellH),
    );
    await tester.pump();
  }

  testWidgets('gameplay: reference header, clear tap pops a balloon',
      (tester) async {
    await pumpApp(tester);
    await openLevel1(tester);

    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(find.text('0%'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department), findsOneWidget);
    expect(find.text('Tap a free arrow!'), findsOneWidget);
    expect(find.textContaining('POP BALLOONS • 0/12 (+3'), findsOneWidget);
    expect(find.byIcon(Icons.workspace_premium), findsOneWidget);
    expect(find.textContaining('Hint • 3'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap an arrow the solver says is free: balloon pops, progress up.
    final arrows = generateLevel(kLevels.first);
    final free = arrows.firstWhere((a) => isClear(kLevels.first, a, arrows));
    await tapBoardCell(tester, free.head);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.textContaining('POP BALLOONS • 1/12'), findsOneWidget);
    expect(find.text('8%'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('gameplay: blocked tap loses a heart, hint highlights',
      (tester) async {
    await pumpApp(tester);
    await openLevel1(tester);

    final arrows = generateLevel(kLevels.first);
    final blocked =
        arrows.firstWhere((a) => !isClear(kLevels.first, a, arrows));
    await tapBoardCell(tester, blocked.head);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.textContaining('Blocked!'), findsOneWidget);
    expect(find.textContaining('POP BALLOONS • 0/12'), findsOneWidget);

    await tester.tap(find.textContaining('Hint • 3'));
    await tester.pump();
    expect(find.textContaining('Hint • 2'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('gameplay in Bangla on narrow screen has no overflow',
      (tester) async {
    await pumpApp(tester, values: {'bangla': true}, size: const Size(320, 640));
    await tester.ensureVisible(find.textContaining('খেলো'));
    await tester.pump();
    await tester.tap(find.textContaining('খেলো'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('লেভেল'), findsWidgets);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(find.text('0%'), findsOneWidget);
    expect(find.textContaining('বেলুন ফাটাও • 0/12 (+3'), findsOneWidget);
    expect(find.textContaining('ইঙ্গিত • 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('pause, complete and game over screens pump', (tester) async {
    await tester.runAsync(() => _initHive({}));
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: PauseScreen(app: _app)),
    );
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        home: CompleteScreen(
          app: _app,
          levelNumber: 1,
          stars: 3,
          balloonsPopped: 12,
          totalBalloons: 12,
          crownBonus: 3,
          finishedAll: false,
          onNext: () {},
          onReplay: () {},
          onHome: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Level Complete!'), findsOneWidget);
    expect(find.text('Balloons: 12/12'), findsOneWidget);
    expect(find.text('Crown bonus: +3'), findsOneWidget);
    expect(find.text('Next Level'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        home: GameOverScreen(
          app: _app,
          levelNumber: 1,
          balloonsPopped: 5,
          totalBalloons: 12,
          onRetry: () {},
          onHome: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Game Over!'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
