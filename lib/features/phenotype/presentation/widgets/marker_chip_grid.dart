import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/reveal.dart';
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

  Color get _accent => kind == ChipKind.strength
      ? const Color(0xFF35D26A)
      : const Color(0xFFF2451D);

  Color get _border => kind == ChipKind.strength
      ? const Color(0xFF2E9E4E)
      : const Color(0xFFB6301A);

  Color get _fill => kind == ChipKind.strength
      ? const Color(0xFF06170D)
      : const Color(0xFF1A0703);

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.groupLabel),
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
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: border.withValues(alpha: 0.35),
            blurRadius: 12,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            chip.value,
            style: AppTextStyles.chipValue.copyWith(color: accent),
          ),
          const SizedBox(height: 3),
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
