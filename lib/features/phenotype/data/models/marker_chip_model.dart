import '../../domain/entities/marker_chip.dart';

class MarkerChipModel extends MarkerChip {
  const MarkerChipModel({required super.value, required super.label});

  factory MarkerChipModel.fromJson(Map<String, dynamic> json) {
    return MarkerChipModel(
      value: json['value'] as String,
      label: json['label'] as String,
    );
  }
}
