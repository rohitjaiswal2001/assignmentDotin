import 'package:equatable/equatable.dart';

enum InsightTone { positive, caution, negative }

/// One of the little bordered callouts floating around the 3D organ.
class InsightMarker extends Equatable {
  const InsightMarker({
    required this.id,
    required this.message,
    required this.tone,
    required this.anchorX,
    required this.anchorY,
    this.actionLabel,
  });

  final String id;
  final String message;
  final InsightTone tone;

  /// Position of the dot on the organ, 0..1 of the stage box.
  final double anchorX;
  final double anchorY;

  /// "View in Details ->" when the callout is tappable.
  final String? actionLabel;

  bool get hasAction => actionLabel != null;

  @override
  List<Object?> get props => [id, message, tone, anchorX, anchorY, actionLabel];
}
