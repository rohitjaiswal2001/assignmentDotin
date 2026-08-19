import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/organ.dart';
import '../entities/organ_report.dart';
import '../repositories/phenotype_repository.dart';

class GetOrganReport implements UseCase<OrganReport, OrganKind> {
  const GetOrganReport(this._repository);

  final PhenotypeRepository _repository;

  @override
  Future<Result<OrganReport>> call(OrganKind params) {
    return _repository.getReport(params);
  }
}
