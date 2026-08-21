import 'package:flutter/material.dart';

import '../constants/app_motion.dart';
import '../theme/organ_palette.dart';

/// Page background: a vertical gradient plus a soft blob of light near the top
/// that drifts a little. Switching organs cross fades the whole thing.
class AmbientBackdrop extends StatelessWidget {
  const AmbientBackdrop({
    required this.palette,
    required this.child,
    this.glowAlignment = const Alignment(0, -0.62),
    super.key,
  });

  final OrganPalette palette;
  final Widget child;
  final Alignment glowAlignment;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      // A key change restarts the tween, which is what gives us the cross fade
      // when the selected organ changes.
      key: ValueKey(palette.accent),
      tween: Tween(begin: 0.86, end: 1),
      duration: AppMotion.slow,
      curve: Curves.easeOut,
      builder: (context, t, inner) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: palette.backdrop,
              stops: const [0, 0.42, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: glowAlignment,
                        radius: 0.95,
                        colors: [
                          palette.glow.withValues(alpha: 0.55),
                          palette.glow.withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                        stops: const [0, 0.45, 1],
                      ),
                    ),
                  ),
                ),
              ),
              inner!,
            ],
          ),
        );
      },
      child: child,
    );
  }
}
