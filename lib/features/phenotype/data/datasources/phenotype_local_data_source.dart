import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/entities/organ.dart';
import '../models/organ_model.dart';
import '../models/organ_report_model.dart';

abstract interface class PhenotypeLocalDataSource {
  Future<List<MetricGroupModel>> readMetricGroups();

  Future<OrganReportModel?> readReport(OrganKind organ);
}

/// Reads the bundled json once and keeps it in memory. When the backend is
/// ready this class is the only thing that has to be swapped out.
class PhenotypeAssetDataSource implements PhenotypeLocalDataSource {
  PhenotypeAssetDataSource({AssetBundle? bundle}) : _bundle = bundle;

  static const String assetPath = 'assets/data/phenotype_seed.json';

  final AssetBundle? _bundle;
  Map<String, dynamic>? _cache;

  AssetBundle get _assets => _bundle ?? rootBundle;

  Future<Map<String, dynamic>> _load() async {
    final cached = _cache;
    if (cached != null) return cached;

    final raw = await _assets.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _cache = decoded;
    return decoded;
  }

  @override
  Future<List<MetricGroupModel>> readMetricGroups() async {
    final json = await _load();
    final groups = json['groups'] as List<dynamic>? ?? const [];
    return groups
        .map((e) => MetricGroupModel.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<OrganReportModel?> readReport(OrganKind organ) async {
    final json = await _load();
    final reports = json['reports'] as List<dynamic>? ?? const [];

    for (final entry in reports) {
      final map = entry as Map<String, dynamic>;
      if (map['organ'] == organ.name) {
        return OrganReportModel.fromJson(map);
      }
    }
    return null;
  }
}
