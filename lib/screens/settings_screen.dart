import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../widgets/neon_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});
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
                            fontWeight: FontWeight.w800,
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
                          value: controller.sound,
                          onChanged: controller.setSound,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _tile(
                        icon: Icons.vibration,
                        title: s.vibration,
                        trailing: Switch(
                          value: controller.vibration,
                          onChanged: controller.setVibration,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16213E),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2B3E73)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.language,
                                  color: Color(0xFF00C2FF),
                                ),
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
                                    onPressed: () =>
                                        controller.setBangla(false),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: !controller.bangla
                                          ? const Color(0xFF00E5A0)
                                          : const Color(0xFF0D1533),
                                      foregroundColor: !controller.bangla
                                          ? const Color(0xFF04121F)
                                          : Colors.white,
                                    ),
                                    child: Text(s.english),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton(
                                    onPressed: () => controller.setBangla(true),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: controller.bangla
                                          ? const Color(0xFF00E5A0)
                                          : const Color(0xFF0D1533),
                                      foregroundColor: controller.bangla
                                          ? const Color(0xFF04121F)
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
                      NeonButton(
                        label: s.resetProgress,
                        icon: Icons.delete_outline,
                        color: const Color(0xFFFF4D6D),
                        onPressed: () => _confirmReset(context),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: Text(
                          '${s.version} v1.0.0+1',
                          style: const TextStyle(
                            color: Color(0xFF6476A8),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2B3E73)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00C2FF)),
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
    final s = controller.strings;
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
    if (confirmed == true) await controller.resetProgress();
  }
}
