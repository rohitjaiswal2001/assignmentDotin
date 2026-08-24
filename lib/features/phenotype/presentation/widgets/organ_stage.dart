import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/pulse.dart';
import '../../domain/entities/insight_marker.dart';
import 'holo_platform.dart';
import 'insight_callout.dart';

/// Hero area of the screen: the 3D organ breathing on top of the pedestal with
/// the annotation notes pinned around it.
class OrganStage extends StatelessWidget {
  const OrganStage({
    required this.imagePath,
    required this.markers,
    required this.heroTag,
    required this.onMarkerTap,
    this.heroScale = 0.96,
    this.tall = false,
    super.key,
  });

  final String imagePath;
  final List<InsightMarker> markers;
  final String heroTag;
  final ValueChanged<InsightMarker> onMarkerTap;

  /// Hero art height as a fraction of the organ box.
  final double heroScale;

  /// The whole-body figure needs a lot more vertical room than an organ.
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);
    final height = tall ? 480.0 : 392.0;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Notes in the mock are a fixed slab pinned next to their dot, not
          // flush with the screen edge.
          final calloutWidth = (width * 0.335).clamp(118.0, 140.0);

          // The hero only occupies the upper part, the pedestal takes the rest.
          final organBox = height * (tall ? 0.80 : 0.76);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(
                  child: Pulse(
                    period: const Duration(milliseconds: 3400),
                    builder: (context, t, child) => Transform.translate(
                      offset: Offset(0, -3 * t),
                      child: Opacity(opacity: 0.85 + 0.15 * t, child: child),
                    ),
                    child: HoloPlatform(
                      width: width * 0.585,
                      accent: palette.accent,
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: organBox,
                child: Center(
                  child: Pulse(
                    // Roughly a resting heart rate, looks alive without being
                    // distracting.
                    period: const Duration(milliseconds: 1150),
                    builder: (context, t, child) =>
                        Transform.scale(scale: 1 + 0.022 * t, child: child),
                    child: Hero(
                      tag: heroTag,
                      child: Image.asset(
                        imagePath,
                        height: organBox * heroScale,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),
                ),
              ),

              for (final marker in markers) ...[
                Positioned(
                  left: marker.anchorX * width - 14.4,
                  top: marker.anchorY * organBox - 14.4,
                  child: MarkerDot(color: _dotColor(marker.tone)),
                ),
                Positioned(
                  left: _calloutLeft(marker, width, calloutWidth),
                  top: (marker.anchorY * organBox - 26).clamp(0.0, height - 96),
                  width: calloutWidth,
                  child: _FloatIn(
                    fromLeft: marker.anchorX < 0.5,
                    child: InsightCallout(
                      marker: marker,
                      maxWidth: calloutWidth,
                      onAction: () => onMarkerTap(marker),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Sits the note just beside its dot, then keeps it on screen.
  static double _calloutLeft(
    InsightMarker marker,
    double width,
    double calloutWidth,
  ) {
    final dot = marker.anchorX * width;
    final left = marker.anchorX >= 0.5 ? dot + 9 : dot - 7 - calloutWidth;
    return left.clamp(10.0, width - calloutWidth - 10);
  }

  static Color _dotColor(InsightTone tone) => switch (tone) {
    InsightTone.positive => const Color(0xFF3DDC5B),
    InsightTone.caution => const Color(0xFFF2A33C),
    InsightTone.negative => const Color(0xFFE4574C),
  };
}

/// Slides the note in from whichever edge it is pinned to.
class _FloatIn extends StatelessWidget {
  const _FloatIn({required this.child, required this.fromLeft});

  final Widget child;
  final bool fromLeft;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      curve: AppMotion.emphasised,
      builder: (context, t, inner) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset((fromLeft ? -28 : 28) * (1 - t), 0),
          child: inner,
        ),
      ),
      child: child,
    );
  }
}
