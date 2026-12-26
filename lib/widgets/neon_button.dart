import 'package:flutter/material.dart';

/// v2 reference palette: dark teal textured background, mint outlines,
/// and the neon rainbow used for the arrow paths and balloons.
const Color kTealBgTop = Color(0xFF0A2E2A);
const Color kTealBgMid = Color(0xFF06231F);
const Color kTealBgBottom = Color(0xFF03120F);
const Color kMint = Color(0xFF2EE6A8);
const Color kMintDim = Color(0xFF1B7A5C);
const Color kPillFill = Color(0xFF0B332C);
const Color kHeartRed = Color(0xFFFF3B6B);

const List<Color> kNeonPalette = [
  Color(0xFFFF3B6B), // pink-red
  Color(0xFF2EE66B), // green
  Color(0xFF22D3EE), // cyan
  Color(0xFFFFD93B), // yellow
  Color(0xFFB388FF), // purple
  Color(0xFFFF7AC6), // pink
  Color(0xFFFF9F2E), // orange
];

class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = kMint,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: filled ? color : kPillFill,
          foregroundColor: filled ? const Color(0xFF03211A) : color,
          side: BorderSide(color: color, width: 1.4),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

/// Dark teal page background with a subtle dot texture, used by
/// every screen (matches the reference design).
class NeonBackground extends StatelessWidget {
  const NeonBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.4),
          radius: 1.3,
          colors: [kTealBgTop, kTealBgMid, kTealBgBottom],
        ),
      ),
      child: CustomPaint(
        painter: _DotTexturePainter(),
        child: SafeArea(child: child),
      ),
    );
  }
}

class _DotTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x14FFFFFF);
    const gap = 22.0;
    var row = 0;
    for (var y = gap / 2; y < size.height; y += gap, row++) {
      final offset = row.isEven ? 0.0 : gap / 2;
      for (var x = gap / 2 + offset; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
    // A few soft mint specks, like the reference texture.
    final speck = Paint()..color = const Color(0x332EE6A8);
    const specks = [
      Offset(0.08, 0.18),
      Offset(0.9, 0.3),
      Offset(0.14, 0.62),
      Offset(0.86, 0.78),
      Offset(0.5, 0.08),
      Offset(0.3, 0.92),
    ];
    for (final s in specks) {
      canvas.drawCircle(
        Offset(s.dx * size.width, s.dy * size.height),
        2.2,
        speck,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
