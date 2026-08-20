import '../../domain/entities/organ.dart';

/// Helper so a bad enum name in the json does not blow up the whole parse.
OrganKind organKindFrom(String raw) {
  return OrganKind.values.firstWhere(
    (k) => k.name == raw,
    orElse: () => OrganKind.heart,
  );
}

class OrganModel extends Organ {
  const OrganModel({
    required super.kind,
    required super.iconPath,
    required super.available,
  });

  factory OrganModel.fromJson(Map<String, dynamic> json) {
    return OrganModel(
      kind: organKindFrom(json['kind'] as String),
      iconPath: json['icon'] as String,
      available: json['available'] as bool? ?? false,
    );
  }
}

class MetricGroupModel extends MetricGroup {
  const MetricGroupModel({
    required super.title,
    required super.organs,
    required super.expandable,
  });

  factory MetricGroupModel.fromJson(Map<String, dynamic> json) {
    final rawOrgans = (json['organs'] as List<dynamic>? ?? const []);
    return MetricGroupModel(
      title: json['title'] as String,
      expandable: json['expandable'] as bool? ?? true,
      organs: rawOrgans
          .map((e) => OrganModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
