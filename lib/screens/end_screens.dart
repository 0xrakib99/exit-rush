import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/balloon_cat.dart';
import '../widgets/neon_button.dart';
import 'game_screen.dart';

/// Pause, level-complete and game-over screens, in the same dark
/// teal neon style with the cat mascot.

Widget _panel({required Widget child}) {
  return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: BoxDecoration(
            color: kPillFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kMint, width: 1.6),
            boxShadow: const [
              BoxShadow(color: Color(0x442EE6A8), blurRadius: 28),
            ],
          ),
          child: child,
        ),
      ),
    ),
  );
}

Widget _mascotRow() {
  return const CatWidget(size: 88);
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
      body: NeonBackground(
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
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                NeonButton(
                  key: const ValueKey('pause-resume'),
                  label: s.resume,
                  icon: Icons.play_arrow,
                  filled: true,
                  onPressed: () => Navigator.of(context).pop('resume'),
                ),
                const SizedBox(height: 12),
                NeonButton(
                  key: const ValueKey('pause-restart'),
                  label: s.restart,
                  icon: Icons.refresh,
                  color: const Color(0xFF22D3EE),
                  onPressed: () => Navigator.of(context).pop('restart'),
                ),
                const SizedBox(height: 12),
                NeonButton(
                  key: const ValueKey('pause-home'),
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFFFD93B),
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
    required this.balloonsPopped,
    required this.totalBalloons,
    required this.crownBonus,
    required this.finishedAll,
    required this.sound,
  });

  final AppController app;
  final SoundService sound;
  final int levelNumber;
  final int stars;
  final int balloonsPopped;
  final int totalBalloons;
  final int crownBonus;
  final bool finishedAll;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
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
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${s.level} $levelNumber',
                  style: const TextStyle(
                    color: Color(0xFFA7CFC2),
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
                            ? const Color(0xFFFFCA28)
                            : const Color(0xFF33524A),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${s.balloons}: $balloonsPopped/$totalBalloons',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                if (crownBonus > 0) ...[
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.workspace_premium,
                          color: Color(0xFFFFD93B),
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
                      color: kMint,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (levelNumber < kLevels.length) ...[
                  NeonButton(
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
                NeonButton(
                  key: const ValueKey('complete-replay'),
                  label: s.replay,
                  icon: Icons.refresh,
                  color: const Color(0xFF22D3EE),
                  onPressed: () => _openLevel(
                    context,
                    app: app,
                    sound: sound,
                    levelNumber: levelNumber,
                  ),
                ),
                const SizedBox(height: 12),
                NeonButton(
                  key: const ValueKey('complete-home'),
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFFFD93B),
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
    required this.balloonsPopped,
    required this.totalBalloons,
    required this.sound,
  });

  final AppController app;
  final SoundService sound;
  final int levelNumber;
  final int balloonsPopped;
  final int totalBalloons;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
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
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.gameOverBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFA7CFC2),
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
                        color: Color(0xFF5E7A72),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${s.level} $levelNumber • ${s.balloons}: '
                    '$balloonsPopped/$totalBalloons',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 24),
                NeonButton(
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
                NeonButton(
                  key: const ValueKey('gameover-home'),
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFFFD93B),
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
