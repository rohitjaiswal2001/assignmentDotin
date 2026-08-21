import 'package:flutter/material.dart';

/// Slow breathing loop. Wraps the organ image and the platform glow so the
/// stage never looks completely static.
class Pulse extends StatefulWidget {
  const Pulse({
    required this.builder,
    this.period = const Duration(milliseconds: 2600),
    this.child,
    super.key,
  });

  final Duration period;
  final Widget? child;

  /// t goes 0 -> 1 -> 0 forever.
  final Widget Function(BuildContext context, double t, Widget? child) builder;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  )..repeat(reverse: true);

  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) => widget.builder(context, _t.value, child),
      child: widget.child,
    );
  }
}
