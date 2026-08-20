import '../../domain/entities/insight_marker.dart';

class InsightMarkerModel extends InsightMarker {
  const InsightMarkerModel({
    required super.id,
    required super.message,
    required super.tone,
    required super.anchorX,
    required super.anchorY,
    super.actionLabel,
  });

  factory InsightMarkerModel.fromJson(Map<String, dynamic> json) {
    return InsightMarkerModel(
      id: json['id'] as String,
      message: json['message'] as String,
      tone: InsightTone.values.firstWhere(
        (t) => t.name == json['tone'],
        orElse: () => InsightTone.caution,
      ),
      anchorX: (json['anchorX'] as num).toDouble(),
      anchorY: (json['anchorY'] as num).toDouble(),
      actionLabel: json['actionLabel'] as String?,
    );
  }
}
