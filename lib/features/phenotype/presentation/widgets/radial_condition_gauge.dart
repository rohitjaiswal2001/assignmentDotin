import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/animated_counter.dart';
import '../../domain/entities/condition_score.dart';

/// The big dial. Everything in here is measured off the Figma frame and is
/// expressed as a fraction of the outer ring radius, so the whole thing scales
/// from one number.
///
/// Rings from the outside in:
///   1.000  hairline circle, 270 degrees starting bottom-left
///   0.985  dark band that holds the 43 spokes
///   0.900  the spokes themselves
///   0.755  the printed numbers (0 20 40 60 80)
///   0.775  outer edge of the glossy torus
///   0.640  segmented value bar
///   0.440  inner edge of the torus, from here in it is just black
class RadialConditionGauge extends StatefulWidget {
  const RadialConditionGauge({required this.score, this.size = 236, super.key});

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
    duration: const Duration(milliseconds: 2400),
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
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge([_value, _breathe]),
              builder: (context, _) {
                return CustomPaint(
                  size: Size.square(widget.size),
                  painter: _DialPainter(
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
          ),
          AnimatedCounter(
            value: score.percent,
            suffix: '%',
            style: AppTextStyles.gaugeValue.copyWith(
              fontSize: widget.size * 0.176,
            ),
          ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.fraction,
    required this.glow,
    required this.palette,
    required this.ticks,
    required this.thresholdFraction,
    required this.thresholdLabel,
  });

  static const double _start = math.pi * 0.75; // 135 deg, bottom left
  static const double _sweep = math.pi * 1.5; // 270 deg
  static const int _spokes = 43;
  static const int _segments = 68; // full-circle pitch of the value bar
  static const Color _marker = Color(0xFFA7EFB8);
  static const Color _band = Color(0xFF191A26);

  final double fraction;
  final double glow;
  final OrganPalette palette;

  /// (printed number, position on the arc)
  final List<(int, double)> ticks;
  final double thresholdFraction;
  final String thresholdLabel;

  double _angleAt(double f) => _start + _sweep * f;

  Offset _polar(Offset c, double r, double a) =>
      Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    _band0(canvas, c, r);
    _torus(canvas, c, r);
    _valueBar(canvas, c, r);
    _spokeRing(canvas, c, r);
    _hairline(canvas, c, r);
    _numbers(canvas, c, r);
    _threshold(canvas, c, r);
    _needle(canvas, c, r);
  }

