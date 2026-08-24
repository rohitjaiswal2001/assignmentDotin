import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/ambient_backdrop.dart';
import '../../../../core/widgets/animated_counter.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../domain/entities/biomarker_detail.dart';
import '../../domain/usecases/get_biomarker_detail.dart';
import '../cubit/biomarker_cubit.dart';
import '../widgets/arc_meter.dart';
import '../widgets/impact_tile.dart';
import '../widgets/range_legend.dart';

/// "Details" screen from the design - one biomarker, its dial, its ranges and
/// the explanation underneath.
class BiomarkerDetailPage extends StatelessWidget {
  const BiomarkerDetailPage({required this.biomarkerId, super.key});

  final String biomarkerId;

  /// Warm amber backdrop, different from the organ screens on purpose.
  static const OrganPalette _palette = OrganPalette(
    accent: Color(0xFFE9A23B),
    accentSoft: Color(0xFFF7CE7E),
    glow: Color(0xFF7A4A12),
    backdrop: [Color(0xFF4A2E0C), Color(0xFF150C04), Color(0xFF050403)],
    gaugeTrack: Color(0xFF241804),
    gaugeSweep: [Color(0xFFFFD37A), Color(0xFFE9A23B), Color(0xFF7A4A12)],
    dialRing: [Color(0xFFF0A62A), Color(0xFFF8D28C)],
    dialTick: Color(0xFFFFB020),
    dialBar: Color(0xFFFF8A2C),
    dialDonut: [Color(0xFF8A5410), Color(0xFF5C380B)],
    cardTint: [Color(0xFF2A1B06), Color(0xFF140D04), Color(0xFF070502)],
    glowAsset: AppAssets.glowYellow,
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          BiomarkerCubit(sl<GetBiomarkerDetail>())..load(biomarkerId),
      child: OrganPaletteScope(
        palette: _palette,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: AmbientBackdrop(
            palette: _palette,
            glowAlignment: const Alignment(0, -0.92),
            glowScale: 1,
            softGlow: true,
            dimBottom: true,
            child: BlocBuilder<BiomarkerCubit, BiomarkerState>(
              builder: (context, state) {
                final detail = state.detail;
                if (detail == null) {
                  return const Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                return _DetailBody(
                  detail: detail,
                  openImpacts: state.openImpacts,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail, required this.openImpacts});

  final BiomarkerDetail detail;
  final Set<int> openImpacts;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BiomarkerCubit>();

    final sections = <Widget>[
      const SizedBox(height: 18),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _Reading(detail: detail),
      ),
      const SizedBox(height: 6),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: ArcMeter(stops: detail.dialStops, fraction: detail.dialFraction),
      ),
      const SizedBox(height: 14),
      Center(child: _StatusPill(detail: detail)),
      const SizedBox(height: 30),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'RANGES',
          style: AppTextStyles.sectionTitle.copyWith(fontSize: 17),
        ),
      ),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: RangeLegend(bands: detail.bands),
      ),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          detail.impactHeading,
          style: AppTextStyles.cardHeading.copyWith(
            fontSize: 13.5,
            color: AppColors.textMuted,
          ),
        ),
      ),
      const SizedBox(height: 14),
      for (var i = 0; i < detail.impacts.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ImpactTile(
            factor: detail.impacts[i],
            expanded: openImpacts.contains(i),
            onTap: () => cubit.toggleImpact(i),
          ),
        ),
      const SizedBox(height: 18),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              detail.aboutTitle,
              style: AppTextStyles.caption.copyWith(
                fontSize: 17,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              detail.about,
              style: AppTextStyles.caption.copyWith(
                fontSize: 15,
                height: 1.5,
                color: const Color(0xFFE4E6EA),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 44),
    ];

    return Column(
      children: [
        AppTopBar(
          title: detail.name,
          titleStyle: AppTextStyles.sectionTitle.copyWith(fontSize: 19),
        ),
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Reveal(child: sections[index]),
                  childCount: sections.length,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading({required this.detail});

  final BiomarkerDetail detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AnimatedCounter(
              value: detail.value,
              fractionDigits: 1,
              style: AppTextStyles.gaugeValue.copyWith(fontSize: 34),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                detail.unit,
                style: AppTextStyles.body.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
        Text(
          detail.status,
          style: AppTextStyles.caption.copyWith(color: AppColors.textFaint),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.detail});

  final BiomarkerDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFFB800)),
        color: Colors.black.withValues(alpha: 0.45),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            detail.statusLabel,
            style: AppTextStyles.dialLabel.copyWith(
              fontSize: 15,
              color: const Color(0xFFFFE9A8),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            detail.value.toStringAsFixed(1),
            style: AppTextStyles.dialLabel.copyWith(
              fontSize: 17,
              color: const Color(0xFFFFB800),
            ),
          ),
        ],
      ),
    );
  }
}
