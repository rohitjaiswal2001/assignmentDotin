import 'package:equatable/equatable.dart';

import 'about_block.dart';
import 'condition_score.dart';
import 'insight_marker.dart';
import 'marker_chip.dart';
import 'organ.dart';
import 'recommendation.dart';
import 'risk_item.dart';
import 'trend_series.dart';

/// Which colour set the screen should paint itself with. The mapping to actual
/// colours happens in the presentation layer, domain stays UI free.
enum ReportMood { critical, healthy, watch }

/// Everything the phenotype screen needs for one organ, in one object.
class OrganReport extends Equatable {
  const OrganReport({
    required this.organ,
    required this.overviewTitle,
    required this.heroImagePath,
    required this.heroScale,
    required this.mood,
    required this.markers,
    required this.score,
    required this.recommendation,
    required this.strengths,
    required this.weaknesses,
    required this.riskTitle,
    required this.risks,
    this.trend,
    this.about,
  });

  final OrganKind organ;

  /// "Heart Conditions Overview"
  final String overviewTitle;
  final String heroImagePath;

  /// Height of the hero art as a fraction of the stage. Only the heart has a
  /// proper 3D render in the export, the rest reuse their (much smaller) menu
  /// icon so they get drawn smaller on purpose.
  final double heroScale;

  final ReportMood mood;

  final List<InsightMarker> markers;
  final ConditionScore score;
  final Recommendation recommendation;

  final List<MarkerChip> strengths;
  final List<MarkerChip> weaknesses;

  /// "Chronic Heart Disease Risk Assessment"
  final String riskTitle;
  final List<RiskItem> risks;

  /// Only some reports carry a chart.
  final TrendSeries? trend;

  /// Only the whole-body overview carries the ABOUT panel.
  final AboutBlock? about;

  /// The body overview is the one screen with the Genotype / Phenotype toggle.
  bool get isOverview => organ == OrganKind.body;

  @override
  List<Object?> get props => [
    organ,
    overviewTitle,
    heroImagePath,
    heroScale,
    mood,
    markers,
    score,
    recommendation,
    strengths,
    weaknesses,
    riskTitle,
    risks,
    trend,
    about,
  ];
}
