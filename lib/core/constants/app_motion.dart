import 'package:flutter/animation.dart';

/// Durations and curves used across the app. Keeping them together stops the
/// screens from drifting apart in feel.
abstract final class AppMotion {
  static const Duration quick = Duration(milliseconds: 220);
  static const Duration normal = Duration(milliseconds: 380);
  static const Duration slow = Duration(milliseconds: 650);
  static const Duration gauge = Duration(milliseconds: 1500);
  static const Duration route = Duration(milliseconds: 480);

  /// Delay between two items of a staggered list reveal.
  static const Duration stagger = Duration(milliseconds: 70);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasised = Cubic(0.2, 0, 0, 1);
  static const Curve spring = Curves.easeOutBack;
}
