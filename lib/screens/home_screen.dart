import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../widgets/neon_button.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'levels_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        return Scaffold(
          body: NeonBackground(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B3D2E),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: const Color(0xFF00E5A0),
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x5500E5A0), blurRadius: 26),
                          ],
                        ),
                        child: const Icon(
                          Icons.meeting_room,
                          size: 56,
                          color: Color(0xFF00E5A0),
                        ),
                      ),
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
                          color: Color(0xFF9FB3E8),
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
                              '${s.totalStars}: ${controller.totalStars}/36',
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
                        label:
                            '${s.play} • ${s.level} ${controller.nextPlayLevel}',
                        icon: Icons.play_arrow,
                        filled: true,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GameScreen(
                              controller: controller,
                              levelNumber: controller.nextPlayLevel,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      NeonButton(
                        label: s.levels,
                        icon: Icons.grid_view,
                        color: const Color(0xFF00C2FF),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LevelsScreen(controller: controller),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      NeonButton(
                        label: s.howToPlay,
                        icon: Icons.help_outline,
                        color: const Color(0xFFB388FF),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                HowToPlayScreen(controller: controller),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      NeonButton(
                        label: s.settings,
                        icon: Icons.settings,
                        color: const Color(0xFFFFB300),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                SettingsScreen(controller: controller),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${s.version} v1.0.0+1',
                        style: const TextStyle(
                          color: Color(0xFF6476A8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
