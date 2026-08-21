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
    this.maxWidth = 190,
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
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: accent, width: 1.1),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black.withValues(alpha: 0.72),
                  accent.withValues(alpha: 0.10),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.20),
                  blurRadius: 14,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(marker.message, style: AppTextStyles.calloutText),
                if (marker.hasAction) ...[
                  const SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        marker.actionLabel!,
                        style: AppTextStyles.link.copyWith(color: accent),
                      ),
                      const SizedBox(width: 3),
                      Icon(Icons.arrow_right_alt, size: 14, color: accent),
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

/// The glowing dot that sits on the organ itself.
class MarkerDot extends StatelessWidget {
  const MarkerDot({required this.color, this.size = 9, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 10),
          ],
        ),
      ),
    );
  }
}
