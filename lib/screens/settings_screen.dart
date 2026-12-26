import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../widgets/app_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Obx(() {
          final s = app.strings;
          app.bangla.value;
          app.sound.value;
          app.vibration.value;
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
                        s.settings,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    _tile(
                      icon: Icons.volume_up,
                      title: s.sound,
                      trailing: Switch(
                        value: app.sound.value,
                        onChanged: app.setSound,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _tile(
                      icon: Icons.vibration,
                      title: s.vibration,
                      trailing: Switch(
                        value: app.vibration.value,
                        onChanged: app.setVibration,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: kBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.language, color: kAccent),
                              const SizedBox(width: 14),
                              Text(
                                s.language,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => app.setBangla(false),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: !app.bangla.value
                                        ? kAccent
                                        : const Color(0xFF1D2125),
                                    foregroundColor: !app.bangla.value
                                        ? const Color(0xFFFFFFFF)
                                        : Colors.white,
                                  ),
                                  child: Text(s.english),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => app.setBangla(true),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: app.bangla.value
                                        ? kAccent
                                        : const Color(0xFF1D2125),
                                    foregroundColor: app.bangla.value
                                        ? const Color(0xFFFFFFFF)
                                        : Colors.white,
                                  ),
                                  child: Text(s.banglaName),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: s.resetProgress,
                      icon: Icons.delete_outline,
                      color: kHeartRed,
                      onPressed: () => _confirmReset(context),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        '${s.version} v1.0.0+6',
                        style: const TextStyle(
                          color: Color(0xFF9AA0A6),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: kAccent),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          trailing,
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
