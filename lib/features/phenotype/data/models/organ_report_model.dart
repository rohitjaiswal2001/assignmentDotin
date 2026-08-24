import '../../domain/entities/organ_report.dart';
import 'about_block_model.dart';
import 'condition_score_model.dart';
import 'insight_marker_model.dart';
import 'marker_chip_model.dart';
import 'organ_model.dart';
import 'recommendation_model.dart';
import 'risk_item_model.dart';
import 'trend_series_model.dart';

class OrganReportModel extends OrganReport {
  const OrganReportModel({
    required super.organ,
    required super.overviewTitle,
    required super.heroImagePath,
    required super.heroScale,
    required super.mood,
    required super.markers,
    required super.score,
    required super.recommendation,
    required super.strengths,
    required super.weaknesses,
    required super.riskTitle,
    required super.risks,
    super.trend,
    super.about,
  });

  factory OrganReportModel.fromJson(Map<String, dynamic> json) {
    List<T> listOf<T>(String key, T Function(Map<String, dynamic>) build) {
      final raw = json[key] as List<dynamic>? ?? const [];
      return raw
          .map((e) => build(e as Map<String, dynamic>))
          .toList(growable: false);
    }

    final trend = json['trend'] as Map<String, dynamic>?;
    final about = json['about'] as Map<String, dynamic>?;

    return OrganReportModel(
      organ: organKindFrom(json['organ'] as String),
      overviewTitle: json['overviewTitle'] as String,
      heroImagePath: json['heroImage'] as String,
      heroScale: (json['heroScale'] as num?)?.toDouble() ?? 0.9,
      mood: ReportMood.values.firstWhere(
        (m) => m.name == json['mood'],
        orElse: () => ReportMood.watch,
      ),
      markers: listOf('markers', InsightMarkerModel.fromJson),
      score: ConditionScoreModel.fromJson(
        json['score'] as Map<String, dynamic>,
      ),
      recommendation: RecommendationModel.fromJson(
        json['recommendation'] as Map<String, dynamic>,
      ),
      strengths: listOf('strengths', MarkerChipModel.fromJson),
      weaknesses: listOf('weaknesses', MarkerChipModel.fromJson),
      riskTitle: json['riskTitle'] as String,
      risks: listOf('risks', RiskItemModel.fromJson),
      trend: trend == null ? null : TrendSeriesModel.fromJson(trend),
      about: about == null ? null : AboutBlockModel.fromJson(about),
    );
  }
}
