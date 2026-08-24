import 'package:flutter_test/flutter_test.dart';
import 'package:health_data_hub/core/error/failure.dart';
import 'package:health_data_hub/features/phenotype/data/datasources/phenotype_local_data_source.dart';
import 'package:health_data_hub/features/phenotype/data/models/organ_model.dart';
import 'package:health_data_hub/features/phenotype/data/models/organ_report_model.dart';
import 'package:health_data_hub/features/phenotype/data/repositories/phenotype_repository_impl.dart';
import 'package:health_data_hub/features/phenotype/domain/entities/organ.dart';

/// Small hand written fake, no mocking package needed for two methods.
class _FakeSource implements PhenotypeLocalDataSource {
  _FakeSource({this.throwOnGroups = false});

  final bool throwOnGroups;

  @override
  Future<List<MetricGroupModel>> readMetricGroups() async {
    if (throwOnGroups) throw StateError('boom');
    return const [
      MetricGroupModel(title: 'Organ Metrics', organs: [], expandable: true),
    ];
  }

  @override
  Future<OrganReportModel?> readReport(OrganKind organ) async => null;
}

void main() {
  test('getMetricGroups returns the groups from the source', () async {
    final repo = PhenotypeRepositoryImpl(_FakeSource());

    final result = await repo.getMetricGroups();

    expect(result.isOk, isTrue);
    expect(result.fold((_) => 0, (g) => g.length), 1);
  });

  test('getMetricGroups turns a thrown error into a CacheFailure', () async {
    final repo = PhenotypeRepositoryImpl(_FakeSource(throwOnGroups: true));

    final result = await repo.getMetricGroups();

    expect(result.fold((f) => f, (_) => null), isA<CacheFailure>());
  });

  test('getReport reports NotFound when the organ has no data', () async {
    final repo = PhenotypeRepositoryImpl(_FakeSource());

    final result = await repo.getReport(OrganKind.stomach);

    expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
  });
}
