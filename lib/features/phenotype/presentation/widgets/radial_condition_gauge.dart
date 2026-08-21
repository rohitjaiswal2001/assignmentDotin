import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/animated_counter.dart';
import '../../domain/entities/condition_score.dart';

/// Big dial under the organ. The arc runs 270 degrees, starting bottom-left and
/// finishing bottom-right, which is how the numbers are laid out in the mock
/// (0 lower left ... 40 straight up ... 80 lower right).
class RadialConditionGauge extends StatefulWidget {
  const RadialConditionGauge({required this.score, this.size = 230, super.key});

  final ConditionScore score;
  final double size;

  @override
  State<RadialConditionGauge> createState() => _RadialConditionGaugeState();
}

class _RadialConditionGaugeState extends State<RadialConditionGauge>
    with TickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: AppMotion.gauge,
  );

  late final AnimationController _breathe = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  late Animation<double> _value = _buildSweep();

  Animation<double> _buildSweep() => Tween<double>(
    begin: 0,
    end: widget.score.dialFraction,
  ).animate(CurvedAnimation(parent: _sweep, curve: AppMotion.emphasised));

  @override
  void initState() {
    super.initState();
    _sweep.forward();
  }

  @override
  void didUpdateWidget(covariant RadialConditionGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score.dialFraction != widget.score.dialFraction) {
      _value = _buildSweep();
      _sweep
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);
    final score = widget.score;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([_value, _breathe]),
            builder: (context, _) {
              return CustomPaint(
                size: Size.square(widget.size),
                painter: _GaugePainter(
                  fraction: _value.value,
                  glow: _breathe.value,
                  palette: palette,
                  ticks: [
                    for (final t in score.ticks) (t, score.fractionOf(t)),
                  ],
                  thresholdFraction: score.fractionOf(score.threshold),
                  thresholdLabel: score.threshold.toStringAsFixed(0),
                ),
              );
            },
          ),
          AnimatedCounter(
            value: score.percent,
            suffix: '%',
            style: AppTextStyles.gaugeValue.copyWith(
              fontSize: widget.size * 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.fraction,
    required this.glow,
    required this.palette,
    required this.ticks,
    required this.thresholdFraction,
    required this.thresholdLabel,
  });

  static const double _start = math.pi * 0.75; // 135deg, bottom left
  static const double _sweep = math.pi * 1.5; // 270deg
  static const Color _markerColor = Color(0xFF9BE55A);

  final double fraction;
  final double glow;
  final OrganPalette palette;

  /// (printed number, position on the arc)
  final List<(int, double)> ticks;
  final double thresholdFraction;
  final String thresholdLabel;

  double _angleAt(double f) => _start + _sweep * f;

  Offset _polar(Offset c, double r, double angle) =>
      Offset(c.dx + math.cos(angle) * r, c.dy + math.sin(angle) * r);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    _paintBackdrop(canvas, c, r);
    _paintOuterArc(canvas, c, r);
    _paintHashes(canvas, c, r);
    _paintCore(canvas, c, r);
    _paintNeedle(canvas, c, r);
    _paintThreshold(canvas, c, r);
    _paintTickLabels(canvas, c, r);
  }

  void _paintBackdrop(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.gaugeTrack.withValues(alpha: 0.9),
            Colors.black.withValues(alpha: 0.95),
          ],
          stops: const [0.35, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _paintOuterArc(Canvas canvas, Offset c, double r) {
    final rect = Rect.fromCircle(center: c, radius: r * 0.94);

    canvas
      ..drawArc(
        rect,
        _start,
        _sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = palette.accent.withValues(alpha: 0.30),
      )
      ..drawArc(
        rect,
        _start,
        _sweep * fraction,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.8
          ..color = palette.accent.withValues(alpha: 0.75 + 0.25 * glow),
      );

    // Little ticks poking out of the rail.
    const count = 72;
    for (var i = 0; i <= count; i++) {
      final f = i / count;
      final a = _angleAt(f);
      final lit = f <= fraction;
      canvas.drawLine(
        _polar(c, r * 0.94, a),
        _polar(c, r * (lit ? 1.0 : 0.98), a),
        Paint()
          ..strokeWidth = 1.1
          ..color = palette.accent.withValues(alpha: lit ? 0.85 : 0.22),
      );
    }
  }

  /// The chunky segmented band that actually reads as "the value".
  void _paintHashes(Canvas canvas, Offset c, double r) {
    const count = 58;
    final gradient = LinearGradient(
      colors: palette.gaugeSweep,
    ).createShader(Rect.fromCircle(center: c, radius: r));

    for (var i = 0; i <= count; i++) {
      final f = i / count;
      final a = _angleAt(f);
      final lit = f <= fraction;

      final paint = Paint()
        ..strokeWidth = lit ? 3.0 : 2.2
        ..strokeCap = StrokeCap.round;

      if (lit) {
        paint
          ..shader = gradient
          ..maskFilter = MaskFilter.blur(BlurStyle.solid, 0.6 + glow);
      } else {
        paint.color = palette.accent.withValues(alpha: 0.13);
      }

      canvas.drawLine(
        _polar(c, r * 0.66, a),
        _polar(c, r * (lit ? 0.82 : 0.78), a),
        paint,
      );
    }
  }

  void _paintCore(Canvas canvas, Offset c, double r) {
    canvas
      ..drawCircle(
        c,
        r * 0.6,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFF15161A),
              Colors.black,
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r * 0.6)),
      )
      ..drawCircle(
        c,
        r * 0.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = palette.accent.withValues(alpha: 0.25),
      )
      // faint highlight ring, gives the dial some depth
      ..drawArc(
        Rect.fromCircle(center: c, radius: r * 0.52),
        _start,
        _sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = palette.accent.withValues(alpha: 0.06),
      );
  }

  void _paintNeedle(Canvas canvas, Offset c, double r) {
    final a = _angleAt(fraction);
    final tip = _polar(c, r * 0.86, a);
    final tail = _polar(c, r * 0.10, a + math.pi);

    final left = _polar(c, r * 0.10, a + math.pi / 2);
    final right = _polar(c, r * 0.10, a - math.pi / 2);

    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(tail.dx, tail.dy)
      ..lineTo(right.dx, right.dy)
      ..close();

    canvas
      ..drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..drawPath(path, Paint()..color = Colors.white)
      ..drawCircle(c, r * 0.035, Paint()..color = Colors.white)
      ..drawCircle(
        c,
        r * 0.035,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = palette.accent,
      );
  }

  /// Small triangle + number that marks the reference threshold (40).
  void _paintThreshold(Canvas canvas, Offset c, double r) {
    final a = _angleAt(thresholdFraction);
    final tip = _polar(c, r * 0.90, a);
    final l = _polar(c, r * 1.0, a - 0.055);
    final rr = _polar(c, r * 1.0, a + 0.055);

    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(l.dx, l.dy)
        ..lineTo(rr.dx, rr.dy)
        ..close(),
      Paint()..color = _markerColor,
    );

    _text(
      canvas,
      thresholdLabel,
      _polar(c, r * 0.80, a),
      AppTextStyles.chipLabel.copyWith(
        color: _markerColor,
        fontSize: r * 0.075,
      ),
    );
  }

  void _paintTickLabels(Canvas canvas, Offset c, double r) {
    for (final (label, f) in ticks) {
      final a = _angleAt(f);
      _text(
        canvas,
        '$label',
        _polar(c, r * 0.80, a),
        AppTextStyles.chipLabel.copyWith(
          color: AppColors.textPrimary.withValues(alpha: 0.75),
          fontSize: r * 0.085,
        ),
      );
    }
  }

  void _text(Canvas canvas, String value, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fraction != fraction ||
      old.glow != glow ||
      old.palette != palette ||
      old.ticks != ticks ||
      old.thresholdFraction != thresholdFraction;
}
