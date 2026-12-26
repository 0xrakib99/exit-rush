import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/game_session.dart';
import '../models/level_data.dart';
import 'app_ui.dart';

/// The arrow board. Tap an arrow to move it out. Arrow strokes
/// are thin (stroke 0.19 of a cell, slightly fuller in v10 so
/// the denser board reads clearly), but the tap target is
/// still the whole cell.
class ArrowBoard extends StatefulWidget {
  const ArrowBoard({
    super.key,
    required this.session,
    required this.onTapCell,
    this.exitingArrow,
    this.exitProgress = 0,
    this.shakingId = -1,
    this.shakeProgress = 0,
    this.showDots = true,
  });

  final GameSession session;
  final void Function(GridPos cell) onTapCell;

  /// Arrow flying out (already removed from the session model).
  final ArrowPath? exitingArrow;
  final double exitProgress;

  /// Arrow shaking after a blocked tap.
  final int shakingId;
  final double shakeProgress;

  /// Dotted grid behind the arrows.
  final bool showDots;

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
    final p = paletteOf(context);
    final spec = widget.session.spec;
    return AspectRatio(
      aspectRatio: spec.cols / spec.rows,
      child: Container(
        decoration: BoxDecoration(
          color: p.board,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border),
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
                    showDots: widget.showDots,
                    palette: p,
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
    required this.showDots,
    required this.palette,
    required this.session,
    required this.pulse,
    required this.exitingArrow,
    required this.exitProgress,
    required this.shakingId,
    required this.shakeProgress,
  });

  final bool showDots;
  final AppPalette palette;
  final GameSession session;
  final double pulse;
  final ArrowPath? exitingArrow;
  final double exitProgress;
  final int shakingId;
  final double shakeProgress;

  /// Dotted grid behind the arrows.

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

    // Dotted grid, one dot per cell.
    if (showDots) {
      final dotPaint = Paint()
        ..color = palette.faint.withValues(alpha: 0.45);
      for (var y = 0; y < spec.rows; y++) {
        for (var x = 0; x < spec.cols; x++) {
          canvas.drawCircle(centre(GridPos(x, y)), cell * 0.045, dotPaint);
        }
      }
    }

    // Plain outline under the hinted arrow.
    final hintId = session.hintArrowId;
    if (hintId != null) {
      for (final arrow in session.remaining) {
        if (arrow.id != hintId) continue;
        _strokePath(
          canvas,
          [for (final c in arrow.cells) centre(c)],
          Paint()
            ..color = palette.text.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = cell * 0.30
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    for (final arrow in session.remaining) {
      var points = [for (final c in arrow.cells) centre(c)];
      if (arrow.id == shakingId) {
        final dx =
            math.sin(shakeProgress * math.pi * 6) *
            cell *
            0.09 *
            (1 - shakeProgress);
        points = [for (final p in points) p + Offset(dx, 0)];
      }
      _paintArrow(canvas, arrow, points, cell);
    }

    // Exiting arrow unravels along its own path, then straight out.
    final exiting = exitingArrow;
    if (exiting != null) {
      final route = <Offset>[for (final c in exiting.cells) centre(c)];
      final head = exiting.head;
      final steps = math.max(spec.cols, spec.rows) + exiting.cells.length;
      for (var i = 1; i <= steps; i++) {
        route.add(
          centre(
            GridPos(
              head.x + exiting.direction.x * i,
              head.y + exiting.direction.y * i,
            ),
          ),
        );
      }
      final pathLength = (exiting.cells.length - 1) * cell;
      final total = _polylineLength(route);
      final start = exitProgress * (total - pathLength + cell);
      final visible = _subPolyline(route, start, pathLength);
      if (visible.length >= 2) {
        _paintArrow(canvas, exiting, visible, cell);
      }
    }
  }

  void _paintArrow(
    Canvas canvas,
    ArrowPath arrow,
    List<Offset> points,
    double cell,
  ) {
    final colors = palette.arrowPalette;
    final color = colors[arrow.colorIndex % colors.length];
    _strokePath(
      canvas,
      points,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.19
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // Arrowhead at the head end, pointing the exit direction.
    final headPoint = points.last;
    final dir = Offset(
      arrow.direction.x.toDouble(),
      arrow.direction.y.toDouble(),
    );
    final side = Offset(-dir.dy, dir.dx);
    final tip = headPoint + dir * cell * 0.30;
    final base = headPoint - dir * cell * 0.02;
    final headPath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + side.dx * cell * 0.11, base.dy + side.dy * cell * 0.11)
      ..lineTo(base.dx - side.dx * cell * 0.11, base.dy - side.dy * cell * 0.11)
      ..close();
    canvas.drawPath(headPath, Paint()..color = color);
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
