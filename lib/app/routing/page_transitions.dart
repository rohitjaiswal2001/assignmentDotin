import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// Material style "fade through" - the outgoing page fades and shrinks a touch
/// while the new one fades up. Used for every push in the app.
class FadeThroughRoute<T> extends PageRouteBuilder<T> {
  FadeThroughRoute({required this.page, super.settings})
    : super(
        transitionDuration: AppMotion.route,
        reverseTransitionDuration: AppMotion.normal,
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (context, animation, secondary, child) {
          final enter = CurvedAnimation(
            parent: animation,
            curve: AppMotion.emphasised,
          );

          return FadeTransition(
            opacity: enter,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(enter),
              child: child,
            ),
          );
        },
      );

  final Widget page;
}
