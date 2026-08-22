import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/biomarker_detail.dart';
import 'tone_colors.dart';

/// Wide half-dial on the biomarker detail screen. Each range gets its own
/// coloured slice and the needle animates to the reading on first build.
class ArcMeter extends StatefulWidget {
  const ArcMeter({
    required this.stops,
    required this.fraction,
    this.height = 150,
    super.key,
  });

  final List<BiomarkerRange> stops;
  final double fraction;
  final double height;

  @override
  State<ArcMeter> createState() => _ArcMeterState();
}

class _ArcMeterState extends State<ArcMeter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.gauge,
  )..forward();

  late final Animation<double> _needle = Tween<double>(
    begin: 0,
    end: widget.fraction,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.85,
      child: AnimatedBuilder(
        animation: _needle,
        builder: (context, _) => CustomPaint(
          painter: _ArcPainter(
            stops: widget.stops,
            fraction: _needle.value.clamp(0.0, 1.0),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.stops, required this.fraction});

  final List<BiomarkerRange> stops;
  final double fraction;

  /// The arc opens a little past a half circle, same as the mock.
  static const double _start = math.pi * 0.94;
  static const double _sweep = math.pi * 1.12;

  @override
  void paint(Canvas canvas, Size size) {
    if (stops.isEmpty) return;

    final center = Offset(size.width / 2, size.height * 0.86);
    final radius = math.min(size.width / 2, size.height) * 0.82;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final slice = _sweep / stops.length;
    const gap = 0.012;

    for (var i = 0; i < stops.length; i++) {
      final from = _start + slice * i + gap;
      canvas.drawArc(
        rect,
        from,
        slice - gap * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.20
          ..color = ToneColors.of(stops[i].tone),
      );

      _sliceLabel(canvas, center, radius, from + (slice - gap * 2) / 2, i);
    }

    // Tick marks sitting on the inner edge of the band.
    for (var i = 0; i <= 40; i++) {
      final a = _start + _sweep * (i / 40);
      canvas.drawLine(
        Offset(
          center.dx + math.cos(a) * radius * 0.88,
          center.dy + math.sin(a) * radius * 0.88,
        ),
        Offset(
          center.dx + math.cos(a) * radius * 0.94,
          center.dy + math.sin(a) * radius * 0.94,
        ),
        Paint()
          ..strokeWidth = 1
          ..color = Colors.black.withValues(alpha: 0.35),
      );
    }

    _needle(canvas, center, radius);
  }

  void _needle(Canvas canvas, Offset center, double radius) {
    final a = _start + _sweep * fraction;
    final tip = Offset(
      center.dx + math.cos(a) * radius * 0.96,
      center.dy + math.sin(a) * radius * 0.96,
    );
    final left = Offset(
      center.dx + math.cos(a + math.pi / 2) * 5,
      center.dy + math.sin(a + math.pi / 2) * 5,
    );
    final right = Offset(
      center.dx + math.cos(a - math.pi / 2) * 5,
      center.dy + math.sin(a - math.pi / 2) * 5,
    );

    canvas
      ..drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(left.dx, left.dy)
          ..lineTo(right.dx, right.dy)
          ..close(),
        Paint()..color = Colors.white,
      )
      ..drawCircle(
        Offset(center.dx, center.dy + 6),
        9,
        Paint()..color = Colors.white,
      )
      ..drawCircle(
        Offset(center.dx, center.dy + 6),
        9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.black.withValues(alpha: 0.25),
      );
  }

  void _sliceLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    int index,
  ) {
    // Alternate inside / outside so the six labels never collide.
    final outside = index == 0 || index == stops.length - 1;
    final r = outside ? radius * 1.16 : radius * 0.72;

    final tp = TextPainter(
      text: TextSpan(
        text: stops[index].label,
        style: AppTextStyles.chipLabel.copyWith(
          fontSize: 8.5,
          color: Colors.white.withValues(alpha: 0.75),
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final at = Offset(
      center.dx + math.cos(angle) * r,
      center.dy + math.sin(angle) * r,
    );
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.fraction != fraction || old.stops != stops;
}
