import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/organ_palette.dart';

/// The little wire-frame figure in the top right corner. In the mock it is bare
/// line art - no plate, no ring - so all it gets here is a soft glow to say it
/// can be tapped.
class AvatarButton extends StatelessWidget {
  const AvatarButton({required this.onTap, this.semanticLabel, super.key});

  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);

    return Semantics(
      button: true,
      label: semanticLabel ?? 'Health conditions overview',
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            width: 28,
            height: 34,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: palette.accent.withValues(alpha: 0.28),
                    blurRadius: 20,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: Image.asset(
                AppAssets.avatar,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
