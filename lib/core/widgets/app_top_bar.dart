import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

/// Back arrow + centred title + whatever the screen wants on the right.
///
/// The arrow is hand drawn instead of using [Icons.arrow_back] - the one in the
/// mock has a much longer tail and a thinner stroke than the Material glyph.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    required this.title,
    this.onBack,
    this.trailing,
    this.showBack = true,
    this.titleStyle,
    super.key,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  /// The overview is the home screen, there is nothing behind it to go back to.
  final bool showBack;

  final TextStyle? titleStyle;

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 58,
        child: Row(
          children: [
            const SizedBox(width: 14),
            if (showBack)
              BackChevron(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
              )
            else
              const SizedBox(width: 44),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle ?? AppTextStyles.screenTitle,
              ),
            ),
            SizedBox(
              width: 58,
              child: Center(child: trailing ?? const SizedBox.shrink()),
            ),
          ],
        ),
      ),
    );
  }
}

class BackChevron extends StatelessWidget {
  const BackChevron({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: const Padding(
          padding: EdgeInsets.all(9),
          child: CustomPaint(size: Size(26, 18), painter: _ArrowPainter()),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;

    canvas
      ..drawLine(Offset(0.5, y), Offset(size.width, y), paint)
      ..drawPath(
        Path()
          ..moveTo(size.height * 0.62, y - size.height * 0.46)
          ..lineTo(0.5, y)
          ..lineTo(size.height * 0.62, y + size.height * 0.46),
        paint,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => false;
}
