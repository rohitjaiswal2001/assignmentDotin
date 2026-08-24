import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../app/routing/app_router.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/ambient_backdrop.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../domain/entities/condition_score.dart';
import '../../domain/entities/organ.dart';
import '../../domain/entities/organ_report.dart';
import '../../domain/usecases/get_metric_groups.dart';
import '../../domain/usecases/get_organ_report.dart';
import '../cubit/phenotype_cubit.dart';
import '../widgets/avatar_button.dart';
import '../widgets/about_panel.dart';
import '../widgets/genotype_summary.dart';
import '../widgets/horizon_arc.dart';
import '../widgets/marker_chip_grid.dart';
import '../widgets/mode_switch.dart';
import '../widgets/organ_metrics_drawer.dart';
import '../widgets/organ_stage.dart';
import '../widgets/radial_condition_gauge.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/risk_row.dart';
import '../widgets/trend_chart.dart';

const String kHeroOrgan = 'organ-hero';

class PhenotypePage extends StatelessWidget {
  const PhenotypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PhenotypeCubit(
        getOrganReport: sl<GetOrganReport>(),
        getMetricGroups: sl<GetMetricGroups>(),
      )..bootstrap(),
      child: const _PhenotypeView(),
    );
  }
}

class _PhenotypeView extends StatefulWidget {
  const _PhenotypeView();

  @override
  State<_PhenotypeView> createState() => _PhenotypeViewState();
}