  /// Dark ring the spokes live in. Lit from above, so it is a slate navy at 12
  /// o'clock and all but black at 6.
  void _band0(Canvas canvas, Offset c, double r) {
    final rect = Rect.fromCircle(center: c, radius: r * 0.885);
    canvas.drawCircle(
      c,
      r * 0.885,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.205
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_band, Color(0xFF0A0A11)],
        ).createShader(rect),
    );
  }

  /// Glossy torus. Radial structure first, then a vertical wash on top of it -
  /// in the mock the ring is bright at 12 o'clock and gone by 6 o'clock.
  void _torus(Canvas canvas, Offset c, double r) {
    final bounds = Rect.fromCircle(center: c, radius: r);
    canvas.saveLayer(bounds.inflate(2), Paint());

    final rim = palette.dialDonut[0];
    final shade = palette.dialDonut[1];
    canvas.drawCircle(
      c,
      r * 0.79,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF08080E),
            const Color(0xFF0B0C15),
            Color.lerp(rim, shade, 0.35)!,
            Color.lerp(shade, Colors.black, 0.25)!,
            shade,
            rim,
            const Color(0xFF3C0B15),
            const Color(0x000A0A10),
          ],
          stops: const [0.0, 0.52, 0.635, 0.70, 0.80, 0.945, 0.975, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.79)),
    );

    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Colors.white.withValues(alpha: 0.62),
            Colors.white.withValues(alpha: 0.02),
          ],
          stops: const [0.18, 0.52, 0.94],
        ).createShader(bounds),
    );
    canvas.restore();
  }

  /// The stepped bar that reads as the value.
  void _valueBar(Canvas canvas, Offset c, double r) {
    final pitch = math.pi * 2 / _segments;
    final width = pitch * 0.47;
    final rect = Rect.fromCircle(center: c, radius: r * 0.64);
    final travel = _sweep * fraction;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.09
      ..maskFilter = MaskFilter.blur(BlurStyle.solid, 0.4 + glow * 0.8);

    for (var i = 0; travel - i * pitch > 0; i++) {
      final at = i * pitch;
      final left = math.min(width, travel - at);
      if (left <= 0) break;
      // The first couple of steps fade up out of the shadow.
      final fade = ((at / _sweep) / 0.08).clamp(0.0, 1.0);
      canvas.drawArc(
        rect,
        _start + at,
        left,
        false,
        paint..color = palette.dialBar.withValues(alpha: 0.15 + 0.85 * fade),
      );
    }
  }

  void _spokeRing(Canvas canvas, Offset c, double r) {
    for (var i = 0; i < _spokes; i++) {
      final f = i / (_spokes - 1);
      final a = _angleAt(f);
      // Same falloff the mock has: solid through the first half of the arc,
      // then it dissolves into the band.
      final alpha = f <= 0.53
          ? (f / 0.05).clamp(0.35, 1.0)
          : (1 - (f - 0.53) / 0.19).clamp(0.04, 1.0);
      final threshold = (f - thresholdFraction).abs() < 0.5 / _spokes;

      canvas.drawLine(
        _polar(c, r * 0.875, a),
        _polar(c, r * 0.928, a),
        Paint()
          ..strokeWidth = r * 0.011
          ..color = threshold
              ? _marker
              : palette.dialTick.withValues(alpha: alpha),
      );
    }
  }

  /// Hairline rim. Sliced up so the colour can follow the vertical gradient of
  /// the mock and still fade out at both ends of the arc - a shader plus an
  /// alpha would need two passes, this is cheaper.
  void _hairline(Canvas canvas, Offset c, double r) {
    final rect = Rect.fromCircle(center: c, radius: r * 0.993);
    const slices = 96;

    for (var i = 0; i < slices; i++) {
      final f = i / slices;
      final a = _angleAt(f);
      final height = (math.sin(a) + 1) / 2; // 0 at the top, 1 at the bottom
      final edge = (math.min(f, 1 - f) / 0.055).clamp(0.0, 1.0);

      canvas.drawArc(
        rect,
        a,
        _sweep / slices + 0.006,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.0085
          ..color = Color.lerp(
            palette.dialRing[0],
            palette.dialRing[1],
            height,
          )!.withValues(alpha: edge),
      );
    }
  }

  /// The printed scale. The mock does not sit these on the arc - the middle
  /// numbers are pulled onto the horizontal / vertical axes of the dial and the
  /// two end numbers drop below and follow the curve. Reproduced as-is.
  void _numbers(Canvas canvas, Offset c, double r) {
    for (final (label, f) in ticks) {
      final edge = f <= 0.001 || f >= 0.999;
      final a = edge
          ? _deg(f < 0.5 ? 119.5 : 60.2)
          : _deg(180 + (f - 0.25) / 0.5 * 180);
      _label(
        canvas,
        '$label',
        _polar(c, r * (edge ? 0.868 : 0.755), a),
        AppTextStyles.dialLabel.copyWith(fontSize: r * 0.076),
        rotation: edge ? a - math.pi / 2 : 0,
      );
    }
  }

  double _deg(double d) => d * math.pi / 180;

  void _threshold(Canvas canvas, Offset c, double r) {
    final a = _angleAt(thresholdFraction);
    final tip = _polar(c, r * 0.868, a);
    final l = _polar(c, r * 0.965, a - 0.048);
    final rr = _polar(c, r * 0.965, a + 0.048);

    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(l.dx, l.dy)
        ..lineTo(rr.dx, rr.dy)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFFE9F58B), _marker],
        ).createShader(Rect.fromCircle(center: tip, radius: r * 0.1)),
    );

    _label(
      canvas,
      thresholdLabel,
      _polar(c, r * 0.755, a),
      AppTextStyles.dialLabel.copyWith(color: _marker, fontSize: r * 0.080),
    );
  }

  /// Thin white pointer. The mock never lets it touch the percentage, so the
  /// heel is pushed out to clear the text box whichever way the needle points -
  /// a horizontal needle needs a lot more clearance than a vertical one.
  void _needle(Canvas canvas, Offset c, double r) {
    final a = _angleAt(fraction);
    const halfW = 0.40;
    const halfH = 0.17;
    final cos = math.cos(a).abs();
    final sin = math.sin(a).abs();
    final clearance = math.min(
      cos < 1e-3 ? double.infinity : halfW / cos,
      sin < 1e-3 ? double.infinity : halfH / sin,
    );
    final heelFraction = math.max(0.345, clearance + 0.035);

    final tip = _polar(c, r * 0.775, a);
    final heel = _polar(c, r * heelFraction, a);

    canvas
      ..drawLine(
        tip,
        heel,
        Paint()
          ..strokeWidth = r * 0.018
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawLine(
        tip,
        heel,
        Paint()
          ..strokeWidth = r * 0.0115
          ..strokeCap = StrokeCap.square
          ..color = Colors.white,
      );
  }

  void _label(
    Canvas canvas,
    String value,
    Offset center,
    TextStyle style, {
    double rotation = 0,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (rotation != 0) canvas.rotate(rotation);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.fraction != fraction ||
      old.glow != glow ||
      old.palette != palette ||
      old.ticks != ticks ||
      old.thresholdFraction != thresholdFraction;
}
