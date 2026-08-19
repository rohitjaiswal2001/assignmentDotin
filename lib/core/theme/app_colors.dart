import 'package:flutter/material.dart';

/// Flat colour tokens picked straight off the Figma file.
///
/// Anything that changes per organ lives in [OrganPalette] instead, these are
/// the ones that stay the same on every screen.
abstract final class AppColors {
  // surfaces
  static const Color ink = Color(0xFF050506);
  static const Color surface = Color(0xFF0D0F12);
  static const Color surfaceRaised = Color(0xFF16191E);
  static const Color sheet = Color(0xFF232527);

  // text
  static const Color textPrimary = Color(0xFFF6F7F8);
  static const Color textSecondary = Color(0xFFB4B7BC);
  static const Color textMuted = Color(0xFF7A7E86);
  static const Color textFaint = Color(0xFF4E525A);

  // semantic accents used by chips / risk tiles
  static const Color good = Color(0xFF31D65B);
  static const Color goodSoft = Color(0xFF4ADE80);
  static const Color warn = Color(0xFFF2A33C);
  static const Color bad = Color(0xFFEF4B48);
  static const Color badSoft = Color(0xFFF0665C);

  static const Color divider = Color(0x1FFFFFFF);
  static const Color hairline = Color(0x14FFFFFF);

  /// Used behind the drawer + modals.
  static const Color scrim = Color(0xB3000000);
}
