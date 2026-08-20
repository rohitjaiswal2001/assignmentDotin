import '../../../../core/result/result.dart';
import '../entities/biomarker_detail.dart';

abstract interface class BiomarkerRepository {
  Future<Result<BiomarkerDetail>> getBiomarker(String id);
}
