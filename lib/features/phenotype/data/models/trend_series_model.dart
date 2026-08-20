import '../../domain/entities/trend_series.dart';

class TrendSeriesModel extends TrendSeries {
  const TrendSeriesModel({
    required super.id,
    required super.title,
    required super.axisLabel,
    required super.points,
    required super.minY,
    required super.maxY,
  });

  factory TrendSeriesModel.fromJson(Map<String, dynamic> json) {
    return TrendSeriesModel(
      id: json['id'] as String,
      title: json['title'] as String,
      axisLabel: json['axisLabel'] as String,
      minY: (json['minY'] as num).toDouble(),
      maxY: (json['maxY'] as num).toDouble(),
      points: (json['points'] as List<dynamic>)
          .map(
            (e) => TrendPoint(
              ((e as Map<String, dynamic>)['x'] as num).toDouble(),
              (e['y'] as num).toDouble(),
            ),
          )
          .toList(growable: false),
    );
  }
}
