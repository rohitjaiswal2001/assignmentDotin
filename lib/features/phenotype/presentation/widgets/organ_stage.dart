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
    this.height = 330,
    super.key,
  });

  final String imagePath;
  final List<InsightMarker> markers;
  final String heroTag;
  final ValueChanged<InsightMarker> onMarkerTap;

  /// Hero art height as a fraction of the organ box.
  final double heroScale;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final calloutWidth = (width * 0.44).clamp(140.0, 200.0);

          // The organ only occupies the upper part, the pedestal takes the rest.
          final organBox = height * 0.70;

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
                      width: width * 0.62,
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
                    builder: (context, t, child) => Transform.scale(
                      scale: 1 + 0.022 * t,
                      child: child,
                    ),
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

              // Connector lines sit behind the notes but above the organ.
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ConnectorPainter(
                      markers: markers,
                      organHeight: organBox,
                      calloutWidth: calloutWidth,
                    ),
                  ),
                ),
              ),

              for (final marker in markers) ...[
                Positioned(
                  left: marker.anchorX * width - 4.5,
                  top: marker.anchorY * organBox - 4.5,
                  child: MarkerDot(color: _dotColor(marker.tone)),
                ),
                Positioned(
                  left: marker.anchorX >= 0.5 ? null : 0,
                  right: marker.anchorX >= 0.5 ? 0 : null,
                  top: (marker.anchorY * organBox - 34).clamp(
                    0.0,
                    height - 96,
                  ),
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

class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter({
    required this.markers,
    required this.organHeight,
    required this.calloutWidth,
  });

  final List<InsightMarker> markers;
  final double organHeight;
  final double calloutWidth;

  @override
  void paint(Canvas canvas, Size size) {
    for (final marker in markers) {
      final dot = Offset(
        marker.anchorX * size.width,
        marker.anchorY * organHeight,
      );
      final onRight = marker.anchorX >= 0.5;
      final edgeX = onRight ? size.width - calloutWidth : calloutWidth;

      // Nothing to draw when the note already overlaps its dot.
      if ((onRight && edgeX >= dot.dx) || (!onRight && edgeX <= dot.dx)) {
        continue;
      }

      final color = OrganStage._dotColor(marker.tone).withValues(alpha: 0.55);
      canvas.drawLine(
        dot,
        Offset(edgeX, dot.dy),
        Paint()
          ..color = color
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.markers != markers ||
      old.organHeight != organHeight ||
      old.calloutWidth != calloutWidth;
}
