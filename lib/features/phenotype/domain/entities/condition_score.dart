import 'package:equatable/equatable.dart';

/// The big radial gauge - "Heart Attack (Myocardial Infarction) - 30%".
class ConditionScore extends Equatable {
  const ConditionScore({
    required this.title,
    required this.percent,
    required this.threshold,
    this.ticks = const [0, 20, 60, 80],
    this.dialMax = 80,
  });

  final String title;

  /// 0..100
  final double percent;

  /// Where the little triangle marker sits on top of the dial.
  final double threshold;

  /// Numbers printed around the dial.
  final List<int> ticks;

  /// The dial is drawn from 0 to this value across 270 degrees. In the mock the
  /// last printed tick (80) sits right at the end of the arc, so the scale is
  /// not 0-100 even though the readout is a percentage.
  final double dialMax;

  /// Where the needle sits on the arc, 0..1.
  double get dialFraction => (percent / dialMax).clamp(0.0, 1.0);

  double fractionOf(num tick) => (tick / dialMax).clamp(0.0, 1.0);

  bool get isConcerning => percent >= threshold;

  @override
  List<Object?> get props => [title, percent, threshold, ticks, dialMax];
}
