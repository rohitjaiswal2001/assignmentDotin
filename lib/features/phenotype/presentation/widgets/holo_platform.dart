import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The sci-fi pedestal the organ floats on. Everything is drawn as squashed
/// circles so it reads as a disc lying flat instead of a flat ring.
class HoloPlatform extends StatefulWidget {
  const HoloPlatform({this.width = 230, this.accent, super.key});

  final double width;

  /// A hint of the organ colour bleeds into the rim.
  final Color? accent;

  @override
  State<HoloPlatform> createState() => _HoloPlatformState();
}

class _HoloPlatformState extends State<HoloPlatform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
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
      height: widget.width * 0.42,
      child: AnimatedBuilder(
        animation: _spin,
        builder: (context, _) {
          return CustomPaint(
            painter: _PlatformPainter(
              phase: _spin.value,
              accent: widget.accent,
            ),
          );
        },
      ),
    );
  }
}

class _PlatformPainter extends CustomPainter {
  const _PlatformPainter({required this.phase, this.accent});

  final double phase;
  final Color? accent;

  static const Color _deepBlue = Color(0xFF0B2E86);
  static const Color _blue = Color(0xFF1E62E0);
  static const Color _brightBlue = Color(0xFF49B7FF);
  static const Color _amber = Color(0xFFF3A63C);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rx = size.width / 2;
    final ry = size.height / 2;

    Rect ring(double f) =>
        Rect.fromCenter(center: center, width: rx * 2 * f, height: ry * 2 * f);

    // Soft light spilling out from under the disc.
    canvas.drawOval(
      ring(1.25),
      Paint()
        ..shader = RadialGradient(
          colors: [
            _blue.withValues(alpha: 0.32),
            _blue.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const [0, 0.6, 1],
        ).createShader(ring(1.25))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // Outer rim.
    canvas
      ..drawOval(
        ring(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.075
          ..color = _deepBlue,
      )
      ..drawOval(
        ring(0.955),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.03
          ..color = _blue.withValues(alpha: 0.85),
      );

    _drawSegments(canvas, size, center, rx, ry);

    // Rotating amber arc, the one bright accent on the pedestal.
    final amberRect = ring(0.62);
    canvas.drawArc(
      amberRect,
      phase * 2 * math.pi,
      math.pi * 1.15,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.height * 0.045
        ..shader = SweepGradient(
          colors: [
            _amber.withValues(alpha: 0),
            accent ?? _amber,
            _amber,
            _amber.withValues(alpha: 0),
          ],
          stops: const [0, 0.35, 0.7, 1],
          transform: GradientRotation(phase * 2 * math.pi),
        ).createShader(amberRect),
    );

    // Inner glass + core glow.
    canvas
      ..drawOval(
        ring(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * 0.05
          ..color = _brightBlue.withValues(alpha: 0.75),
      )
      ..drawOval(
        ring(0.34),
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.95),
              _brightBlue.withValues(alpha: 0.85),
              _blue.withValues(alpha: 0.5),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(ring(0.34)),
      )
      ..drawOval(
        ring(0.34),
        Paint()
          ..color = _brightBlue.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
  }

  /// Dashes + a few dots on the outer band, they rotate slowly.
  void _drawSegments(
    Canvas canvas,
    Size size,
    Offset center,
    double rx,
    double ry,
  ) {
    const count = 44;
    final dash = Paint()
      ..color = _brightBlue.withValues(alpha: 0.55)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.85);

    for (var i = 0; i < count; i++) {
      final a = (i / count) * 2 * math.pi + phase * 2 * math.pi;
      final outer = Offset(
        center.dx + math.cos(a) * rx * 0.9,
        center.dy + math.sin(a) * ry * 0.9,
      );
      final inner = Offset(
        center.dx + math.cos(a) * rx * 0.76,
        center.dy + math.sin(a) * ry * 0.76,
      );
      canvas.drawLine(inner, outer, dash);

      if (i % 11 == 0) {
        canvas.drawCircle(
          Offset.lerp(inner, outer, 0.5)!,
          1.6,
          dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PlatformPainter old) =>
      old.phase != phase || old.accent != accent;
}
