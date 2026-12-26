import 'package:flutter/material.dart';

/// Simple flat colours for EXIT RUSH in Dark and Light. One quiet
/// accent, flat surfaces and normal borders — no glow or gradient.
class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.muted,
    required this.faint,
    required this.accent,
    required this.accentStrong,
    required this.danger,
    required this.gold,
    required this.orange,
    required this.board,
    required this.progressTrack,
    required this.arrowPalette,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color muted;
  final Color faint;
  final Color accent;
  final Color accentStrong;
  final Color danger;
  final Color gold;
  final Color orange;
  final Color board;
  final Color progressTrack;
  final List<Color> arrowPalette;

  static const dark = AppPalette(
    background: Color(0xFF14171A),
    surface: Color(0xFF1D2125),
    surfaceAlt: Color(0xFF191D20),
    border: Color(0xFF343B40),
    text: Color(0xFFFFFFFF),
    muted: Color(0xFFA8ADB3),
    faint: Color(0xFF8A9096),
    accent: Color(0xFF6FA287),
    accentStrong: Color(0xFF3E7C59),
    danger: Color(0xFFD96C6C),
    gold: Color(0xFFD9B45B),
    orange: Color(0xFFD08C60),
    board: Color(0xFF191D20),
    progressTrack: Color(0xFF2B3035),
    arrowPalette: [
      Color(0xFFFF5A5A),
      Color(0xFF3DDC68),
      Color(0xFF29C7E8),
      Color(0xFFFFC93C),
      Color(0xFF9B6BFF),
      Color(0xFFFF6FAE),
      Color(0xFFFF8A3C),
      Color(0xFF4A90FF),
    ],
  );

  static const light = AppPalette(
    background: Color(0xFFF6F7F8),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFECEFF1),
    border: Color(0xFFD5DBDE),
    text: Color(0xFF1B2226),
    muted: Color(0xFF5C686F),
    faint: Color(0xFF7A858C),
    accent: Color(0xFF3E7C59),
    accentStrong: Color(0xFF35704F),
    danger: Color(0xFFC94F4F),
    gold: Color(0xFFA87B12),
    orange: Color(0xFFC46A3A),
    board: Color(0xFFFFFFFF),
    progressTrack: Color(0xFFDDE3E6),
    arrowPalette: [
      Color(0xFFD93A3A),
      Color(0xFF1FA84F),
      Color(0xFF0E9BB5),
      Color(0xFFD99A00),
      Color(0xFF7A4FE0),
      Color(0xFFE04A8A),
      Color(0xFFE06A1A),
      Color(0xFF2B6FE0),
    ],
  );
}

/// Palette for the current theme brightness.
AppPalette paletteOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? AppPalette.dark
    : AppPalette.light;

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.danger = false,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool danger;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = paletteOf(context);
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: filled ? p.accentStrong : p.surface,
          foregroundColor: filled
              ? Colors.white
              : danger
              ? p.danger
              : p.text,
          side: BorderSide(color: filled ? p.accentStrong : p.border),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

/// Plain page background used by every screen.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: paletteOf(context).background,
      child: SafeArea(child: child),
    );
  }
}
