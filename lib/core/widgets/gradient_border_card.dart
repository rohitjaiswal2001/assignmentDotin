import 'package:flutter/material.dart';

/// Rounded card with a 1px gradient stroke - used by the recommendation card
/// and the risk rows. Flutter has no built in gradient border so the stroke is
/// painted by a [CustomPainter] behind the content.
class GradientBorderCard extends StatelessWidget {
  const GradientBorderCard({
    required this.child,
    required this.borderColors,
    this.fill,
    this.radius = 18,
    this.strokeWidth = 1.1,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  final Widget child;
  final List<Color> borderColors;
  final Gradient? fill;
  final double radius;
  final double strokeWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BorderPainter(
        colors: borderColors,
        radius: radius,
        strokeWidth: strokeWidth,
        fill: fill,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _BorderPainter extends CustomPainter {
  const _BorderPainter({
    required this.colors,
    required this.radius,
    required this.strokeWidth,
    this.fill,
  });

  final List<Color> colors;
  final double radius;
  final double strokeWidth;
  final Gradient? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    if (fill != null) {
      canvas.drawRRect(rrect, Paint()..shader = fill!.createShader(rect));
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors.length == 1 ? [colors.first, colors.first] : colors,
      ).createShader(rect);

    canvas.drawRRect(rrect.deflate(strokeWidth / 2), stroke);
  }

  @override
  bool shouldRepaint(_BorderPainter old) =>
      old.colors != colors ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.fill != fill;
}
