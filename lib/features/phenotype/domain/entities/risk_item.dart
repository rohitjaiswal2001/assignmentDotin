import 'package:equatable/equatable.dart';

enum RiskLevel { low, moderate, high }

/// A row of the "Chronic Heart Disease Risk Assessment" list.
class RiskItem extends Equatable {
  const RiskItem({
    required this.name,
    required this.reference,
    required this.value,
    required this.level,
  });

  final String name;

  /// Printed under the name, e.g. "12.3 - 15.5 secs".
  final String reference;
  final double value;
  final RiskLevel level;

  @override
  List<Object?> get props => [name, reference, value, level];
}
