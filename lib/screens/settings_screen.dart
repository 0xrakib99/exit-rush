import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../models/level_data.dart';
import '../widgets/app_ui.dart';
import 'how_to_play_screen.dart';

/// Complete settings: appearance (Dark/Light), language, sound
/// effects + volume, vibration, gameplay options, help, progress
/// summary, about and reset. Every option works and persists.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final p = paletteOf(context);
    return Scaffold(
      body: AppBackground(
        child: Obx(() {
          final s = app.strings;
          // Read every observable synchronously so Obx tracks them.
          app.bangla.value;
          app.darkTheme.value;
          app.sound.value;
          app.soundVolume.value;
          app.vibration.value;
          app.showTimer.value;
          app.confirmRestart.value;
          app.unlockedLevel.value;
          app.stars.length;
          app.coins.value;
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
                        s.settings,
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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _sectionTitle(context, s.appearance),
                      _card(
                        context,
                        child: _segmented(
                          context,
                          options: [
                            (
                              key: 'theme-dark',
                              icon: Icons.dark_mode_outlined,
                              label: s.dark,
                              selected: app.darkTheme.value,
                              onTap: () => app.setDarkTheme(true),
                            ),
                            (
                              key: 'theme-light',
                              icon: Icons.light_mode_outlined,
                              label: s.light,
                              selected: !app.darkTheme.value,
                              onTap: () => app.setDarkTheme(false),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle(context, s.language),
                      _card(
                        context,
                        child: _segmented(
                          context,
                          options: [
                            (
                              key: 'lang-en',
                              icon: Icons.language,
                              label: s.english,
                              selected: !app.bangla.value,
                              onTap: () => app.setBangla(false),
                            ),
                            (
                              key: 'lang-bn',
                              icon: Icons.language,
                              label: s.banglaName,
                              selected: app.bangla.value,
                              onTap: () => app.setBangla(true),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle(context, s.soundEffects),
                      _card(
                        context,
                        child: Column(
                          children: [
                            _switchRow(
                              context,
                              icon: Icons.volume_up_outlined,
                              title: s.soundEffects,
                              value: app.sound.value,
                              onChanged: app.setSound,
                            ),
                            const Divider(height: 20),
                            Row(
                              children: [
                                Icon(
                                  Icons.volume_down_outlined,
                                  color: p.accent,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    s.soundVolume,
                                    style: TextStyle(
                                      color: p.text,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(app.soundVolume.value * 100).round()}%',
                                  style: TextStyle(
                                    color: p.muted,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              key: const ValueKey('sound-volume'),
                              value: app.soundVolume.value,
                              onChanged: app.sound.value
                                  ? (v) => app.setSoundVolume(v)
                                  : null,
                            ),
                            const Divider(height: 20),
                            _switchRow(
                              context,
                              icon: Icons.vibration,
                              title: s.vibration,
                              value: app.vibration.value,
                              onChanged: app.setVibration,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle(context, s.gameplay),
                      _card(
                        context,
                        child: Column(
                          children: [
                            _switchRow(
                              context,
                              icon: Icons.timer_outlined,
                              title: s.showTimer,
                              subtitle: s.showTimerHint,
                              value: app.showTimer.value,
                              onChanged: app.setShowTimer,
                            ),
                            const Divider(height: 20),
                            _switchRow(
                              context,
                              icon: Icons.restart_alt,
                              title: s.confirmRestart,
                              subtitle: s.confirmRestartHint,
                              value: app.confirmRestart.value,
                              onChanged: app.setConfirmRestart,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle(context, s.helpAndAbout),
                      _card(
                        context,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              key: const ValueKey('settings-how-to-play'),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => HowToPlayScreen(app: app),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.help_outline, color: p.accent),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      s.howToPlay,
                                      style: TextStyle(
                                        color: p.text,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.chevron_right, color: p.faint),
                                ],
                              ),
                            ),
                            const Divider(height: 24),
                            Text(
                              s.progress,
                              style: TextStyle(
                                color: p.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _infoRow(
                              context,
                              s.completed,
                              '${app.completedLevels}/${kLevels.length}',
                            ),
                            _infoRow(
                              context,
                              s.unlocked,
                              '${s.level} ${app.unlockedLevel.value}',
                            ),
                            _infoRow(context, s.coins, '${app.coins.value}'),
                            _infoRow(
                              context,
                              s.totalStars,
                              '${app.totalStars}/${kLevels.length * 3}',
                            ),
                            const Divider(height: 24),
                            Text(
                              s.aboutBody,
                              style: TextStyle(color: p.muted, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            _infoRow(context, s.version, 'v1.0.0+8'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: s.resetProgress,
                        icon: Icons.delete_outline,
                        danger: true,
                        onPressed: () => _confirmReset(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    final p = paletteOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: p.muted,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _card(BuildContext context, {required Widget child}) {
    final p = paletteOf(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: child,
    );
  }

  Widget _segmented(
    BuildContext context, {
    required List<
      ({
        String key,
        IconData icon,
        String label,
        bool selected,
        VoidCallback onTap,
      })
    >
    options,
  }) {
    final p = paletteOf(context);
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              key: ValueKey(options[i].key),
              onPressed: options[i].onTap,
              icon: Icon(options[i].icon, size: 18),
              label: Text(options[i].label),
              style: FilledButton.styleFrom(
                elevation: 0,
                backgroundColor: options[i].selected
                    ? p.accentStrong
                    : p.surfaceAlt,
                foregroundColor: options[i].selected ? Colors.white : p.text,
                side: BorderSide(
                  color: options[i].selected ? p.accentStrong : p.border,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _switchRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final p = paletteOf(context);
    return Row(
      children: [
        Icon(icon, color: p.accent),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: p.text, fontSize: 16)),
              if (subtitle != null)
                Text(subtitle, style: TextStyle(color: p.muted, fontSize: 13)),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    final p = paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: p.muted, fontSize: 14)),
          ),
          Text(
            value,
            style: TextStyle(
              color: p.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final s = app.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.resetConfirmTitle),
        content: Text(s.resetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.reset),
          ),
        ],
      ),
    );
    if (confirmed == true) await app.resetProgress();
  }
}
