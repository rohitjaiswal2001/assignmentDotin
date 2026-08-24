import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/biomarker_detail.dart';
import 'tone_colors.dart';

/// Half dial on the biomarker detail screen.
///
/// Exactly 180 degrees, six equal coloured slices, captions parked outside the
/// band and a tapered pointer hinged on a white hub sitting on the baseline.
class ArcMeter extends StatefulWidget {
  const ArcMeter({required this.stops, required this.fraction, super.key});

  final List<BiomarkerRange> stops;
  final double fraction;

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
      // Wide enough for the VERY LOW / VERY HIGH captions to sit beside the arc.
      aspectRatio: 1.72,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _needle,
          builder: (context, _) => CustomPaint(
            painter: _ArcPainter(
              stops: widget.stops,
              fraction: _needle.value.clamp(0.0, 1.0),
            ),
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

  static const double _start = math.pi; // 9 o'clock
  static const double _sweep = math.pi; // to 3 o'clock

  @override
  void paint(Canvas canvas, Size size) {
    if (stops.isEmpty) return;

    // The arc is inset so the outermost captions still land inside the box.
    final radius = size.width * 0.355;
    final centre = Offset(size.width / 2, size.height - radius * 0.09);
    final band = radius * 0.115;
    final rect = Rect.fromCircle(center: centre, radius: radius - band / 2);

    _under(canvas, centre, radius - band);

    final slice = _sweep / stops.length;
    for (var i = 0; i < stops.length; i++) {
      final from = _start + slice * i;
      canvas.drawArc(
        rect,
        from,
        slice,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = band
          ..color = ToneColors.of(stops[i].tone),
      );

      // Hairline cut between neighbouring slices.
      if (i > 0) {
        canvas.drawLine(
          _at(centre, radius - band, from),
          _at(centre, radius, from),
          Paint()
            ..strokeWidth = 1.6
            ..color = Colors.black.withValues(alpha: 0.85),
        );
      }

      _caption(canvas, centre, radius, from + slice / 2, stops[i].label);
    }

    _pointer(canvas, centre, radius - band);
  }

  Offset _at(Offset c, double r, double a) =>
      Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);

  /// Warm haze sitting in the bowl of the dial.
  void _under(Canvas canvas, Offset centre, double r) {
    final rect = Rect.fromCircle(center: centre, radius: r);
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(rect.left, rect.top, rect.right, centre.dy))
      ..drawOval(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF8A7A0B).withValues(alpha: 0.85),
              const Color(0xFF3A340A).withValues(alpha: 0.5),
              Colors.transparent,
            ],
            stops: const [0, 0.45, 1],
          ).createShader(rect),
      )
      ..restore();
  }

  void _caption(
    Canvas canvas,
    Offset centre,
    double radius,
    double angle,
    String label,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: AppTextStyles.dialLabel.copyWith(
          fontSize: radius * 0.075,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    // Park the caption just clear of the band, allowing for its own width.
    final r = radius * 1.06 + tp.width * 0.5 * math.cos(angle).abs();
    final at = _at(centre, r, angle);
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  void _pointer(Canvas canvas, Offset centre, double reach) {
    final a = _start + _sweep * fraction;
    final hub = Offset(centre.dx, centre.dy);
    final tip = _at(hub, reach * 0.94, a);
    final w = reach * 0.032;
    final left = Offset(
      hub.dx + math.cos(a + math.pi / 2) * w,
      hub.dy + math.sin(a + math.pi / 2) * w,
    );
    final right = Offset(
      hub.dx + math.cos(a - math.pi / 2) * w,
      hub.dy + math.sin(a - math.pi / 2) * w,
    );

    canvas
      ..drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(left.dx, left.dy)
          ..lineTo(right.dx, right.dy)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: const [Color(0xFF6E6E6E), Color(0xFFFFFFFF)],
          ).createShader(Rect.fromPoints(hub, tip)),
      )
      ..drawCircle(hub, reach * 0.085, Paint()..color = Colors.white)
      ..drawCircle(
        hub,
        reach * 0.085,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.black.withValues(alpha: 0.45),
      );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.fraction != fraction || old.stops != stops;
}
