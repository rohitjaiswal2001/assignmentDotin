import 'package:equatable/equatable.dart';

class TrendPoint extends Equatable {
  const TrendPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  List<Object?> get props => [x, y];
}

/// Data behind the "Dopamine Levels During Physical Activity" chart.
class TrendSeries extends Equatable {
  const TrendSeries({
    required this.id,
    required this.title,
    required this.axisLabel,
    required this.points,
    required this.minY,
    required this.maxY,
  });

  final String id;
  final String title;
  final String axisLabel;
  final List<TrendPoint> points;
  final double minY;
  final double maxY;

  @override
  List<Object?> get props => [id, title, axisLabel, points, minY, maxY];
}
