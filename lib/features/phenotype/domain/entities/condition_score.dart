import 'package:equatable/equatable.dart';

/// The big radial gauge - "Heart Attack (Myocardial Infarction) - 30%".
class ConditionScore extends Equatable {
  const ConditionScore({
    required this.title,
    required this.percent,
    required this.threshold,
    this.ticks = const [0, 20, 60, 80],
  });

  final String title;

  /// 0..100
  final double percent;

  /// Where the little triangle marker sits on top of the dial.
  final double threshold;

  /// Numbers printed around the dial.
  final List<int> ticks;

  bool get isConcerning => percent >= threshold;

  @override
  List<Object?> get props => [title, percent, threshold, ticks];
}
