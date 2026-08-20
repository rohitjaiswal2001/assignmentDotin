import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/organ.dart';
import '../../domain/entities/organ_report.dart';
import '../../domain/repositories/phenotype_repository.dart';
import '../datasources/phenotype_local_data_source.dart';

class PhenotypeRepositoryImpl implements PhenotypeRepository {
  const PhenotypeRepositoryImpl(this._local);

  final PhenotypeLocalDataSource _local;

  @override
  Future<Result<List<MetricGroup>>> getMetricGroups() async {
    try {
      final groups = await _local.readMetricGroups();
      return Result.ok(groups);
    } catch (e, s) {
      debugPrint('getMetricGroups failed -> $e\n$s');
      return const Result.err(CacheFailure());
    }
  }

  @override
  Future<Result<OrganReport>> getReport(OrganKind organ) async {
    try {
      final report = await _local.readReport(organ);
      if (report == null) {
        return Result.err(
          NotFoundFailure('${organ.label} report is not published yet.'),
        );
      }
      return Result.ok(report);
    } catch (e, s) {
      debugPrint('getReport(${organ.name}) failed -> $e\n$s');
      return const Result.err(CacheFailure());
    }
  }
}
