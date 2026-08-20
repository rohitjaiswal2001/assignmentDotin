import '../../domain/entities/biomarker_detail.dart';

RangeTone _toneFrom(String? raw) {
  return RangeTone.values.firstWhere(
    (t) => t.name == raw,
    orElse: () => RangeTone.caution,
  );
}

class BiomarkerRangeModel extends BiomarkerRange {
  const BiomarkerRangeModel({
    required super.label,
    required super.range,
    required super.tone,
  });

  factory BiomarkerRangeModel.fromJson(Map<String, dynamic> json) {
    return BiomarkerRangeModel(
      label: json['label'] as String,
      range: json['range'] as String? ?? '',
      tone: _toneFrom(json['tone'] as String?),
    );
  }
}

class ImpactFactorModel extends ImpactFactor {
  const ImpactFactorModel({required super.title, required super.detail});

  factory ImpactFactorModel.fromJson(Map<String, dynamic> json) {
    return ImpactFactorModel(
      title: json['title'] as String,
      detail: json['detail'] as String,
    );
  }
}

class BiomarkerDetailModel extends BiomarkerDetail {
  const BiomarkerDetailModel({
    required super.id,
    required super.name,
    required super.value,
    required super.unit,
    required super.status,
    required super.statusLabel,
    required super.dialMin,
    required super.dialMax,
    required super.bands,
    required super.dialStops,
    required super.impactHeading,
    required super.impacts,
    required super.aboutTitle,
    required super.about,
  });

  factory BiomarkerDetailModel.fromJson(Map<String, dynamic> json) {
    List<BiomarkerRange> ranges(String key) {
      return (json[key] as List<dynamic>? ?? const [])
          .map((e) => BiomarkerRangeModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    }

    return BiomarkerDetailModel(
      id: json['id'] as String,
      name: json['name'] as String,
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
      status: json['status'] as String? ?? '',
      statusLabel: json['statusLabel'] as String? ?? '',
      dialMin: (json['dialMin'] as num).toDouble(),
      dialMax: (json['dialMax'] as num).toDouble(),
      bands: ranges('bands'),
      dialStops: ranges('dialStops'),
      impactHeading: json['impactHeading'] as String? ?? '',
      impacts: (json['impacts'] as List<dynamic>? ?? const [])
          .map((e) => ImpactFactorModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      aboutTitle: json['aboutTitle'] as String? ?? '',
      about: json['about'] as String? ?? '',
    );
  }
}
