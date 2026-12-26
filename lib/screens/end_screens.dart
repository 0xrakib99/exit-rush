import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../widgets/balloon_cat.dart';
import '../widgets/neon_button.dart';

/// Pause, level-complete and game-over screens, in the same dark
/// teal neon style with the cat mascot and balloons.

Widget _panel({
  required Widget child,
}) {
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
  return const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      BalloonWidget(color: Color(0xFFFF3B6B), size: 34),
      SizedBox(width: 4),
      CatWidget(size: 88),
      SizedBox(width: 4),
      BalloonWidget(color: Color(0xFFFFD93B), size: 34),
    ],
  );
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
                  label: s.resume,
                  icon: Icons.play_arrow,
                  filled: true,
                  onPressed: () => Navigator.of(context).pop('resume'),
                ),
                const SizedBox(height: 12),
                NeonButton(
                  label: s.restart,
                  icon: Icons.refresh,
                  color: const Color(0xFF22D3EE),
                  onPressed: () => Navigator.of(context).pop('restart'),
                ),
                const SizedBox(height: 12),
                NeonButton(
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
    required this.onNext,
    required this.onReplay,
    required this.onHome,
  });

  final AppController app;
  final int levelNumber;
  final int stars;
  final int balloonsPopped;
  final int totalBalloons;
  final int crownBonus;
  final bool finishedAll;
  final VoidCallback? onNext;
  final VoidCallback onReplay;
  final VoidCallback onHome;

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
                if (onNext != null) ...[
                  NeonButton(
                    label: s.next,
                    icon: Icons.arrow_forward,
                    filled: true,
                    onPressed: onNext!,
                  ),
                  const SizedBox(height: 12),
                ],
                NeonButton(
                  label: s.replay,
                  icon: Icons.refresh,
                  color: const Color(0xFF22D3EE),
                  onPressed: onReplay,
                ),
                const SizedBox(height: 12),
                NeonButton(
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFFFD93B),
                  onPressed: onHome,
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
    required this.onRetry,
    required this.onHome,
  });

  final AppController app;
  final int levelNumber;
  final int balloonsPopped;
  final int totalBalloons;
  final VoidCallback onRetry;
  final VoidCallback onHome;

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
                  label: s.retry,
                  icon: Icons.refresh,
                  filled: true,
                  onPressed: onRetry,
                ),
                const SizedBox(height: 12),
                NeonButton(
                  label: s.home,
                  icon: Icons.home,
                  color: const Color(0xFFFFD93B),
                  onPressed: onHome,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
