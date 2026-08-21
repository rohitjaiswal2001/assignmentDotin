import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/animated_counter.dart';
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
          radius: 16,
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          borderColors: [
            accent.withValues(alpha: 0.75),
            accent.withValues(alpha: 0.18),
          ],
          fill: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              accent.withValues(alpha: 0.16),
              accent.withValues(alpha: 0.04),
              Colors.black.withValues(alpha: 0.35),
            ],
          ),
          child: Row(
            children: [
              _Badge(accent: accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.item.name,
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.item.reference,
                      style: AppTextStyles.caption.copyWith(fontSize: 12.5),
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

class _Badge extends StatelessWidget {
  const _Badge({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Center(
        child: Icon(Icons.verified_outlined, size: 21, color: accent),
      ),
    );
  }
}
