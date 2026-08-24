import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/insight_marker.dart';

/// One of the bordered notes floating next to the organ.
class InsightCallout extends StatelessWidget {
  const InsightCallout({
    required this.marker,
    required this.onAction,
    this.maxWidth = 140,
    super.key,
  });

  final InsightMarker marker;
  final VoidCallback onAction;
  final double maxWidth;

  Color get _accent => switch (marker.tone) {
    InsightTone.positive => const Color(0xFF3DDC5B),
    InsightTone.caution => AppColors.warn,
    InsightTone.negative => const Color(0xFFE4574C),
  };

  @override
  Widget build(BuildContext context) {
    final accent = _accent;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: marker.hasAction ? onAction : null,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent, width: 1.4),
              color: Colors.black.withValues(alpha: 0.62),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.22),
                  blurRadius: 16,
                  spreadRadius: -6,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(marker.message, style: AppTextStyles.calloutText),
                if (marker.hasAction) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          marker.actionLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.link.copyWith(color: accent),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Space Mono has no arrow glyph, so it is drawn.
                      CustomPaint(
                        size: const Size(11, 8),
                        painter: _Arrow(accent),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends CustomPainter {
  const _Arrow(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    canvas
      ..drawLine(Offset(0, y), Offset(size.width, y), paint)
      ..drawPath(
        Path()
          ..moveTo(size.width - y, 0)
          ..lineTo(size.width, y)
          ..lineTo(size.width - y, size.height),
        paint,
      );
  }

  @override
  bool shouldRepaint(_Arrow old) => old.color != color;
}

/// The glowing dot that sits on the organ itself.
class MarkerDot extends StatelessWidget {
  const MarkerDot({required this.color, this.size = 8, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: SizedBox(
        width: size * 3.6,
        height: size * 3.6,
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.75), blurRadius: 7),
                BoxShadow(
                  color: color.withValues(alpha: 0.18),
                  blurRadius: 22,
                  spreadRadius: 7,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
