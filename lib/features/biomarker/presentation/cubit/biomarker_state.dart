part of 'biomarker_cubit.dart';

enum BiomarkerStatus { initial, loading, ready, failure }

class BiomarkerState extends Equatable {
  const BiomarkerState({
    this.status = BiomarkerStatus.initial,
    this.detail,
    this.openImpacts = const {},
    this.errorMessage,
  });

  final BiomarkerStatus status;
  final BiomarkerDetail? detail;
  final Set<int> openImpacts;
  final String? errorMessage;

  BiomarkerState copyWith({
    BiomarkerStatus? status,
    BiomarkerDetail? detail,
    Set<int>? openImpacts,
    String? errorMessage,
  }) {
    return BiomarkerState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      openImpacts: openImpacts ?? this.openImpacts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, detail, openImpacts, errorMessage];
}
