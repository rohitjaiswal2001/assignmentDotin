import '../../domain/entities/recommendation.dart';

class RecommendationModel extends Recommendation {
  const RecommendationModel({
    required super.headline,
    required super.bullets,
    required super.numbered,
  });

  factory RecommendationModel.fromJson(Map<String, dynamic> json) {
    return RecommendationModel(
      headline: json['headline'] as String,
      numbered: json['numbered'] as bool? ?? true,
      bullets: (json['bullets'] as List<dynamic>)
          .cast<String>()
          .toList(growable: false),
    );
  }
}
