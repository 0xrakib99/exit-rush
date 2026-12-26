import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../core/time_format.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/app_ui.dart';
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
  // Open on the band the player is currently in (100 levels each),
  // scrolled near their next level instead of back at level 1.
  late Difficulty _filter =
      kLevels[widget.app.nextPlayLevel - 1].difficulty;
  final ScrollController _scroll = ScrollController();
  bool _scrolledToCurrent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scrolledToCurrent) return;
    _scrolledToCurrent = true;
    final indexInBand = (widget.app.nextPlayLevel - 1) % 100;
    final row = indexInBand ~/ 5;
    if (row == 0) return;
    final width = MediaQuery.sizeOf(context).width;
    final tileWidth = (width - 36 - 40) / 5;
    final tileHeight = tileWidth / 0.70;
    final offset = row * (tileHeight + 10) - tileHeight;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(
          offset.clamp(0, _scroll.position.maxScrollExtent),
        );
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = paletteOf(context);
    return Scaffold(
      body: AppBackground(
        child: Obx(() {
          final s = widget.app.strings;
          widget.app.bangla.value;
          widget.app.unlockedLevel.value;
          widget.app.stars.length;
          widget.app.bestTimesMs.length;
          final levels = kLevels.where((l) => l.difficulty == _filter).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: p.text),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        s.levels,
                        style: TextStyle(
                          color: p.text,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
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
                          onTap: () {
                            setState(() => _filter = difficulty);
                            if (_scroll.hasClients) _scroll.jumpTo(0);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(18),
                  // 100 levels per band: compact 5-column grid so
                  // scrolling to a high level stays quick.
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.70,
                  ),
                  itemCount: levels.length,
                  itemBuilder: (context, index) {
                    final level = levels[index];
                    final unlocked = widget.app.isUnlocked(level.number);
                    final stars = widget.app.stars[level.number] ?? 0;
                    final bestMs = widget.app.bestTimeMs(level.number);
                    final isCurrent =
                        level.number == widget.app.nextPlayLevel;
                    return Material(
                      color: unlocked ? p.surface : p.surfaceAlt,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isCurrent
                              ? p.accent
                              : unlocked
                              ? p.accent
                              : p.border,
                          width: isCurrent ? 2 : 1,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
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
                          padding: const EdgeInsets.all(4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (unlocked)
                                Text(
                                  '${level.number}',
                                  style: TextStyle(
                                    color: p.text,
                                    fontSize: 17,
                                    height: 1.0,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.lock,
                                  color: p.faint,
                                  size: 17,
                                ),
                              const SizedBox(height: 1),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  !unlocked
                                      ? s.locked
                                      : bestMs != null
                                      ? '${s.bestTime} '
                                            '${formatElapsedMs(bestMs)}'
                                      : '${s.level} ${level.number}',
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: p.muted,
                                    fontSize: 9,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < 3; i++)
                                    Icon(
                                      Icons.star,
                                      size: 10,
                                      color: i < stars
                                          ? p.gold
                                          : p.border,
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
    final p = paletteOf(context);
    return Material(
      color: selected ? p.accent : p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: p.accent, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? const Color(0xFFFFFFFF) : p.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
