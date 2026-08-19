import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Three families are in play on this design:
///  * Orbitron   -> section headings + the big readout numbers
///  * Outfit     -> paragraphs, list items, buttons
///  * ShareTechMono -> the little pill chips and "View in Details" links
abstract final class AppFonts {
  static const String display = 'Orbitron';
  static const String body = 'Outfit';
  static const String mono = 'ShareTechMono';
}

abstract final class AppTextStyles {
  static const TextStyle screenTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 17,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 19,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  static const TextStyle gaugeValue = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 46,
    fontWeight: FontWeight.w600,
    letterSpacing: -1,
    color: AppColors.textPrimary,
  );

  static const TextStyle readout = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 27,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const TextStyle cardHeading = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 19,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static const TextStyle chipValue = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );

  static const TextStyle chipLabel = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 11,
    height: 1.1,
    color: AppColors.textSecondary,
  );

  static const TextStyle link = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 11.5,
    letterSpacing: 0.3,
  );

  static const TextStyle calloutText = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: AppColors.textPrimary,
  );
}
