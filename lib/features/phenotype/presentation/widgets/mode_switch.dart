import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../cubit/phenotype_cubit.dart';

/// Genotype / Phenotype pill. Neutral greys on purpose - the mock keeps the
/// organ colour out of this control so it never competes with the artwork.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({required this.mode, required this.onChanged, super.key});

  final ViewMode mode;
  final ValueChanged<ViewMode> onChanged;

  static const Color _track = Color(0xFF0B0B0C);
  static const Color _thumb = Color(0xFF2E2E30);

  @override
  Widget build(BuildContext context) {
    final modes = ViewMode.values;
    final selected = modes.indexOf(mode);

    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: _track,
        borderRadius: BorderRadius.circular(21),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = constraints.maxWidth / modes.length;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: AppMotion.normal,
                curve: AppMotion.emphasised,
                left: slot * selected,
                width: slot,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: _thumb,
                    borderRadius: BorderRadius.circular(21),
                    boxShadow: const [
                      BoxShadow(color: Colors.black54, blurRadius: 10),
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
                            style: AppTextStyles.toggleLabel.copyWith(
                              color: m == mode
                                  ? Colors.white
                                  : const Color(0xFFCACACC),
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
    );
  }
}
