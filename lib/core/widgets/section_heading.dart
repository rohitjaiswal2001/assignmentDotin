import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

/// The wide Orbitron headings ("Heart Conditions Overview", "Weakness :" ...).
class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.text, {
    this.align = TextAlign.center,
    this.fontSize,
    super.key,
  });

  final String text;
  final TextAlign align;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Text(
        text,
        textAlign: align,
        style: AppTextStyles.sectionTitle.copyWith(fontSize: fontSize),
      ),
    );
  }
}
