import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/routing/app_router.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/ambient_backdrop.dart';
import '../../../phenotype/presentation/pages/phenotype_page.dart';

/// Short branded intro. The figure scales up while a ring sweeps around it,
/// then hands the same image over to the overview screen through a Hero, so the
/// app opens on the artwork it just showed you.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  late final Animation<double> _rise = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.25, 0.75, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(_goHome);
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.phenotype);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: GestureDetector(
        // Nobody wants to sit through a splash twice, let them skip it.
        onTap: _goHome,
        child: AmbientBackdrop(
          palette: OrganPalette.healthy,
          glowAlignment: Alignment.center,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 190,
                      height: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size.square(190),
                            painter: _SweepPainter(_controller.value),
                          ),
                          Transform.scale(
                            scale: 0.6 + 0.4 * _rise.value,
                            child: Hero(
                              tag: kHeroOrgan,
                              child: Image.asset(
                                AppAssets.body,
                                height: 150,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    Opacity(
                      opacity: _fade.value,
                      child: Column(
                        children: [
                          Text(
                            'HEALTH DATA HUB',
                            style: AppTextStyles.sectionTitle.copyWith(
                              fontSize: 14,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Medical And Fitness',
                            style: AppTextStyles.caption.copyWith(
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SweepPainter extends CustomPainter {
  const _SweepPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - 6,
    );

    canvas
      ..drawArc(
        rect,
        0,
        2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.08),
      )
      ..drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * Curves.easeInOut.transform(t.clamp(0.0, 1.0)),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.4
          ..shader = SweepGradient(
            colors: [
              OrganPalette.heart.accent.withValues(alpha: 0),
              OrganPalette.heart.accent,
              OrganPalette.heart.accentSoft,
            ],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.t != t;
}
