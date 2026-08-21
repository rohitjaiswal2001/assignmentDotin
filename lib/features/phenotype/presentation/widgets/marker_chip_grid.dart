import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../domain/entities/marker_chip.dart';

enum ChipKind { strength, weakness }

/// "Strengths :" / "Weakness :" - a 3 column grid of tiny bordered pills.
class MarkerChipGrid extends StatelessWidget {
  const MarkerChipGrid({
    required this.title,
    required this.chips,
    required this.kind,
    super.key,
  });

  final String title;
  final List<MarkerChip> chips;
  final ChipKind kind;

  Color get _accent =>
      kind == ChipKind.strength ? AppColors.goodSoft : AppColors.badSoft;

  Color get _border => kind == ChipKind.strength
      ? const Color(0xFF2E7D43)
      : const Color(0xFF7A2B26);

  Color get _fill => kind == ChipKind.strength
      ? const Color(0xFF0E2416)
      : const Color(0xFF2A0E0C);

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(title, align: TextAlign.left, fontSize: 20),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 10.0;
            final itemWidth = (constraints.maxWidth - spacing * 2) / 3;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (var i = 0; i < chips.length; i++)
                  SizedBox(
                    width: itemWidth,
                    child: Reveal.staggered(
                      index: i,
                      offset: 12,
                      child: _Chip(
                        chip: chips[i],
                        accent: _accent,
                        border: _border,
                        fill: _fill,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.chip,
    required this.accent,
    required this.border,
    required this.fill,
  });

  final MarkerChip chip;
  final Color accent;
  final Color border;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            chip.value,
            style: AppTextStyles.chipValue.copyWith(color: accent),
          ),
          const SizedBox(height: 2),
          Text(
            chip.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.chipLabel,
          ),
        ],
      ),
    );
  }
}
