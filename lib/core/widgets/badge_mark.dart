import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The scalloped "verified" seal with a tick in it. Used by the risk rows and
/// by the impact tiles - both sit inside a rounded square plate.
class BadgeMark extends StatelessWidget {
  const BadgeMark({required this.color, this.size = 40, this.plate, super.key});

  final Color color;
  final double size;

  /// Background of the rounded square behind the seal.
  final Color? plate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: plate ?? color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Center(
        child: CustomPaint(
          size: Size.square(size * 0.55),
          painter: _SealPainter(color),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.color);

  final Color color;

  static const int _lobes = 11;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, size.width * 0.075)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color;

    // Wavy outline: a circle whose radius wobbles between two values.
    final path = Path();
    const steps = _lobes * 12;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps * 2 * math.pi;
      final wobble = 1 + 0.085 * math.cos(t * _lobes);
      final p = Offset(
        c.dx + math.cos(t - math.pi / 2) * r * 0.9 * wobble,
        c.dy + math.sin(t - math.pi / 2) * r * 0.9 * wobble,
      );
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas
      ..drawPath(path..close(), stroke)
      ..drawPath(
        Path()
          ..moveTo(c.dx - r * 0.34, c.dy + r * 0.02)
          ..lineTo(c.dx - r * 0.08, c.dy + r * 0.28)
          ..lineTo(c.dx + r * 0.36, c.dy - r * 0.26),
        stroke,
      );
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.color != color;
}
