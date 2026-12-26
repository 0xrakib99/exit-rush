import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/app_ui.dart';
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
    final p = paletteOf(context);
    return Scaffold(
      body: AppBackground(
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
                    app.coins.value;
                    final nextLevel = app.nextPlayLevel;
                    final nextSpec = kLevels[nextLevel - 1];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'EXIT RUSH',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.text,
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.tagline,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.star,
                                color: p.gold,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${s.totalStars}: ${app.totalStars}/${kLevels.length * 3}',
                                style: TextStyle(
                                  color: p.text,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Icon(
                                Icons.monetization_on,
                                color: p.gold,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${app.coins.value}',
                                key: const ValueKey('home-coins'),
                                style: TextStyle(
                                  color: p.text,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        AppButton(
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
                        AppButton(
                          key: const ValueKey('home-levels'),
                          label: s.levels,
                          icon: Icons.grid_view,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LevelsScreen(app: app, sound: sound),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          key: const ValueKey('home-how-to-play'),
                          label: s.howToPlay,
                          icon: Icons.help_outline,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HowToPlayScreen(app: app),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          key: const ValueKey('home-daily'),
                          label: app.dailyRewardAvailable()
                              ? '${s.dailyReward} • +${app.nextDailyRewardAmount()}'
                              : '${s.dailyReward} • ${s.claimedToday}',
                          icon: Icons.card_giftcard,
                          onPressed: () => _dailyReward(context),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '${s.version} v1.0.0+10',
                          style: TextStyle(
                            color: p.faint,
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
                  color: p.surface,
                  shape: CircleBorder(side: BorderSide(color: p.border)),
                  child: IconButton(
                    key: const ValueKey('home-settings'),
                    tooltip: app.strings.settings,
                    icon: Icon(
                      Icons.settings,
                      color: p.text,
                      size: 24,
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

  Future<void> _dailyReward(BuildContext context) async {
    final s = app.strings;
    if (!app.dailyRewardAvailable()) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(s.dailyReward),
          content: Text(s.claimedToday),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(s.home),
            ),
          ],
        ),
      );
      return;
    }
    final amount = app.nextDailyRewardAmount();
    final day = app.nextDailyRewardDay();
    final claim = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.dailyReward),
        content: Text(s.dailyRewardBody(amount, day)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const ValueKey('daily-claim'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('${s.claim} +$amount'),
          ),
        ],
      ),
    );
    if (claim != true || !context.mounted) return;
    final paid = await app.claimDailyReward();
    if (!context.mounted || paid == 0) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.dailyReward),
        content: Text(s.dailyClaimedBody(paid)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.home),
          ),
        ],
      ),
    );
  }
}
