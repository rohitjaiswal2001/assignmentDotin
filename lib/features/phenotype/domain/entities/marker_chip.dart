import 'package:equatable/equatable.dart';

/// Small "0.05 / HCV Antibody" pills under Strengths and Weakness.
class MarkerChip extends Equatable {
  const MarkerChip({required this.value, required this.label});

  final String value;
  final String label;

  @override
  List<Object?> get props => [value, label];
}
