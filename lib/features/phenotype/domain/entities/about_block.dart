import 'package:equatable/equatable.dart';

/// The "ABOUT Hyperprolactinemia" panel: a strip of artwork with a score on it
/// and a paragraph of copy next to it.
class AboutBlock extends Equatable {
  const AboutBlock({
    required this.title,
    required this.body,
    required this.badgeValue,
    required this.badgeLabel,
    required this.imagePath,
  });

  final String title;
  final String body;
  final String badgeValue;
  final String badgeLabel;
  final String imagePath;

  @override
  List<Object?> get props => [title, body, badgeValue, badgeLabel, imagePath];
}
