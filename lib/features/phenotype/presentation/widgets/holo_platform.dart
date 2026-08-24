import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The sci-fi pedestal the organ floats on.
///
/// It is a stack of squashed circles, each one lifted a little higher than the
/// one outside it, which is what gives the tiered "landing pad" look from the
/// mock. Radii are fractions of the outer rim so the whole thing scales off
/// [width].
class HoloPlatform extends StatefulWidget {
  const HoloPlatform({this.width = 236, this.accent, super.key});

  final double width;

  /// A hint of the organ colour bleeds into the rotating arc.
  final Color? accent;

  @override
  State<HoloPlatform> createState() => _HoloPlatformState();
}

class _HoloPlatformState extends State<HoloPlatform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.width * 0.52,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _spin,
          builder: (context, _) => CustomPaint(
            painter: _PlatformPainter(
              phase: _spin.value,
              accent: widget.accent,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlatformPainter extends CustomPainter {
  const _PlatformPainter({required this.phase, this.accent});

  final double phase;
  final Color? accent;

  static const Color _rim = Color(0xFF1E5FE0);
  static const Color _rimDeep = Color(0xFF0A2E7A);
  static const Color _plate = Color(0xFF0F74F9);
  static const Color _navy = Color(0xFF164BA6);
  static const Color _cyan = Color(0xFF19B8FA);
  static const Color _amber = Color(0xFFF6B36A);
  static const Color _well = Color(0xFF0B1020);

  @override
  void paint(Canvas canvas, Size size) {
    final rx = size.width / 2;
    final ry = rx * 0.345;
    final base = Offset(size.width / 2, size.height - ry - 2);
    final lift = ry * 1.25;

    /// Each tier sits a bit higher than the one around it.
    Rect tier(double f) => Rect.fromCenter(
      center: Offset(
        base.dx,
        base.dy - lift * math.pow((1 - f).clamp(0.0, 1.0), 1.7),
      ),
      width: rx * 2 * f,
      height: ry * 2 * f,
    );

    _spill(canvas, tier(1.18));
    _outerRim(canvas, tier(1.0), ry);
    _dotBand(canvas, tier(0.87), ry);
    _plateRing(canvas, tier(0.69), ry);
    _deck(canvas, tier(0.60), ry);
    _amberArc(canvas, tier(0.46), ry);
    _dome(canvas, tier(0.30), ry);
  }

  void _spill(Canvas canvas, Rect r) {
    canvas.drawOval(
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _rim.withValues(alpha: 0.34),
            _rim.withValues(alpha: 0.06),
            Colors.transparent,
          ],
          stops: const [0, 0.62, 1],
        ).createShader(r)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
  }

  void _outerRim(Canvas canvas, Rect r, double ry) {
    canvas
      ..drawOval(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ry * 0.19
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: const [_rim, _rimDeep, _rim],
          ).createShader(r),
      )
      // dark well the inner tiers sit in
      ..drawOval(r.deflate(ry * 0.16), Paint()..color = _well);
  }

  /// Ring of little white markers, slowly turning.
  void _dotBand(Canvas canvas, Rect r, double ry) {
    const count = 20;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (var i = 0; i < count; i++) {
      final a = (i / count + phase) * 2 * math.pi;
      final p = Offset(
        r.center.dx + math.cos(a) * r.width / 2,
        r.center.dy + math.sin(a) * r.height / 2,
      );
      // Markers on the far side read smaller because of the perspective.
      final depth = 0.55 + 0.45 * ((math.sin(a) + 1) / 2);
      canvas.drawCircle(p, ry * 0.055 * depth, paint);
    }
  }

  /// Bright blue ring cut into wedges.
  void _plateRing(Canvas canvas, Rect r, double ry) {
    canvas.drawOval(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ry * 0.30
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_plate, _cyan, _plate],
        ).createShader(r),
    );

    const wedges = 24;
    final gap = Paint()
      ..color = _well
      ..strokeWidth = ry * 0.09
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < wedges; i++) {
      final a = (i / wedges + phase) * 2 * math.pi;
      canvas.drawLine(
        Offset(
          r.center.dx + math.cos(a) * r.width * 0.42,
          r.center.dy + math.sin(a) * r.height * 0.42,
        ),
        Offset(
          r.center.dx + math.cos(a) * r.width * 0.60,
          r.center.dy + math.sin(a) * r.height * 0.60,
        ),
        gap,
      );
    }
  }

  /// Navy deck with the pale radial hatching.
  void _deck(Canvas canvas, Rect r, double ry) {
    canvas.drawOval(r, Paint()..color = _navy);

    const count = 36;
    final tick = Paint()
      ..color = const Color(0xFFAFD6FC).withValues(alpha: 0.85)
      ..strokeWidth = ry * 0.05
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final a = (i / count - phase) * 2 * math.pi;
      canvas.drawLine(
        Offset(
          r.center.dx + math.cos(a) * r.width * 0.30,
          r.center.dy + math.sin(a) * r.height * 0.30,
        ),
        Offset(
          r.center.dx + math.cos(a) * r.width * 0.45,
          r.center.dy + math.sin(a) * r.height * 0.45,
        ),
        tick,
      );
    }

    canvas.drawOval(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ry * 0.10
        ..color = _cyan.withValues(alpha: 0.8),
    );
  }

  /// The one warm accent on an otherwise blue pedestal.
  void _amberArc(Canvas canvas, Rect r, double ry) {
    canvas.drawArc(
      r,
      phase * 2 * math.pi,
      math.pi * 1.05,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = ry * 0.16
        ..shader = SweepGradient(
          colors: [
            _amber.withValues(alpha: 0),
            accent ?? _amber,
            _amber,
            _amber.withValues(alpha: 0),
          ],
          stops: const [0, 0.3, 0.68, 1],
          transform: GradientRotation(phase * 2 * math.pi),
        ).createShader(r),
    );
  }

  /// Frosted dome in the middle - this is what the organ appears to sit on.
  void _dome(Canvas canvas, Rect r, double ry) {
    final glass = r.inflate(ry * 0.9);
    canvas
      ..drawOval(
        glass,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.55),
              const Color(0xFF8FD8FF).withValues(alpha: 0.22),
              Colors.transparent,
            ],
            stops: const [0, 0.6, 1],
          ).createShader(glass),
      )
      ..drawOval(
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.2, -0.5),
            colors: const [
              Color(0xFFFFFFFF),
              Color(0xFFCFF0FF),
              Color(0xFF7FD2F5),
            ],
            stops: const [0, 0.45, 1],
          ).createShader(r),
      )
      ..drawOval(
        r.inflate(ry * 0.2),
        Paint()
          ..color = const Color(0xFFB6E8FF).withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
  }

  @override
  bool shouldRepaint(_PlatformPainter old) =>
      old.phase != phase || old.accent != accent;
}
