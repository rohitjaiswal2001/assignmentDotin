import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/animated_counter.dart';
import '../../../../core/widgets/badge_mark.dart';
import '../../../../core/widgets/gradient_border_card.dart';
import '../../domain/entities/risk_item.dart';

/// One row of the "Chronic ... Risk Assessment" list. Tapping it opens the
/// biomarker detail screen.
class RiskRow extends StatefulWidget {
  const RiskRow({required this.item, required this.onTap, super.key});

  final RiskItem item;
  final VoidCallback onTap;

  @override
  State<RiskRow> createState() => _RiskRowState();
}

class _RiskRowState extends State<RiskRow> {
  bool _pressed = false;

  Color get _accent => switch (widget.item.level) {
    RiskLevel.low => AppColors.good,
    RiskLevel.moderate => AppColors.warn,
    RiskLevel.high => AppColors.bad,
  };

  @override
  Widget build(BuildContext context) {
    final accent = _accent;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: GradientBorderCard(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
          borderColors: [
            accent.withValues(alpha: 0.85),
            accent.withValues(alpha: 0.22),
          ],
          fill: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              accent.withValues(alpha: 0.20),
              accent.withValues(alpha: 0.05),
              Colors.black,
            ],
            stops: const [0, 0.45, 1],
          ),
          child: Row(
            children: [
              BadgeMark(color: accent, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.item.name, style: AppTextStyles.rowTitle),
                    const SizedBox(height: 4),
                    Text(
                      widget.item.reference,
                      style: AppTextStyles.rowSubtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedCounter(
                value: widget.item.value,
                fractionDigits: 1,
                duration: const Duration(milliseconds: 900),
                style: AppTextStyles.readout.copyWith(color: accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
