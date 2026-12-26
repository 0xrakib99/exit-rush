import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../core/time_format.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/app_ui.dart';
import 'game_screen.dart';

/// Pause, level-complete and game-over screens.

Widget _panel({required Widget child}) {
  return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kAccent, width: 1),
          ),
          child: child,
        ),
      ),
    ),
  );
}

Widget _mascotRow() {
  return const Icon(Icons.arrow_forward, color: kAccent, size: 36);
}

/// Navigate to a fresh attempt of [levelNumber] from the end
/// screen's OWN live context. (v4 fix: the old onRetry/onNext/
/// onHome callbacks captured the GameScreen context, which is
/// disposed by pushReplacement, so every end-screen button threw
/// on a deactivated ancestor and did nothing on the phone.)
void _openLevel(
  BuildContext context, {
  required AppController app,
  required SoundService sound,
  required int levelNumber,
}) {
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) =>
          GameScreen(app: app, sound: sound, levelNumber: levelNumber),
    ),
  );
}

void _goHome(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class PauseScreen extends StatelessWidget {
  const PauseScreen({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Obx(() {
          final s = app.strings;
          app.bangla.value;
          return _panel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _mascotRow(),
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    s.paused,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  key: const ValueKey('pause-resume'),
                  label: s.resume,
                  icon: Icons.play_arrow,
                  filled: true,
                  onPressed: () => Navigator.of(context).pop('resume'),
                ),
                const SizedBox(height: 12),
                AppButton(
                  key: const ValueKey('pause-restart'),
                  label: s.restart,
                  icon: Icons.refresh,
                  color: const Color(0xFF6FA287),
                  onPressed: () => Navigator.of(context).pop('restart'),
                ),
                const SizedBox(height: 12),
                AppButton(
                  key: const ValueKey('pause-home'),
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFD9B45B),
                  onPressed: () => Navigator.of(context).pop('home'),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class CompleteScreen extends StatelessWidget {
  const CompleteScreen({
    super.key,
    required this.app,
    required this.levelNumber,
    required this.stars,
    required this.arrowsCleared,
    required this.totalArrows,
    required this.crownBonus,
    required this.finishedAll,
    required this.completionTimeMs,
    required this.bestTimeMs,
    required this.isNewBest,
    required this.sound,
  });

  final AppController app;
  final SoundService sound;
  final int levelNumber;
  final int stars;
  final int arrowsCleared;
  final int totalArrows;
  final int crownBonus;
  final bool finishedAll;
  final int completionTimeMs;
  final int? bestTimeMs;
  final bool isNewBest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Obx(() {
          final s = app.strings;
          app.bangla.value;
          return _panel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _mascotRow(),
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    s.levelComplete,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${s.level} $levelNumber',
                  style: const TextStyle(
                    color: Color(0xFFA8ADB3),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        Icons.star,
                        size: 44,
                        color: i < stars
                            ? const Color(0xFFD9B45B)
                            : const Color(0xFF343B40),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${s.arrows}: $arrowsCleared/$totalArrows',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: kAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${s.time}: ${formatElapsedMs(completionTimeMs)}',
                        key: const ValueKey('complete-time'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (bestTimeMs != null) ...[
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${s.bestTime}: ${formatElapsedMs(bestTimeMs!)}',
                      key: const ValueKey('complete-best-time'),
                      style: const TextStyle(
                        color: Color(0xFFA8ADB3),
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
                if (isNewBest) ...[
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      s.newBestTime,
                      key: const ValueKey('complete-new-best'),
                      style: const TextStyle(
                        color: Color(0xFFD9B45B),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                if (crownBonus > 0) ...[
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.workspace_premium,
                          color: Color(0xFFD9B45B),
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${s.crownBonus}: +$crownBonus',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (finishedAll) ...[
                  const SizedBox(height: 12),
                  Text(
                    s.allLevelsDone,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: kAccent,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (levelNumber < kLevels.length) ...[
                  AppButton(
                    key: const ValueKey('complete-next'),
                    label: s.next,
                    icon: Icons.arrow_forward,
                    filled: true,
                    onPressed: () => _openLevel(
                      context,
                      app: app,
                      sound: sound,
                      levelNumber: levelNumber + 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppButton(
                  key: const ValueKey('complete-replay'),
                  label: s.replay,
                  icon: Icons.refresh,
                  color: const Color(0xFF6FA287),
                  onPressed: () => _openLevel(
                    context,
                    app: app,
                    sound: sound,
                    levelNumber: levelNumber,
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  key: const ValueKey('complete-home'),
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFD9B45B),
                  onPressed: () => _goHome(context),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({
    super.key,
    required this.app,
    required this.levelNumber,
    required this.arrowsCleared,
    required this.totalArrows,
    required this.elapsedTimeMs,
    required this.sound,
  });

  final AppController app;
  final SoundService sound;
  final int levelNumber;
  final int arrowsCleared;
  final int totalArrows;
  final int elapsedTimeMs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Obx(() {
          final s = app.strings;
          app.bangla.value;
          return _panel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _mascotRow(),
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    s.gameOver,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: kHeartRed,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.gameOverBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFA8ADB3),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      const Icon(
                        Icons.favorite_border,
                        size: 26,
                        color: Color(0xFF6B7178),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${s.level} $levelNumber • ${s.arrows}: '
                    '$arrowsCleared/$totalArrows • ${s.time}: '
                    '${formatElapsedMs(elapsedTimeMs)}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  key: const ValueKey('gameover-retry'),
                  label: s.retry,
                  icon: Icons.refresh,
                  filled: true,
                  onPressed: () => _openLevel(
                    context,
                    app: app,
                    sound: sound,
                    levelNumber: levelNumber,
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  key: const ValueKey('gameover-home'),
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFD9B45B),
                  onPressed: () => _goHome(context),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
