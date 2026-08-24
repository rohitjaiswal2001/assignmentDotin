import 'package:equatable/equatable.dart';

/// Everything the phenotype screen can show. [body] is the whole-body overview
/// that the little figure in the app bar opens; the rest are the rows of the
/// "Organ Metrics" drawer.
enum OrganKind {
  body('Body'),
  heart('Heart'),
  lungs('Lungs'),
  kidneys('kidneys'),
  brain('Brain'),
  bones('Bones'),
  stomach('Stomach'),
  intestine('Intestine');

  const OrganKind(this.label);

  /// Label exactly as it is written in the design (yes, kidneys is lowercase
  /// there, keeping it 1:1 with the mock).
  final String label;
}

/// A row inside the metrics drawer.
class Organ extends Equatable {
  const Organ({
    required this.kind,
    required this.iconPath,
    required this.available,
  });

  final OrganKind kind;
  final String iconPath;

  /// Only a few organs have data in the bundled dataset. The rest are shown but
  /// dimmed, same as the prototype.
  final bool available;

  String get label => kind.label;

  @override
  List<Object?> get props => [kind, iconPath, available];
}

/// Drawer sections: Organ Metrics / Blood Metrics / Hormone.
class MetricGroup extends Equatable {
  const MetricGroup({
    required this.title,
    required this.organs,
    this.expandable = true,
  });

  final String title;
  final List<Organ> organs;
  final bool expandable;

  @override
  List<Object?> get props => [title, organs, expandable];
}
