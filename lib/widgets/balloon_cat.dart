import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Hand-drawn balloon and cat (no external assets), shared by the
/// board painter, the floating edge balloons and the home mascot.

void paintBalloon(Canvas canvas, Offset center, double radius, Color color) {
  final bodyRect = Rect.fromCenter(
    center: center,
    width: radius * 1.7,
    height: radius * 2.1,
  );
  // Soft glow.
  canvas.drawOval(
    bodyRect.inflate(radius * 0.25),
    Paint()
      ..color = color.withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.5),
  );
  // Body with a light-to-deep gradient.
  canvas.drawOval(
    bodyRect,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        colors: [
          Color.lerp(color, Colors.white, 0.55)!,
          color,
          Color.lerp(color, Colors.black, 0.25)!,
        ],
      ).createShader(bodyRect),
  );
  // Highlight.
  canvas.drawOval(
    Rect.fromCenter(
      center: center + Offset(-radius * 0.32, -radius * 0.45),
      width: radius * 0.42,
      height: radius * 0.62,
    ),
    Paint()..color = Colors.white.withValues(alpha: 0.75),
  );
  // Knot.
  final knotY = center.dy + radius * 1.05;
  final knot = Path()
    ..moveTo(center.dx - radius * 0.18, knotY + radius * 0.28)
    ..lineTo(center.dx + radius * 0.18, knotY + radius * 0.28)
    ..lineTo(center.dx, knotY - radius * 0.05)
    ..close();
  canvas.drawPath(
    knot,
    Paint()..color = Color.lerp(color, Colors.black, 0.2)!,
  );
  // Wavy string.
  final string = Path()..moveTo(center.dx, knotY + radius * 0.28);
  string.quadraticBezierTo(
    center.dx + radius * 0.35,
    knotY + radius * 0.75,
    center.dx - radius * 0.1,
    knotY + radius * 1.15,
  );
  canvas.drawPath(
    string,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, radius * 0.07),
  );
}

class BalloonWidget extends StatelessWidget {
  const BalloonWidget({super.key, required this.color, this.size = 44});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.55),
      painter: _BalloonPainter(color),
    );
  }
}

class _BalloonPainter extends CustomPainter {
  _BalloonPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    paintBalloon(
      canvas,
      Offset(size.width / 2, size.height * 0.36),
      size.width * 0.42,
      color,
    );
  }

  @override
  bool shouldRepaint(covariant _BalloonPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Cute cat face like the character in the centre of the reference
/// board: cream face, orange ears/patches, big eyes, whiskers.
void paintCat(Canvas canvas, Offset center, double radius) {
  const cream = Color(0xFFFFF3E0);
  const orange = Color(0xFFFF9F2E);
  const pink = Color(0xFFFF7AC6);

  // Glow ring so the player pops off the neon paths.
  canvas.drawCircle(
    center,
    radius * 1.18,
    Paint()
      ..color = const Color(0xFF2EE6A8).withValues(alpha: 0.4)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.45),
  );

  // Ears.
  for (final side in const [-1.0, 1.0]) {
    final ear = Path()
      ..moveTo(center.dx + side * radius * 0.85, center.dy - radius * 0.35)
      ..lineTo(center.dx + side * radius * 0.95, center.dy - radius * 1.15)
      ..lineTo(center.dx + side * radius * 0.15, center.dy - radius * 0.8)
      ..close();
    canvas.drawPath(ear, Paint()..color = orange);
    final inner = Path()
      ..moveTo(center.dx + side * radius * 0.72, center.dy - radius * 0.5)
      ..lineTo(center.dx + side * radius * 0.8, center.dy - radius * 0.95)
      ..lineTo(center.dx + side * radius * 0.32, center.dy - radius * 0.72)
      ..close();
    canvas.drawPath(inner, Paint()..color = pink);
  }

  // Face.
  canvas.drawCircle(center, radius, Paint()..color = cream);
  // Orange patch over one ear side of the head.
  canvas.save();
  canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));
  canvas.drawCircle(
    center + Offset(radius * 0.55, -radius * 0.75),
    radius * 0.55,
    Paint()..color = orange.withValues(alpha: 0.9),
  );
  canvas.restore();
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..color = orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.09,
  );

  // Eyes (big, shiny).
  for (final side in const [-1.0, 1.0]) {
    final eye = center + Offset(side * radius * 0.38, -radius * 0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: eye,
        width: radius * 0.34,
        height: radius * 0.46,
      ),
      Paint()..color = const Color(0xFF263238),
    );
    canvas.drawCircle(
      eye + Offset(-radius * 0.05, -radius * 0.1),
      radius * 0.07,
      Paint()..color = Colors.white,
    );
  }

  // Nose + mouth.
  final nose = Path()
    ..moveTo(center.dx - radius * 0.13, center.dy + radius * 0.22)
    ..lineTo(center.dx + radius * 0.13, center.dy + radius * 0.22)
    ..lineTo(center.dx, center.dy + radius * 0.38)
    ..close();
  canvas.drawPath(nose, Paint()..color = pink);
  final mouth = Paint()
    ..color = const Color(0xFF8D6E63)
    ..style = PaintingStyle.stroke
    ..strokeWidth = radius * 0.06
    ..strokeCap = StrokeCap.round;
  canvas.drawArc(
    Rect.fromCircle(
      center: center + Offset(-radius * 0.16, radius * 0.36),
      radius: radius * 0.16,
    ),
    0.15 * math.pi,
    0.7 * math.pi,
    false,
    mouth,
  );
  canvas.drawArc(
    Rect.fromCircle(
      center: center + Offset(radius * 0.16, radius * 0.36),
      radius: radius * 0.16,
    ),
    0.15 * math.pi,
    0.7 * math.pi,
    false,
    mouth,
  );

  // Blush.
  for (final side in const [-1.0, 1.0]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(side * radius * 0.68, radius * 0.3),
        width: radius * 0.34,
        height: radius * 0.2,
      ),
      Paint()..color = pink.withValues(alpha: 0.55),
    );
  }

  // Whiskers.
  final whisker = Paint()
    ..color = const Color(0xFF8D6E63).withValues(alpha: 0.8)
    ..strokeWidth = radius * 0.045
    ..strokeCap = StrokeCap.round;
  for (final side in const [-1.0, 1.0]) {
    for (var i = -1; i <= 1; i++) {
      final start =
          center + Offset(side * radius * 0.55, radius * (0.22 + i * 0.14));
      final end =
          center + Offset(side * radius * 1.25, radius * (0.1 + i * 0.24));
      canvas.drawLine(start, end, whisker);
    }
  }
}

class CatWidget extends StatelessWidget {
  const CatWidget({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _CatPainter());
  }
}

class _CatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    paintCat(canvas, Offset(size.width / 2, size.height / 2), size.width * 0.36);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
