import '../../domain/entities/risk_item.dart';

class RiskItemModel extends RiskItem {
  const RiskItemModel({
    required super.name,
    required super.reference,
    required super.value,
    required super.level,
  });

  factory RiskItemModel.fromJson(Map<String, dynamic> json) {
    return RiskItemModel(
      name: json['name'] as String,
      reference: json['reference'] as String,
      value: (json['value'] as num).toDouble(),
      level: RiskLevel.values.firstWhere(
        (l) => l.name == json['level'],
        orElse: () => RiskLevel.moderate,
      ),
    );
  }
}
