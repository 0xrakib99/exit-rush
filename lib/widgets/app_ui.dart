import 'package:flutter/material.dart';

/// Plain dark colours for EXIT RUSH. One quiet accent, flat
/// surfaces and normal borders — no glow or gradient effects.
const Color kBackground = Color(0xFF14171A);
const Color kAccent = Color(0xFF6FA287);
const Color kBorder = Color(0xFF343B40);
const Color kSurface = Color(0xFF1D2125);
const Color kHeartRed = Color(0xFFD96C6C);
const Color kTextMuted = Color(0xFFA8ADB3);

/// Flat, muted arrow colours. They only tell arrows apart.
const List<Color> kArrowPalette = [
  Color(0xFFD96C6C),
  Color(0xFF7FB069),
  Color(0xFF6FA8C9),
  Color(0xFFD9B45B),
  Color(0xFFA98BC2),
  Color(0xFFC97B9A),
  Color(0xFFD08C60),
];

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = kAccent,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final danger = color == kHeartRed;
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
          backgroundColor: filled ? const Color(0xFF3E7C59) : kSurface,
          foregroundColor: filled
              ? Colors.white
              : danger
              ? kHeartRed
              : Colors.white,
          side: BorderSide(color: filled ? const Color(0xFF3E7C59) : kBorder),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

/// Plain dark page background used by every screen.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: kBackground,
      child: SafeArea(child: child),
    );
  }
}
