import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/neon_button.dart';
import 'game_screen.dart';

/// Level select with Easy / Medium / Hard filter chips.
class LevelsScreen extends StatefulWidget {
  const LevelsScreen({super.key, required this.app, required this.sound});
  final AppController app;
  final SoundService sound;

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  Difficulty _filter = Difficulty.easy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
        child: Obx(() {
          final s = widget.app.strings;
          widget.app.bangla.value;
          widget.app.unlockedLevel.value;
          widget.app.stars.length;
          final levels =
              kLevels.where((l) => l.difficulty == _filter).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        s.levels,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
                child: Row(
                  children: [
                    for (final difficulty in Difficulty.values) ...[
                      if (difficulty != Difficulty.easy)
                        const SizedBox(width: 10),
                      Expanded(
                        child: _filterChip(
                          label: s.difficultyName(difficulty),
                          selected: _filter == difficulty,
                          onTap: () => setState(() => _filter = difficulty),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(18),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: levels.length,
                  itemBuilder: (context, index) {
                    final level = levels[index];
                    final unlocked = widget.app.isUnlocked(level.number);
                    final stars = widget.app.stars[level.number] ?? 0;
                    return Material(
                      color: unlocked
                          ? kPillFill
                          : const Color(0xFF07241E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: unlocked
                              ? const Color(0xFF22D3EE)
                              : const Color(0xFF1E4A3F),
                          width: 1.3,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: unlocked
                            ? () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => GameScreen(
                                      app: widget.app,
                                      sound: widget.sound,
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
                                  color: Color(0xFF7FA396),
                                  size: 30,
                                ),
                              const SizedBox(height: 4),
                              Text(
                                unlocked
                                    ? '${s.level} ${level.number}'
                                    : s.locked,
                                style: const TextStyle(
                                  color: Color(0xFFA7CFC2),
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
                                          : const Color(0xFF1E4A3F),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? kMint : kPillFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: kMint, width: 1.4),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? const Color(0xFF03211A) : Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
