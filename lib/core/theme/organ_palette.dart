import 'package:flutter/material.dart';

import '../constants/app_assets.dart';

/// Every organ screen in the design is basically the same layout painted in a
/// different colour, so instead of duplicating widgets we just swap this bag of
/// colours through an [OrganPaletteScope].
@immutable
class OrganPalette {
  const OrganPalette({
    required this.accent,
    required this.accentSoft,
    required this.glow,
    required this.backdrop,
    required this.gaugeTrack,
    required this.gaugeSweep,
    required this.dialRing,
    required this.dialTick,
    required this.dialBar,
    required this.dialDonut,
    required this.cardTint,
    required this.glowAsset,
  });

  /// Main brand colour of the organ (gauge value, headings, borders).
  final Color accent;

  /// Slightly lighter accent, mostly for text on dark fills.
  final Color accentSoft;

  /// Colour of the radial haze behind the 3D organ.
  final Color glow;

  /// Top-to-bottom page gradient. Always 3 stops.
  final List<Color> backdrop;

  final Color gaugeTrack;
  final List<Color> gaugeSweep;

  /// Hairline circle around the dial - top colour first, bottom colour second.
  final List<Color> dialRing;

  /// The 43 little spokes sitting in the dark band of the dial.
  final Color dialTick;

  /// Segmented bar that fills up to the current value.
  final Color dialBar;

  /// Glossy torus behind the number, bright rim first then the shadow.
  final List<Color> dialDonut;

  /// Fill used by the big recommendation card.
  final List<Color> cardTint;

  /// The soft light texture that sits behind the organ. These come from the
  /// Figma export, painting them by hand never looked as good.
  final String glowAsset;

  static const OrganPalette heart = OrganPalette(
    accent: Color(0xFFE8402F),
    accentSoft: Color(0xFFFF7B62),
    glow: Color(0xFF8E1A0E),
    backdrop: [Color(0xFF52170F), Color(0xFF1A0806), Color(0xFF050303)],
    gaugeTrack: Color(0xFF2A1210),
    gaugeSweep: [Color(0xFFFF8A3D), Color(0xFFE8402F), Color(0xFF8E1A0E)],
    dialRing: [Color(0xFFFF2A2E), Color(0xFFFF7276)],
    dialTick: Color(0xFFFF0048),
    dialBar: Color(0xFFFF6F2C),
    dialDonut: [Color(0xFF97102C), Color(0xFF6A1026)],
    cardTint: [Color(0xFF5C120C), Color(0xFF230705), Color(0xFF0A0403)],
    glowAsset: AppAssets.glowRed,
  );

  static const OrganPalette healthy = OrganPalette(
    accent: Color(0xFF2BE86B),
    accentSoft: Color(0xFF7DF7A5),
    glow: Color(0xFF0E6B32),
    backdrop: [Color(0xFF0D3A1B), Color(0xFF061409), Color(0xFF030604)],
    gaugeTrack: Color(0xFF10281A),
    gaugeSweep: [Color(0xFF9CFF6B), Color(0xFF2BE86B), Color(0xFF0E6B32)],
    dialRing: [Color(0xFF17D45C), Color(0xFF74F2A2)],
    dialTick: Color(0xFF23F06E),
    dialBar: Color(0xFFB6FF3C),
    dialDonut: [Color(0xFF0E7A38), Color(0xFF0B5227)],
    cardTint: [Color(0xFF06251A), Color(0xFF04120D), Color(0xFF020806)],
    glowAsset: AppAssets.glowGreen,
  );

  static const OrganPalette lungs = OrganPalette(
    accent: Color(0xFFE3C63A),
    accentSoft: Color(0xFFF6E08A),
    glow: Color(0xFF6E5F12),
    backdrop: [Color(0xFF3B3407), Color(0xFF141204), Color(0xFF050502)],
    gaugeTrack: Color(0xFF262104),
    gaugeSweep: [Color(0xFFFFF07A), Color(0xFFE3C63A), Color(0xFF6E5F12)],
    dialRing: [Color(0xFFF0C21C), Color(0xFFF8E28A)],
    dialTick: Color(0xFFFFD400),
    dialBar: Color(0xFFFF9F1C),
    dialDonut: [Color(0xFF8A6A0C), Color(0xFF5C4708)],
    cardTint: [Color(0xFF07211B), Color(0xFF04110E), Color(0xFF020706)],
    glowAsset: AppAssets.glowYellow,
  );

  static const OrganPalette neutral = OrganPalette(
    accent: Color(0xFF4C8DFF),
    accentSoft: Color(0xFF8FB8FF),
    glow: Color(0xFF17356E),
    backdrop: [Color(0xFF11244A), Color(0xFF070C18), Color(0xFF030407)],
    gaugeTrack: Color(0xFF141B2B),
    gaugeSweep: [Color(0xFF7FD8FF), Color(0xFF4C8DFF), Color(0xFF17356E)],
    dialRing: [Color(0xFF2F7BFF), Color(0xFF89B6FF)],
    dialTick: Color(0xFF3D8BFF),
    dialBar: Color(0xFF35C8FF),
    dialDonut: [Color(0xFF12417F), Color(0xFF0C2B55)],
    cardTint: [Color(0xFF0B1B33), Color(0xFF060B16), Color(0xFF02040A)],
    glowAsset: AppAssets.glowBlue,
  );

  OrganPalette lerpTo(OrganPalette other, double t) {
    List<Color> mix(List<Color> a, List<Color> b) => [
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ];
    return OrganPalette(
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      backdrop: mix(backdrop, other.backdrop),
      gaugeTrack: Color.lerp(gaugeTrack, other.gaugeTrack, t)!,
      gaugeSweep: mix(gaugeSweep, other.gaugeSweep),
      dialRing: mix(dialRing, other.dialRing),
      dialTick: Color.lerp(dialTick, other.dialTick, t)!,
      dialBar: Color.lerp(dialBar, other.dialBar, t)!,
      dialDonut: mix(dialDonut, other.dialDonut),
      cardTint: mix(cardTint, other.cardTint),
      glowAsset: t < 0.5 ? glowAsset : other.glowAsset,
    );
  }
}

/// Inherited holder so deep widgets (gauges, chips, painters) can read the
/// active palette without us threading it through every constructor.
class OrganPaletteScope extends InheritedWidget {
  const OrganPaletteScope({
    required this.palette,
    required super.child,
    super.key,
  });

  final OrganPalette palette;

  static OrganPalette of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<OrganPaletteScope>();
    return scope?.palette ?? OrganPalette.heart;
  }

  @override
  bool updateShouldNotify(OrganPaletteScope oldWidget) =>
      oldWidget.palette != palette;
}
