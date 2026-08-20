import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/organ.dart';
import '../../domain/entities/organ_report.dart';
import '../../domain/usecases/get_metric_groups.dart';
import '../../domain/usecases/get_organ_report.dart';

part 'phenotype_state.dart';

class PhenotypeCubit extends Cubit<PhenotypeState> {
  PhenotypeCubit({
    required GetOrganReport getOrganReport,
    required GetMetricGroups getMetricGroups,
  }) : _getOrganReport = getOrganReport,
       _getMetricGroups = getMetricGroups,
       super(const PhenotypeState());

  final GetOrganReport _getOrganReport;
  final GetMetricGroups _getMetricGroups;

  /// Pulls the drawer sections and the first report together so the screen
  /// only ever shows one loader.
  Future<void> bootstrap() async {
    emit(state.copyWith(status: PhenotypeStatus.loading, clearError: true));

    final groupsResult = await _getMetricGroups(const NoParams());
    final groups = groupsResult.fold((_) => <MetricGroup>[], (data) => data);

    final reportResult = await _getOrganReport(state.selected);

    reportResult.fold(
      (failure) => emit(
        state.copyWith(
          status: PhenotypeStatus.failure,
          groups: groups,
          errorMessage: failure.message,
        ),
      ),
      (report) => emit(
        state.copyWith(
          status: PhenotypeStatus.ready,
          groups: groups,
          report: report,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> selectOrgan(OrganKind organ) async {
    if (organ == state.selected && state.report != null) return;

    emit(
      state.copyWith(
        status: PhenotypeStatus.loading,
        selected: organ,
        clearError: true,
      ),
    );

    final result = await _getOrganReport(organ);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PhenotypeStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (report) => emit(
        state.copyWith(status: PhenotypeStatus.ready, report: report),
      ),
    );
  }

  void switchMode(ViewMode mode) {
    if (mode == state.mode) return;
    emit(state.copyWith(mode: mode));
  }

  Future<void> retry() => bootstrap();
}
