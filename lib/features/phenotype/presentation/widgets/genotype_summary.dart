import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/animated_counter.dart';
import '../../../../core/widgets/gradient_border_card.dart';
import '../../domain/entities/organ_report.dart';

/// Compact card shown on the Genotype tab. The organ stage is a phenotype
/// (observed) thing, so on the genotype side we lead with the inherited risk
/// numbers instead and keep the organ as a small thumbnail.
class GenotypeSummary extends StatelessWidget {
  const GenotypeSummary({required this.report, super.key});

  final OrganReport report;

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);

    return GradientBorderCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      borderColors: [
        palette.accent.withValues(alpha: 0.5),
        palette.accent.withValues(alpha: 0.1),
      ],
      fill: LinearGradient(
        colors: [
          palette.accent.withValues(alpha: 0.12),
          Colors.black.withValues(alpha: 0.4),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  palette.glow.withValues(alpha: 0.7),
                  Colors.transparent,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Image.asset(
                report.heroImagePath,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Inherited risk profile',
                  style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 3),
                Text(
                  report.score.title,
                  style: AppTextStyles.bodyStrong.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AnimatedCounter(
                      value: report.score.percent,
                      suffix: '%',
                      style: AppTextStyles.readout.copyWith(
                        color: palette.accentSoft,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        report.score.isConcerning
                            ? 'above reference'
                            : 'within reference',
                        style: AppTextStyles.caption.copyWith(
                          color: report.score.isConcerning
                              ? AppColors.warn
                              : AppColors.good,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
