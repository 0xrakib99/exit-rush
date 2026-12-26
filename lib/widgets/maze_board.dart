import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/game_session.dart';
import '../models/level_data.dart';
import 'balloon_cat.dart';
import 'neon_button.dart';

/// The Neon Arrow Maze board: dense glowing arrow paths tangled like
/// the reference design, a balloon on every arrow tail, and the cat
/// mascot in the centre behind the paths. Tap an arrow to fly it out.
class ArrowBoard extends StatefulWidget {
  const ArrowBoard({
    super.key,
    required this.session,
    required this.onTapCell,
    this.exitingArrow,
    this.exitProgress = 0,
    this.shakingId = -1,
    this.shakeProgress = 0,
  });

  final GameSession session;
  final void Function(GridPos cell) onTapCell;

  /// Arrow flying out (already removed from the session model).
  final ArrowPath? exitingArrow;
  final double exitProgress;

  /// Arrow shaking after a blocked tap.
  final int shakingId;
  final double shakeProgress;

  @override
  State<ArrowBoard> createState() => _ArrowBoardState();
}

class _ArrowBoardState extends State<ArrowBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.session.spec;
    return AspectRatio(
      aspectRatio: spec.cols / spec.rows,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0x66031A16),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kMintDim.withValues(alpha: 0.7)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                final cellW = size.width / spec.cols;
                final cellH = size.height / spec.rows;
                final cell = GridPos(
                  (details.localPosition.dx / cellW).floor(),
                  (details.localPosition.dy / cellH).floor(),
                );
                if (cell.x >= 0 &&
                    cell.y >= 0 &&
                    cell.x < spec.cols &&
                    cell.y < spec.rows) {
                  widget.onTapCell(cell);
                }
              },
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) => CustomPaint(
                  painter: _BoardPainter(
                    session: widget.session,
                    pulse: _pulse.value,
                    exitingArrow: widget.exitingArrow,
                    exitProgress: widget.exitProgress,
                    shakingId: widget.shakingId,
                    shakeProgress: widget.shakeProgress,
                  ),
                  size: Size.infinite,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.session,
    required this.pulse,
    required this.exitingArrow,
    required this.exitProgress,
    required this.shakingId,
    required this.shakeProgress,
  });

  final GameSession session;
  final double pulse;
  final ArrowPath? exitingArrow;
  final double exitProgress;
  final int shakingId;
  final double shakeProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final spec = session.spec;
    final cell = math.min(size.width / spec.cols, size.height / spec.rows);
    final origin = Offset(
      (size.width - cell * spec.cols) / 2,
      (size.height - cell * spec.rows) / 2,
    );
    Offset centre(GridPos p) =>
        origin + Offset((p.x + 0.5) * cell, (p.y + 0.5) * cell);

    // Cat mascot in the centre, behind the arrow paths.
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = const Color.fromRGBO(0, 0, 0, 0.88),
    );
    paintCat(canvas, Offset(size.width / 2, size.height / 2), cell * 1.05);
    canvas.restore();

    // Hint glow under the hinted arrow.
    final hintId = session.hintArrowId;
    if (hintId != null) {
      for (final arrow in session.remaining) {
        if (arrow.id != hintId) continue;
        _strokePath(
          canvas,
          [for (final c in arrow.cells) centre(c)],
          Paint()
            ..color = Colors.white.withValues(alpha: 0.35 + pulse * 0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = cell * (0.55 + pulse * 0.18)
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * 0.12),
        );
      }
    }

    for (final arrow in session.remaining) {
      var points = [for (final c in arrow.cells) centre(c)];
      if (arrow.id == shakingId) {
        final dx = math.sin(shakeProgress * math.pi * 6) *
            cell *
            0.09 *
            (1 - shakeProgress);
        points = [for (final p in points) p + Offset(dx, 0)];
      }
      _paintArrow(canvas, arrow, points, cell);
      // Balloon on the tail, gently bobbing.
      final bob = math.sin((pulse + arrow.id * 0.17) * math.pi * 2) *
          cell *
          0.04;
      paintBalloon(
        canvas,
        points.first + Offset(0, bob - cell * 0.1),
        cell * 0.27,
        kNeonPalette[arrow.colorIndex % kNeonPalette.length],
      );
    }

    // Exiting arrow unravels along its own path, then straight out.
    final exiting = exitingArrow;
    if (exiting != null) {
      final route = <Offset>[
        for (final c in exiting.cells) centre(c),
      ];
      final head = exiting.head;
      final steps = math.max(spec.cols, spec.rows) + exiting.cells.length;
      for (var i = 1; i <= steps; i++) {
        route.add(
          centre(GridPos(
            head.x + exiting.direction.x * i,
            head.y + exiting.direction.y * i,
          )),
        );
      }
      final pathLength = (exiting.cells.length - 1) * cell;
      final total = _polylineLength(route);
      final start = exitProgress * (total - pathLength + cell);
      final visible = _subPolyline(route, start, pathLength);
      if (visible.length >= 2) {
        _paintArrow(canvas, exiting, visible, cell);
      }
      // Balloon pop burst at the tail.
      if (exitProgress < 0.45) {
        final tail = centre(exiting.tail);
        final burst = Paint()
          ..color = kNeonPalette[exiting.colorIndex % kNeonPalette.length]
              .withValues(alpha: 1 - exitProgress / 0.45)
          ..strokeWidth = cell * 0.07
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          final from = tail +
              Offset(math.cos(angle), math.sin(angle)) *
                  cell *
                  (0.12 + exitProgress * 0.5);
          final to = tail +
              Offset(math.cos(angle), math.sin(angle)) *
                  cell *
                  (0.3 + exitProgress * 0.7);
          canvas.drawLine(from, to, burst);
        }
      }
    }
  }

  void _paintArrow(
    Canvas canvas,
    ArrowPath arrow,
    List<Offset> points,
    double cell,
  ) {
    final color = kNeonPalette[arrow.colorIndex % kNeonPalette.length];
    // Glow, core, glossy highlight.
    _strokePath(
      canvas,
      points,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.52
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * 0.15),
    );
    _strokePath(
      canvas,
      points,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.33
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    _strokePath(
      canvas,
      points,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // Arrowhead at the head end, pointing the exit direction.
    final headPoint = points.last;
    final dir = Offset(arrow.direction.x.toDouble(), arrow.direction.y.toDouble());
    final side = Offset(-dir.dy, dir.dx);
    final tip = headPoint + dir * cell * 0.44;
    final base = headPoint - dir * cell * 0.02;
    final headPath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + side.dx * cell * 0.26, base.dy + side.dy * cell * 0.26)
      ..lineTo(base.dx - side.dx * cell * 0.26, base.dy - side.dy * cell * 0.26)
      ..close();
    canvas.drawPath(headPath, Paint()..color = color);
    canvas.drawPath(
      headPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.05
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _strokePath(Canvas canvas, List<Offset> points, Paint paint) {
    if (points.isEmpty) return;
    if (points.length == 1) {
      canvas.drawCircle(points.first, paint.strokeWidth / 2, paint);
      return;
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, paint);
  }

  double _polylineLength(List<Offset> points) {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += (points[i] - points[i - 1]).distance;
    }
    return total;
  }

  /// The slice of [route] starting [start] units along it, [length]
  /// units long — used to unravel the exiting arrow.
  List<Offset> _subPolyline(List<Offset> route, double start, double length) {
    final result = <Offset>[];
    var travelled = 0.0;
    for (var i = 1; i < route.length; i++) {
      final segment = (route[i] - route[i - 1]).distance;
      final segStart = travelled;
      final segEnd = travelled + segment;
      travelled = segEnd;
      if (segEnd < start) continue;
      if (segStart > start + length) break;
      Offset at(double distance) {
        final t = segment == 0 ? 0.0 : (distance - segStart) / segment;
        return Offset.lerp(route[i - 1], route[i], t.clamp(0, 1))!;
      }

      if (result.isEmpty) result.add(at(math.max(start, segStart)));
      result.add(at(math.min(start + length, segEnd)));
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) => true;
}
