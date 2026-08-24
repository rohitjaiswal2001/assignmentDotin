import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/about_block.dart';

/// The "ABOUT Hyperprolactinemia" block - artwork card on the left, copy on the
/// right. Two columns on a phone, which is how the mock has it.
class AboutPanel extends StatelessWidget {
  const AboutPanel({required this.block, super.key});

  final AboutBlock block;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 42, child: _ScoreCard(block: block)),
        const SizedBox(width: 14),
        Expanded(
          flex: 58,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                block.title,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                block.body,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 13,
                  height: 1.5,
                  color: const Color(0xFFE4E6EA),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.block});

  final AboutBlock block;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A0E1C), Color(0xFF060812)],
        ),
        border: Border.all(color: const Color(0xFF1B2338)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            block.badgeLabel,
            style: AppTextStyles.sectionTitle.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 2),
          Text(
            'From all projects',
            style: AppTextStyles.body.copyWith(fontSize: 8.5, height: 1.2),
          ),
          const SizedBox(height: 6),
          AspectRatio(
            aspectRatio: 1.7,
            child: Image.asset(block.imagePath, fit: BoxFit.contain),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1730),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 8),
                    Text('0%', style: AppTextStyles.body.copyWith(fontSize: 9)),
                    Expanded(
                      child: Center(
                        child: Text(
                          block.badgeValue,
                          style: AppTextStyles.sectionTitle.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      '100%',
                      style: AppTextStyles.body.copyWith(fontSize: 9),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                Text(
                  'Based on Hormone',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 8.5,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
