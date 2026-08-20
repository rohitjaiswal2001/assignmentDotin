part of 'phenotype_cubit.dart';

enum PhenotypeStatus { initial, loading, ready, failure }

/// The two tabs at the top of the screen.
enum ViewMode {
  genotype('Genotype'),
  phenotype('Phenotype');

  const ViewMode(this.label);

  final String label;
}

class PhenotypeState extends Equatable {
  const PhenotypeState({
    this.status = PhenotypeStatus.initial,
    this.mode = ViewMode.phenotype,
    this.selected = OrganKind.heart,
    this.groups = const [],
    this.report,
    this.errorMessage,
  });

  final PhenotypeStatus status;
  final ViewMode mode;
  final OrganKind selected;
  final List<MetricGroup> groups;
  final OrganReport? report;
  final String? errorMessage;

  bool get isBusy =>
      status == PhenotypeStatus.loading || status == PhenotypeStatus.initial;

  PhenotypeState copyWith({
    PhenotypeStatus? status,
    ViewMode? mode,
    OrganKind? selected,
    List<MetricGroup>? groups,
    OrganReport? report,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PhenotypeState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      selected: selected ?? this.selected,
      groups: groups ?? this.groups,
      report: report ?? this.report,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    mode,
    selected,
    groups,
    report,
    errorMessage,
  ];
}
