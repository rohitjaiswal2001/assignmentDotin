import '../../domain/entities/condition_score.dart';

class ConditionScoreModel extends ConditionScore {
  const ConditionScoreModel({
    required super.title,
    required super.percent,
    required super.threshold,
    required super.ticks,
    super.dialMax,
  });

  factory ConditionScoreModel.fromJson(Map<String, dynamic> json) {
    return ConditionScoreModel(
      title: json['title'] as String,
      percent: (json['percent'] as num).toDouble(),
      threshold: (json['threshold'] as num).toDouble(),
      ticks: (json['ticks'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(growable: false),
      dialMax: (json['dialMax'] as num?)?.toDouble() ?? 80,
    );
  }
}
