import 'package:flutter/material.dart';

import '../../domain/entities/biomarker_detail.dart';

/// The six band colours of the RANGES legend, left to right / red to green.
abstract final class ToneColors {
  static const Map<RangeTone, Color> map = {
    RangeTone.critical: Color(0xFFFF5656),
    RangeTone.warn: Color(0xFFFF8888),
    RangeTone.caution: Color(0xFFFEE114),
    RangeTone.good: Color(0xFFD1D80F),
    RangeTone.goodAlt: Color(0xFF84BD32),
    RangeTone.goodStrong: Color(0xFF30AD43),
  };

  static Color of(RangeTone tone) => map[tone] ?? const Color(0xFFFEE114);
}
