import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

/// The wide Orbitron headings ("Heart Conditions Overview", "Chronic Heart
/// Disease Risk Assessment" ...).
///
/// Orbitron is a very wide face and some of these strings are long, so the
/// heading shrinks to fit rather than wrapping - which is exactly what the mock
/// does, the longer titles there are visibly a touch smaller.
class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.text, {
    this.align = TextAlign.center,
    this.fontSize,
    this.strong = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    super.key,
  });

  final String text;
  final TextAlign align;
  final double? fontSize;
  final bool strong;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final base = strong
        ? AppTextStyles.sectionTitleStrong
        : AppTextStyles.sectionTitle;

    return Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: switch (align) {
            TextAlign.left || TextAlign.start => Alignment.centerLeft,
            TextAlign.right || TextAlign.end => Alignment.centerRight,
            _ => Alignment.center,
          },
          child: Text(
            text,
            textAlign: align,
            style: base.copyWith(fontSize: fontSize),
          ),
        ),
      ),
    );
  }
}
