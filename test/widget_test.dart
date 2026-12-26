import 'package:exit_rush/app/app.dart';
import 'package:exit_rush/controllers/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppController> pumpApp(
  WidgetTester tester, {
  Map<String, Object> values = const {},
  Size size = const Size(360, 740),
}) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final controller = AppController(prefs);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ExitRushApp(controller: controller));
  await tester.pump();
  return controller;
}

void main() {
  testWidgets('home shows branding, all buttons and version (English)', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('EXIT RUSH'), findsOneWidget);
    expect(find.textContaining('Play •'), findsOneWidget);
    expect(find.text('Levels'), findsOneWidget);
    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.textContaining('v1.0.0+1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home in Bangla on a narrow short screen has no overflow', (
    tester,
  ) async {
    await pumpApp(tester, values: {'bangla': true}, size: const Size(320, 560));
    expect(find.text('EXIT RUSH'), findsOneWidget);
    expect(find.textContaining('খেলো'), findsOneWidget);
    expect(find.text('লেভেল'), findsOneWidget);
    expect(find.text('কীভাবে খেলবে'), findsOneWidget);
    expect(find.text('সেটিংস'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('levels screen shows locks, then settings switches language', (
    tester,
  ) async {
    final controller = await pumpApp(tester, size: const Size(320, 640));

    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Locked'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();
    expect(controller.bangla, isTrue);
    expect(find.text('সেটিংস'), findsOneWidget);
    expect(find.text('শব্দ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('how to play lists the rules', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('How to Play'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Swipe'), findsOneWidget);
    expect(find.textContaining('golden key'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('playing level 1: D-pad moves the player and pause works', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.textContaining('Play •'));
    await tester.pump();
    await tester.tap(find.textContaining('Play •'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.byIcon(Icons.directions_run), findsOneWidget);
    expect(find.byIcon(Icons.meeting_room), findsOneWidget);

    // Move right with the D-pad; moves counter becomes 1.
    await tester.ensureVisible(find.byIcon(Icons.keyboard_arrow_right));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.keyboard_arrow_right));
    await tester.pump();
    expect(find.text('1'), findsWidgets);

    // Pause dialog opens and resumes.
    await tester.ensureVisible(find.byIcon(Icons.pause));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Resume'), findsNothing);
    expect(tester.takeException(), isNull);

    // Dispose the screen so its timers are cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
