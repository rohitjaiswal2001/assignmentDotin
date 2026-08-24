import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The mock leans on six families and each one has a very specific job, so
/// they are named after the job rather than after the foundry.
///
///  * [display] Orbitron      - section headings, the toggle, the big scores
///  * [ui]      Exo 2         - app bar title, paragraphs, "Weakness :" labels
///  * [note]    Space Grotesk - the callout bubbles pinned on the organ
///  * [mono]    Space Mono    - "View in Details" links and marker chips
///  * [data]    Open Sans     - risk rows and the ABOUT paragraphs
///  * [dial]    Inter         - dial numbers, band labels, list rows
abstract final class AppFonts {
  static const String display = 'Orbitron';
  static const String ui = 'Exo2';
  static const String note = 'SpaceGrotesk';
  static const String mono = 'SpaceMono';
  static const String data = 'OpenSans';
  static const String dial = 'Inter';
}

abstract final class AppTextStyles {
  // ---------------------------------------------------------------- chrome

  static const TextStyle screenTitle = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle toggleLabel = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  /// Orbitron runs wide, so long headings get scaled down by the widget that
  /// draws them instead of wrapping onto a second line.
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 17.5,
    fontWeight: FontWeight.w400,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitleStrong = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  /// "Weakness :" / "Strengths :" - deliberately oversized in the mock.
  static const TextStyle groupLabel = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // ------------------------------------------------------------------ dial

  static const TextStyle gaugeValue = TextStyle(
    fontFamily: AppFonts.dial,
    fontSize: 42,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
    color: AppColors.textPrimary,
  );

  static const TextStyle dialLabel = TextStyle(
    fontFamily: AppFonts.dial,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // -------------------------------------------------------------- readouts

  static const TextStyle readout = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 29,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const TextStyle rowTitle = TextStyle(
    fontFamily: AppFonts.data,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle rowSubtitle = TextStyle(
    fontFamily: AppFonts.data,
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  // ------------------------------------------------------------------ copy

  /// The bold lead-in paragraph on the recommendation card.
  static const TextStyle cardHeading = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    height: 1.75,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: AppFonts.data,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.data,
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textMuted,
  );

  // ----------------------------------------------------------- annotations

  static const TextStyle calloutText = TextStyle(
    fontFamily: AppFonts.note,
    fontSize: 10.5,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle link = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );

  static const TextStyle chipValue = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle chipLabel = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.textPrimary,
  );
}
