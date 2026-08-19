import '../../../../core/result/result.dart';
import '../entities/organ.dart';
import '../entities/organ_report.dart';

abstract interface class PhenotypeRepository {
  /// Sections + organ rows for the right hand drawer.
  Future<Result<List<MetricGroup>>> getMetricGroups();

  Future<Result<OrganReport>> getReport(OrganKind organ);
}
