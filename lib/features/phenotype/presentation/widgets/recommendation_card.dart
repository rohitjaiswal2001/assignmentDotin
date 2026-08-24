import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/gradient_border_card.dart';
import '../../domain/entities/recommendation.dart';

/// The long advice card. Bullets fade in one after the other, which makes a
/// wall of text feel a lot less heavy.
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({required this.recommendation, super.key});

  final Recommendation recommendation;

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);

    return GradientBorderCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
      borderColors: [
        palette.accent.withValues(alpha: 0.55),
        palette.accent.withValues(alpha: 0.12),
        palette.accentSoft.withValues(alpha: 0.35),
      ],
      fill: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: palette.cardTint,
        stops: const [0, 0.55, 1],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(recommendation.headline, style: AppTextStyles.cardHeading),
          const SizedBox(height: 14),
          for (var i = 0; i < recommendation.bullets.length; i++)
            _Bullet(
              index: i,
              numbered: recommendation.numbered,
              text: recommendation.bullets[i],
              accent: palette.accentSoft,
            ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({
    required this.index,
    required this.numbered,
    required this.text,
    required this.accent,
  });

  final int index;
  final bool numbered;
  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.normal,
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(10 * (1 - t), 0),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: numbered ? 22 : 16,
              child: numbered
                  ? Text(
                      '${index + 1}.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.only(top: 7, left: 4),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
            ),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.body.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
