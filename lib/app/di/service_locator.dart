import 'package:get_it/get_it.dart';

import '../../features/biomarker/data/datasources/biomarker_local_data_source.dart';
import '../../features/biomarker/data/repositories/biomarker_repository_impl.dart';
import '../../features/biomarker/domain/repositories/biomarker_repository.dart';
import '../../features/biomarker/domain/usecases/get_biomarker_detail.dart';
import '../../features/phenotype/data/datasources/phenotype_local_data_source.dart';
import '../../features/phenotype/data/repositories/phenotype_repository_impl.dart';
import '../../features/phenotype/domain/repositories/phenotype_repository.dart';
import '../../features/phenotype/domain/usecases/get_metric_groups.dart';
import '../../features/phenotype/domain/usecases/get_organ_report.dart';

final GetIt sl = GetIt.instance;

/// Wires the object graph. Called once from main() before runApp.
Future<void> setupDependencies() async {
  // ---- data sources -------------------------------------------------------
  sl
    ..registerLazySingleton<PhenotypeLocalDataSource>(
      PhenotypeAssetDataSource.new,
    )
    ..registerLazySingleton<BiomarkerLocalDataSource>(
      BiomarkerAssetDataSource.new,
    );

  // ---- repositories -------------------------------------------------------
  sl
    ..registerLazySingleton<PhenotypeRepository>(
      () => PhenotypeRepositoryImpl(sl()),
    )
    ..registerLazySingleton<BiomarkerRepository>(
      () => BiomarkerRepositoryImpl(sl()),
    );

  // ---- use cases ----------------------------------------------------------
  sl
    ..registerLazySingleton(() => GetOrganReport(sl()))
    ..registerLazySingleton(() => GetMetricGroups(sl()))
    ..registerLazySingleton(() => GetBiomarkerDetail(sl()));
}
