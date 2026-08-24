import 'package:flutter/material.dart';

import '../constants/app_motion.dart';
import '../theme/organ_palette.dart';

/// Page background. A vertical gradient carries the base tone and the glow
/// texture from the Figma export sits on top of it, breathing very slowly so
/// the screen never feels like a flat picture.
class AmbientBackdrop extends StatefulWidget {
  const AmbientBackdrop({
    required this.palette,
    required this.child,
    this.glowAlignment = const Alignment(0, -0.55),
    this.glowScale = 1.35,
    this.glowHeightFactor = 0.72,
    this.dimBottom = false,
    this.softGlow = false,
    super.key,
  });

  final OrganPalette palette;
  final Widget child;
  final Alignment glowAlignment;
  final double glowScale;
  final double glowHeightFactor;

  /// Keeps the lower half of the page black - the detail screen in the mock
  /// only has light at the top.
  final bool dimBottom;

  /// Paints a plain haze instead of the photographic glow plate. The detail
  /// screen wants a clean pool of light, not the swirl.
  final bool softGlow;

  @override
  State<AmbientBackdrop> createState() => _AmbientBackdropState();
}

class _AmbientBackdropState extends State<AmbientBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;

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
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _drift,
                builder: (context, child) {
                  final t = Curves.easeInOut.transform(_drift.value);
                  return Transform.scale(
                    scale: widget.glowScale + 0.06 * t,
                    alignment: widget.glowAlignment,
                    child: Opacity(opacity: 0.62 + 0.16 * t, child: child),
                  );
                },
                child: widget.softGlow
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: widget.glowAlignment,
                            radius: 0.95,
                            colors: [
                              palette.accent.withValues(alpha: 0.55),
                              palette.glow.withValues(alpha: 0.30),
                              Colors.transparent,
                            ],
                            stops: const [0, 0.45, 1],
                          ),
                        ),
                      )
                    : AnimatedSwitcher(
                        duration: AppMotion.slow,
                        child: Align(
                          key: ValueKey(palette.glowAsset),
                          alignment: widget.glowAlignment,
                          child: FractionallySizedBox(
                            widthFactor: 1,
                            heightFactor: widget.glowHeightFactor,
                            // Alpha was baked from the plate's luminance at
                            // export time, so a plain draw reads as added light.
                            child: Image.asset(
                              palette.glowAsset,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          if (widget.dimBottom)
            const Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xFF000000)],
                    ),
                  ),
                ),
              ),
            ),
          widget.child,
        ],
      ),
    );
  }
}
