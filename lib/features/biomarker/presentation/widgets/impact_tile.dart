import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/badge_mark.dart';
import '../../domain/entities/biomarker_detail.dart';

/// Accordion row of "Parameters that are generally impacted by ...".
class ImpactTile extends StatelessWidget {
  const ImpactTile({
    required this.factor,
    required this.expanded,
    required this.onTap,
    super.key,
  });

  final ImpactFactor factor;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(13, 13, 14, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1D1B18), Color(0xFF0E0E0E)],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BadgeMark(
                  color: Color(0xFFE9A23B),
                  size: 40,
                  plate: Color(0xFF2A2521),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(factor.title, style: AppTextStyles.rowTitle),
                      AnimatedCrossFade(
                        duration: AppMotion.normal,
                        sizeCurve: AppMotion.emphasised,
                        crossFadeState: expanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            factor.detail,
                            style: AppTextStyles.caption.copyWith(height: 1.45),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 8),
                  child: AnimatedRotation(
                    turns: expanded ? 0 : 0.5,
                    duration: AppMotion.quick,
                    child: CustomPaint(
                      size: const Size(17, 11),
                      painter: const _Caret(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Solid triangle, the mock uses a filled caret rather than a chevron.
class _Caret extends CustomPainter {
  const _Caret();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = AppColors.textMuted,
    );
  }

  @override
  bool shouldRepaint(_Caret old) => false;
}
