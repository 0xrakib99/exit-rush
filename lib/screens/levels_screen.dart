import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../models/level_data.dart';
import '../widgets/neon_button.dart';
import 'game_screen.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        return Scaffold(
          body: NeonBackground(
            child: Column(
              children: [
                _Header(title: s.levels),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(18),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 150,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.92,
                        ),
                    itemCount: kLevels.length,
                    itemBuilder: (context, index) {
                      final level = kLevels[index];
                      final unlocked = controller.isUnlocked(level.number);
                      final stars = controller.stars[level.number] ?? 0;
                      final best = controller.bestTimes[level.number];
                      return Material(
                        color: unlocked
                            ? const Color(0xFF16213E)
                            : const Color(0xFF10172E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: unlocked
                                ? const Color(0xFF00C2FF)
                                : const Color(0xFF33406B),
                            width: 1.3,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: unlocked
                              ? () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => GameScreen(
                                      controller: controller,
                                      levelNumber: level.number,
                                    ),
                                  ),
                                )
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (unlocked)
                                  Text(
                                    '${level.number}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.lock,
                                    color: Color(0xFF6476A8),
                                    size: 30,
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  unlocked
                                      ? '${s.level} ${level.number}'
                                      : s.locked,
                                  style: const TextStyle(
                                    color: Color(0xFF9FB3E8),
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    for (var i = 0; i < 3; i++)
                                      Icon(
                                        Icons.star,
                                        size: 18,
                                        color: i < stars
                                            ? const Color(0xFFFFCA28)
                                            : const Color(0xFF33406B),
                                      ),
                                  ],
                                ),
                                if (best != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${s.bestTime}: ${best}s',
                                    style: const TextStyle(
                                      color: Color(0xFF00E5A0),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
