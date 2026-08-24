import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/biomarker_detail.dart';
import '../../domain/usecases/get_biomarker_detail.dart';

part 'biomarker_state.dart';

class BiomarkerCubit extends Cubit<BiomarkerState> {
  BiomarkerCubit(this._getBiomarkerDetail) : super(const BiomarkerState());

  final GetBiomarkerDetail _getBiomarkerDetail;

  Future<void> load(String id) async {
    emit(state.copyWith(status: BiomarkerStatus.loading));

    final result = await _getBiomarkerDetail(id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: BiomarkerStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      // Every row starts open, that is how the frame shows them.
      (detail) => emit(
        state.copyWith(
          status: BiomarkerStatus.ready,
          detail: detail,
          openImpacts: {
            for (var i = 0; i < detail.impacts.length; i++) i,
          },
        ),
      ),
    );
  }

  /// Accordion state lives here so the rows stay collapsed/expanded when the
  /// list scrolls out of view and comes back.
  void toggleImpact(int index) {
    final open = Set<int>.from(state.openImpacts);
    if (!open.remove(index)) open.add(index);
    emit(state.copyWith(openImpacts: open));
  }
}
