import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/organ_palette.dart';

/// The thin curve that runs under the dial like a planet edge. Purely
/// decorative, but the frame looks empty without it.
///
/// In the Figma it is a circle roughly twice the width of the phone with only
/// the very top of it visible, glowing hot in the middle and dying out towards
/// both sides.
class HorizonArc extends StatefulWidget {
  const HorizonArc({this.height = 44, super.key});

  final double height;

  @override
  State<HorizonArc> createState() => _HorizonArcState();
}

class _HorizonArcState extends State<HorizonArc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _in,
        builder: (context, _) => CustomPaint(
          painter: _HorizonPainter(
            hot: palette.dialBar,
            cool: palette.accent,
            reveal: Curves.easeOutCubic.transform(_in.value),
          ),
        ),
      ),
    );
  }
}

class _HorizonPainter extends CustomPainter {
  const _HorizonPainter({
    required this.hot,
    required this.cool,
    required this.reveal,
  });

  final Color hot;
  final Color cool;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    // Circle wide enough that only a shallow cap of it shows.
    final r = size.width * 0.72;
    final centre = Offset(size.width / 2, r + 2);
    final rect = Rect.fromCircle(center: centre, radius: r);

    final half = math.asin((size.width * 0.315) / r) * reveal;
    final shader = LinearGradient(
      colors: [
        cool.withValues(alpha: 0),
        cool.withValues(alpha: 0.55),
        hot,
        cool.withValues(alpha: 0.55),
        cool.withValues(alpha: 0),
      ],
      stops: const [0, 0.22, 0.5, 0.78, 1],
    ).createShader(rect);

    canvas
      ..drawArc(
        rect,
        -math.pi / 2 - half,
        half * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..shader = shader
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      )
      ..drawArc(
        rect,
        -math.pi / 2 - half,
        half * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..shader = shader,
      );
  }

  @override
  bool shouldRepaint(_HorizonPainter old) =>
      old.hot != hot || old.cool != cool || old.reveal != reveal;
}
