import 'package:flutter/material.dart';

import '../../domain/entities/biomarker_detail.dart';

/// The six band colours of the RANGES legend, left to right / red to green.
abstract final class ToneColors {
  static const Map<RangeTone, Color> map = {
    RangeTone.critical: Color(0xFFE5443C),
    RangeTone.warn: Color(0xFFF0674A),
    RangeTone.caution: Color(0xFFF2C230),
    RangeTone.good: Color(0xFFC3D42B),
    RangeTone.goodAlt: Color(0xFF7CC63C),
    RangeTone.goodStrong: Color(0xFF2FA84F),
  };

  static Color of(RangeTone tone) => map[tone] ?? const Color(0xFFF2C230);
}
