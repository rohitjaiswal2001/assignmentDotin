import 'package:flutter/material.dart';

import '../../../../core/theme/organ_palette.dart';

/// The little wire-frame figure in the top right corner. It opens the metrics
/// drawer, so it gets a gentle glow to hint that it is tappable.
class AvatarButton extends StatelessWidget {
  const AvatarButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);

    return Semantics(
      button: true,
      label: 'Open organ metrics',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: palette.accent.withValues(alpha: 0.35),
            ),
            gradient: RadialGradient(
              colors: [
                palette.accent.withValues(alpha: 0.22),
                Colors.transparent,
              ],
            ),
          ),
          child: const Icon(
            Icons.accessibility_new_rounded,
            size: 19,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
