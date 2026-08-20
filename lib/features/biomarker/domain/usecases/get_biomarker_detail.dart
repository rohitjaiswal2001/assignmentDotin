import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/biomarker_detail.dart';
import '../repositories/biomarker_repository.dart';

class GetBiomarkerDetail implements UseCase<BiomarkerDetail, String> {
  const GetBiomarkerDetail(this._repository);

  final BiomarkerRepository _repository;

  @override
  Future<Result<BiomarkerDetail>> call(String params) {
    return _repository.getBiomarker(params);
  }
}
