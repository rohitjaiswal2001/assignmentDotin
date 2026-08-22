import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/reveal.dart';
import '../../domain/entities/biomarker_detail.dart';
import 'tone_colors.dart';

/// The two column RANGES grid. Reading order in the design goes down the left
/// column first, so the list is split rather than laid out row by row.
class RangeLegend extends StatelessWidget {
  const RangeLegend({required this.bands, super.key});

  final List<BiomarkerRange> bands;

  @override
  Widget build(BuildContext context) {
    final half = (bands.length / 2).ceil();
    final left = bands.take(half).toList();
    final right = bands.skip(half).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _Column(items: left, startIndex: 0)),
        const SizedBox(width: 12),
        Expanded(child: _Column(items: right, startIndex: half)),
      ],
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.items, required this.startIndex});

  final List<BiomarkerRange> items;
  final int startIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++)
          Reveal.staggered(
            index: startIndex + i,
            offset: 10,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _Row(band: items[i]),
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.band});

  final BiomarkerRange band;

  @override
  Widget build(BuildContext context) {
    final color = ToneColors.of(band.tone);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 10,
                spreadRadius: -3,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                band.range,
                style: AppTextStyles.bodyStrong.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 1),
              Text(
                band.label,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
