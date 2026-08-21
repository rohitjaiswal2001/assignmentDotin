import 'package:flutter/material.dart';

import '../constants/app_motion.dart';

/// Counts up to [value] once it is built and re-animates whenever the value
/// changes. Used by the gauge and by the risk rows.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    required this.value,
    required this.style,
    this.fractionDigits = 0,
    this.suffix = '',
    this.duration = AppMotion.gauge,
    this.curve = AppMotion.emphasised,
    super.key,
  });

  final double value;
  final TextStyle style;
  final int fractionDigits;
  final String suffix;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: curve,
      builder: (context, v, _) {
        return Text(
          '${v.toStringAsFixed(fractionDigits)}$suffix',
          style: style,
        );
      },
    );
  }
}
