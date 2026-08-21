import 'package:flutter/material.dart';

import '../constants/app_motion.dart';

/// Fade + slide entrance used by pretty much every section on the screen.
///
/// The phenotype page builds its sections lazily through a sliver builder, so
/// mounting the widget is effectively "it just scrolled into view" - which is
/// exactly when we want the animation to fire.
class Reveal extends StatefulWidget {
  const Reveal({
    required this.child,
    this.delay = Duration.zero,
    this.offset = 26,
    this.duration = AppMotion.slow,
    this.scaleFrom = 1,
    super.key,
  });

   Reveal.staggered({
    required this.child,
    required int index,
    this.offset = 26,
    this.duration = AppMotion.slow,
    this.scaleFrom = 1,
    super.key,
  }) : delay = Duration(milliseconds: 70 * index);

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// How far down the child starts, in logical pixels.
  final double offset;

  /// Set below 1 to get a subtle "pop" while fading in.
  final double scaleFrom;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.emphasised,
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - t)),
            child: widget.scaleFrom == 1
                ? child
                : Transform.scale(
                    scale: widget.scaleFrom + (1 - widget.scaleFrom) * t,
                    child: child,
                  ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
