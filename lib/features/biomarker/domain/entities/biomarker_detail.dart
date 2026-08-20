import 'package:equatable/equatable.dart';

/// Six tones the ranges legend uses. They map to colours in the presentation
/// layer, the names come straight from the design labels.
enum RangeTone { critical, warn, caution, good, goodAlt, goodStrong }

/// One entry of the RANGES grid, also reused for the arc segments.
class BiomarkerRange extends Equatable {
  const BiomarkerRange({
    required this.label,
    required this.range,
    required this.tone,
  });

  final String label;
  final String range;
  final RangeTone tone;

  @override
  List<Object?> get props => [label, range, tone];
}

/// A row of the "Parameters that are generally impacted by..." accordion.
class ImpactFactor extends Equatable {
  const ImpactFactor({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  List<Object?> get props => [title, detail];
}

class BiomarkerDetail extends Equatable {
  const BiomarkerDetail({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    required this.status,
    required this.statusLabel,
    required this.dialMin,
    required this.dialMax,
    required this.bands,
    required this.dialStops,
    required this.impactHeading,
    required this.impacts,
    required this.aboutTitle,
    required this.about,
  });

  final String id;
  final String name;
  final double value;
  final String unit;

  /// Small grey word under the reading, e.g. "optimal".
  final String status;

  /// Pill under the dial, e.g. "Moderate 36.7".
  final String statusLabel;

  final double dialMin;
  final double dialMax;

  final List<BiomarkerRange> bands;

  /// Segments of the half dial, in order from left to right.
  final List<BiomarkerRange> dialStops;

  final String impactHeading;
  final List<ImpactFactor> impacts;

  final String aboutTitle;
  final String about;

  /// Needle position as 0..1 of the arc.
  double get dialFraction {
    final span = dialMax - dialMin;
    if (span <= 0) return 0;
    return ((value - dialMin) / span).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    value,
    unit,
    status,
    statusLabel,
    dialMin,
    dialMax,
    bands,
    dialStops,
    impactHeading,
    impacts,
    aboutTitle,
    about,
  ];
}
