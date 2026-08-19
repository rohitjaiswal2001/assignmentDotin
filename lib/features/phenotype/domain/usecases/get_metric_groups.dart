import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/organ.dart';
import '../repositories/phenotype_repository.dart';

class GetMetricGroups implements UseCase<List<MetricGroup>, NoParams> {
  const GetMetricGroups(this._repository);

  final PhenotypeRepository _repository;

  @override
  Future<Result<List<MetricGroup>>> call(NoParams params) {
    return _repository.getMetricGroups();
  }
}