class _PhenotypeViewState extends State<_PhenotypeView> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey<ScaffoldState> _scaffold = GlobalKey<ScaffoldState>();

  /// Drives the hero parallax.
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    // Only the first screenful matters for the parallax, no point rebuilding
    // once the stage is gone.
    if (_scroll.offset > 420 && _offset > 420) return;
    setState(() => _offset = _scroll.offset);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// Organ screens fall back to the body overview instead of leaving the app.
  void _goBack(
    BuildContext context,
    PhenotypeCubit cubit,
    PhenotypeState state,
  ) {
    if (!(state.report?.isOverview ?? true)) {
      cubit.selectOrgan(OrganKind.body);
      return;
    }
    Navigator.of(context).maybePop();
  }

  static OrganPalette _paletteFor(ReportMood? mood) => switch (mood) {
    ReportMood.critical => OrganPalette.heart,
    ReportMood.healthy => OrganPalette.healthy,
    ReportMood.watch => OrganPalette.lungs,
    null => OrganPalette.neutral,
  };

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PhenotypeCubit, PhenotypeState>(
      listenWhen: (a, b) =>
          a.errorMessage != b.errorMessage && b.errorMessage != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.surfaceRaised,
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
      builder: (context, state) {
        final cubit = context.read<PhenotypeCubit>();
        final palette = _paletteFor(state.report?.mood);

        return OrganPaletteScope(
          palette: palette,
          child: Scaffold(
            key: _scaffold,
            backgroundColor: Colors.transparent,
            extendBody: true,
            drawerScrimColor: AppColors.scrim,
            endDrawer: OrganMetricsDrawer(
              groups: state.groups,
              selected: state.selected,
              onSelect: cubit.selectOrgan,
            ),
            body: AmbientBackdrop(
              palette: palette,
              child: Column(
                children: [
                  AppTopBar(
                    title: 'Phenotype',
                    showBack: !(state.report?.isOverview ?? true),
                    onBack: () => _goBack(context, cubit, state),
                    trailing: AvatarButton(
                      // On the body overview the figure opens the metrics
                      // drawer; anywhere else it takes you back to the body.
                      semanticLabel: state.report?.isOverview ?? false
                          ? 'Open organ metrics'
                          : 'Health conditions overview',
                      onTap: () => state.report?.isOverview ?? false
                          ? _scaffold.currentState?.openEndDrawer()
                          : cubit.selectOrgan(OrganKind.body),
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: AppMotion.normal,
                      switchInCurve: AppMotion.enter,
                      child: state.report == null
                          ? _Placeholder(state: state, onRetry: cubit.retry)
                          : _ReportScroll(
                              key: ValueKey(
                                '${state.selected.name}-${state.mode.name}',
                              ),
                              controller: _scroll,
                              state: state,
                              parallax: _offset,
                              onModeChanged: cubit.switchMode,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReportScroll extends StatelessWidget {
  const _ReportScroll({
    required this.controller,
    required this.state,
    required this.parallax,
    required this.onModeChanged,
    super.key,
  });

  final ScrollController controller;
  final PhenotypeState state;
  final double parallax;
  final ValueChanged<ViewMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final report = state.report!;
    final overview = report.isOverview;
    final isPhenotype = state.mode == ViewMode.phenotype;
    final sections = <Widget>[
      // The toggle only exists on the whole-body overview in the design.
      if (overview) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: ModeSwitch(mode: state.mode, onChanged: onModeChanged),
        ),
        const SizedBox(height: 26),
      ] else
        const SizedBox(height: 10),

      SectionHeading(
        isPhenotype ? report.overviewTitle : 'Genotype Overview',
        strong: overview,
      ),
      const SizedBox(height: 6),

      if (isPhenotype) ...[
        // Parallax: the stage drifts up slower than the rest of the page.
        Transform.translate(
          offset: Offset(0, parallax * 0.18),
          child: Opacity(
            opacity: (1 - parallax / 460).clamp(0.0, 1.0),
            child: OrganStage(
              imagePath: report.heroImagePath,
              heroScale: report.heroScale,
              markers: report.markers,
              heroTag: kHeroOrgan,
              tall: overview,
              onMarkerTap: (_) => _openDetail(context),
            ),
          ),
        ),
      ] else ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GenotypeSummary(report: report),
        ),
        const SizedBox(height: 22),
      ],

      if (isPhenotype && report.trend != null) ...[
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TrendChart(series: report.trend!),
        ),
      ],

      if (isPhenotype && report.about != null) ...[
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: AboutPanel(block: report.about!),
        ),
      ],

      if (isPhenotype) ...[
        const SizedBox(height: 26),
        SectionHeading(report.score.title),
        const SizedBox(height: 10),
        _Dial(score: report.score),
        const SizedBox(height: 18),
      ],

      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13),
        child: RecommendationCard(recommendation: report.recommendation),
      ),
      const SizedBox(height: 26),

      if (report.strengths.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MarkerChipGrid(
            title: 'Strengths :',
            chips: report.strengths,
            kind: ChipKind.strength,
          ),
        ),
        const SizedBox(height: 22),
      ],

      if (report.weaknesses.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: MarkerChipGrid(
            title: 'Weakness :',
            chips: report.weaknesses,
            kind: ChipKind.weakness,
          ),
        ),
        const SizedBox(height: 26),
      ],

      SectionHeading(report.riskTitle),
      const SizedBox(height: 14),
      for (final item in report.risks)
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 0, 13, 12),
          child: RiskRow(item: item, onTap: () => _openDetail(context)),
        ),
      const SizedBox(height: 40),
    ];

    return CustomScrollView(
      controller: controller,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverList(
          // Builder delegate keeps the sections lazy, so each one animates in
          // right as it reaches the viewport.
          delegate: SliverChildBuilderDelegate(
            (context, index) => Reveal(child: sections[index]),
            childCount: sections.length,
          ),
        ),
      ],
    );
  }

  void _openDetail(BuildContext context) {
    Navigator.of(context).pushNamed(AppRoutes.biomarker, arguments: 'mentzer');
  }
}

/// Dial plus the horizon curve behind it. The curve peeks out either side of
/// the dark rim, exactly the way it does in the frame.
class _Dial extends StatelessWidget {
  const _Dial({required this.score});

  final ConditionScore score;

  static const double _size = 236;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _size + 30,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          const Positioned(
            left: 0,
            right: 0,
            top: _size * 0.92,
            child: HorizonArc(),
          ),
          RadialConditionGauge(score: score, size: _size),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.state, required this.onRetry});

  final PhenotypeState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.status == PhenotypeStatus.failure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.textMuted,
                size: 34,
              ),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              TextButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }

    return const Center(
      child: SizedBox(
        width: 30,
        height: 30,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
