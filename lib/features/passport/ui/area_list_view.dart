import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../domain/city_map.dart';
import 'city_map_painter.dart';
import 'city_map_view.dart' show areaSpoken;

/// Every area as a row, for anyone who would rather not use the map.
class AreaListView extends StatelessWidget {
  const AreaListView({super.key, required this.map, required this.passport});

  final CityMap map;
  final CityPassport passport;

  /// Open areas first, the fullest at the top.
  static List<MapArea> sorted(CityMap map, CityPassport p) {
    int rank(MapArea a) => p.areas[a.id]?.isLive ?? false ? 1 + p.areas[a.id]!.completed : 0;
    return map.areas.toList()..sort((a, b) {
      final r = rank(b).compareTo(rank(a));
      return r != 0 ? r : a.name.compareTo(b.name);
    });
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Column(
      children: <Widget>[for (final a in sorted(map, passport)) AreaRow(area: a, progress: passport.areas[a.id], onTap: () => context.push(Routes.area(a.id)))],
    ),
  );
}

class AreaRow extends StatelessWidget {
  const AreaRow({super.key, required this.area, required this.progress, required this.onTap});

  final MapArea area;
  final AreaProgress? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final open = p != null && p.isLive;
    return Semantics(
      button: true,
      label: areaSpoken(area.name, p),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                Container(
                  width: AppSizes.iconMd,
                  height: AppSizes.iconMd,
                  decoration: BoxDecoration(
                    color: areaFill(p),
                    shape: BoxShape.circle,
                    border: Border.all(width: AppSizes.outline, color: open ? AppColors.ink : AppColors.locked),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(area.name, style: AppText.title),
                      Text(open ? '${p.tier.label} · ${p.shown} of ${p.rules.goldAt}' : 'Coming soon', style: AppText.caption),
                    ],
                  ),
                ),
                const AppIcon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
