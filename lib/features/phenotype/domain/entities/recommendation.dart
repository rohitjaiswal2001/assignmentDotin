import 'package:equatable/equatable.dart';

/// The long card under the gauge. [bullets] are rendered as a numbered list
/// when [numbered] is true, otherwise as dots (the design uses both).
class Recommendation extends Equatable {
  const Recommendation({
    required this.headline,
    required this.bullets,
    this.numbered = true,
  });

  final String headline;
  final List<String> bullets;
  final bool numbered;

  @override
  List<Object?> get props => [headline, bullets, numbered];
}
