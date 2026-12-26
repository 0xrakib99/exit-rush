import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/balloon_cat.dart';
import '../widgets/neon_button.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'levels_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.app, required this.sound});
  final AppController app;
  final SoundService sound;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Obx(() {
                    final s = app.strings;
                    // Read observables synchronously so Obx tracks them.
                    app.bangla.value;
                    app.unlockedLevel.value;
                    app.stars.length;
                    final nextLevel = app.nextPlayLevel;
                    final nextSpec = kLevels[nextLevel - 1];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CatWidget(size: 104),
                        const SizedBox(height: 18),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'EXIT RUSH',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.tagline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFA7CFC2),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFFFCA28),
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${s.totalStars}: ${app.totalStars}/${kLevels.length * 3}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        NeonButton(
                          key: const ValueKey('home-play'),
                          label:
                              '${s.play} • ${s.level} $nextLevel (${s.difficultyName(nextSpec.difficulty)})',
                          icon: Icons.play_arrow,
                          filled: true,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GameScreen(
                                app: app,
                                sound: sound,
                                levelNumber: nextLevel,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        NeonButton(
                          key: const ValueKey('home-levels'),
                          label: s.levels,
                          icon: Icons.grid_view,
                          color: const Color(0xFF22D3EE),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LevelsScreen(app: app, sound: sound),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        NeonButton(
                          key: const ValueKey('home-how-to-play'),
                          label: s.howToPlay,
                          icon: Icons.help_outline,
                          color: const Color(0xFFB388FF),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HowToPlayScreen(app: app),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '${s.version} v1.0.0+4',
                          style: const TextStyle(
                            color: Color(0xFF7FA396),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
            // The one and only Settings entry on Home: gear at the
            // top-right corner (no duplicate Settings button below).
            Positioned(
              top: 8,
              right: 8,
              child: Obx(() {
                app.bangla.value;
                return Material(
                  color: kPillFill,
                  shape: const CircleBorder(
                    side: BorderSide(color: Color(0xFFFFB300), width: 1.4),
                  ),
                  child: IconButton(
                    key: const ValueKey('home-settings'),
                    tooltip: app.strings.settings,
                    icon: const Icon(
                      Icons.settings,
                      color: Color(0xFFFFB300),
                      size: 26,
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SettingsScreen(app: app),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
