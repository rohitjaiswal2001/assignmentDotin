import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/biomarker_detail.dart';
import '../../domain/repositories/biomarker_repository.dart';
import '../datasources/biomarker_local_data_source.dart';

class BiomarkerRepositoryImpl implements BiomarkerRepository {
  const BiomarkerRepositoryImpl(this._local);

  final BiomarkerLocalDataSource _local;

  @override
  Future<Result<BiomarkerDetail>> getBiomarker(String id) async {
    try {
      final detail = await _local.readBiomarker(id);
      if (detail == null) return const Result.err(NotFoundFailure());
      return Result.ok(detail);
    } catch (e, s) {
      debugPrint('getBiomarker($id) failed -> $e\n$s');
      return const Result.err(CacheFailure());
    }
  }
}
