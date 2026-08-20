import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/biomarker_detail_model.dart';

abstract interface class BiomarkerLocalDataSource {
  Future<BiomarkerDetailModel?> readBiomarker(String id);
}

class BiomarkerAssetDataSource implements BiomarkerLocalDataSource {
  BiomarkerAssetDataSource({AssetBundle? bundle}) : _bundle = bundle;

  static const String assetPath = 'assets/data/biomarker_seed.json';

  final AssetBundle? _bundle;
  List<dynamic>? _cache;

  Future<List<dynamic>> _load() async {
    final cached = _cache;
    if (cached != null) return cached;

    final raw = await (_bundle ?? rootBundle).loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = decoded['biomarkers'] as List<dynamic>? ?? const [];
    _cache = list;
    return list;
  }

  @override
  Future<BiomarkerDetailModel?> readBiomarker(String id) async {
    final list = await _load();
    for (final entry in list) {
      final map = entry as Map<String, dynamic>;
      if (map['id'] == id) return BiomarkerDetailModel.fromJson(map);
    }
    // Falling back to the first record keeps the demo usable when a risk row
    // does not have its own detail page yet.
    if (list.isEmpty) return null;
    return BiomarkerDetailModel.fromJson(list.first as Map<String, dynamic>);
  }
}
