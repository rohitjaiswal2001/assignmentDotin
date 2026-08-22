import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/organ_palette.dart';
import '../../../../core/widgets/reveal.dart';
import '../../domain/entities/organ.dart';

/// Right hand sheet with Organ Metrics / Blood Metrics / Hormone.
class OrganMetricsDrawer extends StatefulWidget {
  const OrganMetricsDrawer({
    required this.groups,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final List<MetricGroup> groups;
  final OrganKind selected;
  final ValueChanged<OrganKind> onSelect;

  @override
  State<OrganMetricsDrawer> createState() => _OrganMetricsDrawerState();
}

class _OrganMetricsDrawerState extends State<OrganMetricsDrawer> {
  /// Which expandable sections are open. First one starts open like the mock.
  final Set<int> _open = {0};

  @override
  Widget build(BuildContext context) {
    final palette = OrganPaletteScope.of(context);
    final width = MediaQuery.sizeOf(context).width * 0.68;

    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: width.clamp(240.0, 320.0),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.sheet,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(26),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 30,
                    offset: const Offset(-8, 0),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(26),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 22, 14, 24),
                  children: [
                    for (var g = 0; g < widget.groups.length; g++)
                      Reveal.staggered(
                        index: g,
                        offset: 18,
                        child: _Group(
                          group: widget.groups[g],
                          expanded: _open.contains(g),
                          accent: palette.accent,
                          selected: widget.selected,
                          onHeaderTap: () => setState(() {
                            if (!_open.remove(g)) _open.add(g);
                          }),
                          onSelect: (kind) {
                            Navigator.of(context).pop();
                            widget.onSelect(kind);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.group,
    required this.expanded,
    required this.accent,
    required this.selected,
    required this.onHeaderTap,
    required this.onSelect,
  });

  final MetricGroup group;
  final bool expanded;
  final Color accent;
  final OrganKind selected;
  final VoidCallback onHeaderTap;
  final ValueChanged<OrganKind> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: group.expandable ? onHeaderTap : null,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: group.expandable
                    ? Colors.transparent
                    : const Color(0xFF15171A),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      group.title,
                      style: AppTextStyles.screenTitle.copyWith(fontSize: 15.5),
                    ),
                  ),
                  if (group.expandable)
                    AnimatedRotation(
                      turns: expanded ? 0 : 0.5,
                      duration: AppMotion.quick,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: 0.18),
                        ),
                        child: Icon(
                          Icons.keyboard_arrow_up,
                          size: 15,
                          color: accent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.normal,
            curve: AppMotion.emphasised,
            alignment: Alignment.topCenter,
            child: expanded
                ? Column(
                    children: [
                      for (final organ in group.organs)
                        _OrganTile(
                          organ: organ,
                          isSelected: organ.kind == selected,
                          accent: accent,
                          onTap: () => onSelect(organ.kind),
                        ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _OrganTile extends StatelessWidget {
  const _OrganTile({
    required this.organ,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  final Organ organ;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: organ.available ? 1 : 0.45,
      child: InkWell(
        onTap: organ.available ? onTap : null,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: AppMotion.quick,
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      accent.withValues(alpha: 0.22),
                      Colors.white.withValues(alpha: 0.02),
                    ],
                  )
                : null,
          ),
          child: Row(
            children: [
              Image.asset(
                organ.iconPath,
                width: isSelected ? 40 : 30,
                height: isSelected ? 40 : 30,
                filterQuality: FilterQuality.medium,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: AppMotion.quick,
                  style: AppTextStyles.bodyStrong.copyWith(
                    fontSize: isSelected ? 17 : 14,
                    color: isSelected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                  child: Text(organ.label),
                ),
              ),
              if (!organ.available)
                const Icon(Icons.lock_outline, size: 14, color: AppColors.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}
