import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../cubit/phenotype_cubit.dart';

/// Genotype / Phenotype pill at the top of the screen. The selected half slides
/// instead of just changing colour, feels much nicer on device.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({required this.mode, required this.onChanged, super.key});

  final ViewMode mode;
  final ValueChanged<ViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);
    final modes = ViewMode.values;
    final selectedIndex = modes.indexOf(mode);

    return Center(
      child: Container(
        height: 40,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFF15171A),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.hairline),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Both labels get the same width, keeps the sliding pill honest.
            final slotWidth = (constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 240) /
                modes.length;

            return Stack(
              children: [
                AnimatedAlign(
                  alignment: Alignment(
                    modes.length == 1
                        ? 0
                        : -1 + (2 * selectedIndex / (modes.length - 1)),
                    0,
                  ),
                  duration: AppMotion.normal,
                  curve: AppMotion.emphasised,
                  child: Container(
                    width: slotWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        colors: [
                          palette.accent.withValues(alpha: 0.95),
                          palette.accent.withValues(alpha: 0.62),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.accent.withValues(alpha: 0.35),
                          blurRadius: 16,
                          spreadRadius: -2,
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final m in modes)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onChanged(m),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: AppMotion.quick,
                              style: AppTextStyles.bodyStrong.copyWith(
                                fontSize: 13,
                                color: m == mode
                                    ? Colors.white
                                    : AppColors.textMuted,
                              ),
                              child: Text(m.label),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
