import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';
import '../common/gamification_providers.dart';

/// Stylised city map: explored areas green, the suggested one yellow-dashed.
class NeighbourhoodMapScreen extends ConsumerStatefulWidget {
  const NeighbourhoodMapScreen({super.key});

  @override
  ConsumerState<NeighbourhoodMapScreen> createState() => _NeighbourhoodMapScreenState();
}

class _NeighbourhoodMapScreenState extends ConsumerState<NeighbourhoodMapScreen> {
  String? _cityId;
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(currentCityProvider).value;
    final cities = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.isLive).toList();
    final cityId = _cityId ?? current?.id;
    final map = cityId == null ? null : ref.watch(neighbourhoodMapProvider(cityId));
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.passport),
      topBar: const TopBar(title: 'Neighbourhood map', fallbackRoute: Routes.passport),
      body: Column(
        children: <Widget>[
          if (cities.length > 1)
            ChipRow(
              children: <Widget>[
                for (final c in cities)
                  AppChip(
                    label: c.name,
                    selected: c.id == cityId,
                    onTap: () => setState(() {
                      _cityId = c.id;
                      _selected = null;
                    }),
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: map == null
                ? const SkeletonList(count: 3)
                : AsyncView<NeighbourhoodMapVm>(
                    value: map,
                    onRetry: () => ref.invalidate(neighbourhoodMapProvider(cityId!)),
                    skeleton: const Padding(padding: EdgeInsets.all(AppSpacing.page), child: SkeletonBox(height: 320)),
                    builder: (context, v) => _MapBody(vm: v, selected: _selected, onSelect: (id) => setState(() => _selected = id)),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MapBody extends StatelessWidget {
  const _MapBody({required this.vm, required this.selected, required this.onSelect});

  final NeighbourhoodMapVm vm;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final explored = vm.explored.length;
    final total = vm.neighbourhoods.length;
    final sel = vm.neighbourhoods.where((n) => n.id == selected).firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.navClearance),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('$explored of $total explored in ${vm.city.name}', style: AppText.h3),
              const SizedBox(height: AppSpacing.xs),
              ProgressBar(value: total == 0 ? 0 : explored / total, color: AppColors.mapExplored),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final size = Size(c.maxWidth, c.maxHeight);
                      return Semantics(
                        label:
                            'Map of ${vm.city.name}. Explored: ${vm.neighbourhoods.where((n) => vm.explored.containsKey(n.id)).map((n) => n.name).join(', ')}',
                        child: GestureDetector(
                          onTapUp: (d) {
                            for (final n in vm.neighbourhoods) {
                              if (_NeighbourhoodPainter.pathFor(n, size).contains(d.localPosition)) {
                                onSelect(n.id == selected ? null : n.id);
                                return;
                              }
                            }
                            onSelect(null);
                          },
                          child: CustomPaint(
                            size: size,
                            painter: _NeighbourhoodPainter(
                              hoods: vm.neighbourhoods,
                              explored: vm.explored.keys.toSet(),
                              suggestedId: vm.suggestedId,
                              selectedId: selected,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  _Legend(color: AppColors.mapExplored, label: 'Explored'),
                  _Legend(color: AppColors.sun, label: 'Suggested next', dashed: true),
                  _Legend(color: AppColors.mapLand, label: 'Not yet'),
                ],
              ),
              if (sel != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  color: AppColors.skyLight,
                  shadow: false,
                  child: Row(
                    children: <Widget>[
                      Icon(vm.explored.containsKey(sel.id) ? Icons.check_circle_rounded : Icons.explore_outlined),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          vm.explored.containsKey(sel.id) ? '${sel.name} · explored ${vm.explored[sel.id]!.longDate}' : '${sel.name} · not explored yet',
                          style: AppText.bodyStrong,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (vm.suggestion != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                Text('Explore ${vm.neighbourhoods.where((n) => n.id == vm.suggestedId).firstOrNull?.name ?? 'somewhere new'} next', style: AppText.h3),
                const SizedBox(height: AppSpacing.sm),
                ExperienceTile(vm: vm.suggestion!, compact: true, heroScope: 'map'),
              ] else if (explored == total && total > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const EmptyState(compact: true, icon: Icons.emoji_events_rounded, title: 'You’ve explored every area!', message: 'Try another city next.'),
              ],
              const SizedBox(height: AppSpacing.xl),
              Semantics(header: true, child: const Text('Neighbourhoods', style: AppText.h3)),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: <Widget>[
                  for (final (i, n) in vm.neighbourhoods.indexed)
                    _HoodSticker(
                      name: n.name,
                      explored: vm.explored.containsKey(n.id),
                      suggested: n.id == vm.suggestedId,
                      angle: i.isEven ? -2 : 2,
                      onTap: () => onSelect(n.id),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One area: marigold with a tick when explored, sky when suggested next,
/// dashed white when not yet.
class _HoodSticker extends StatelessWidget {
  const _HoodSticker({required this.name, required this.explored, required this.suggested, required this.angle, required this.onTap});

  final String name;
  final bool explored;
  final bool suggested;
  final double angle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (explored) ...const <Widget>[Icon(Icons.check_rounded, size: AppSizes.iconSm), SizedBox(width: AppSpacing.xs)],
        Flexible(child: Text(name, style: AppText.chip)),
      ],
    );
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md);
    return Semantics(
      button: true,
      label: '$name, ${explored ? 'explored' : (suggested ? 'suggested next' : 'not yet')}',
      excludeSemantics: true,
      child: Transform.rotate(
        angle: AppTilt.radians(angle),
        child: !explored && !suggested
            ? DashedBox(radius: AppRadii.sm, color: AppColors.surface, padding: padding, onTap: onTap, child: label)
            : GestureDetector(
                onTap: onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
                  padding: padding,
                  decoration: BoxDecoration(
                    color: explored ? AppColors.sun : AppColors.sky,
                    borderRadius: AppRadii.smR,
                    border: Border.all(width: AppSizes.outline),
                    boxShadow: AppShadows.pop,
                  ),
                  child: label,
                ),
              ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.dashed = false});

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: dashed ? AppColors.sunLight : color,
            borderRadius: AppRadii.xsR,
            border: Border.all(color: dashed ? AppColors.sun : AppColors.line, width: dashed ? 2 : 1),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: AppText.caption),
      ],
    );
  }
}

class _NeighbourhoodPainter extends CustomPainter {
  _NeighbourhoodPainter({required this.hoods, required this.explored, required this.suggestedId, required this.selectedId});

  final List<Neighbourhood> hoods;
  final Set<String> explored;
  final String? suggestedId;
  final String? selectedId;

  static const double _inset = 6;

  static Path pathFor(Neighbourhood n, Size size) {
    final w = size.width - _inset * 2;
    final h = size.height - _inset * 2;
    final path = Path();
    for (final (i, p) in n.polygon.indexed) {
      final o = Offset(_inset + p[0] * w, _inset + p[1] * h);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    return path..close();
  }

  static Offset centroid(Neighbourhood n, Size size) {
    var x = 0.0;
    var y = 0.0;
    for (final p in n.polygon) {
      x += p[0];
      y += p[1];
    }
    final c = n.polygon.isEmpty ? 1 : n.polygon.length;
    return Offset(_inset + x / c * (size.width - _inset * 2), _inset + y / c * (size.height - _inset * 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final water = Paint()..color = AppColors.mapWater;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppRadii.md)), water);
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.surface;
    Path? suggested;
    for (final n in hoods) {
      final path = pathFor(n, size);
      final isExplored = explored.contains(n.id);
      final fill = Paint()
        ..color = isExplored
            ? AppColors.mapExplored
            : n.id == suggestedId
            ? AppColors.sunLight
            : AppColors.mapLand;
      canvas.drawPath(path, fill);
      canvas.drawPath(path, border);
      if (n.id == suggestedId) suggested = path;
      if (n.id == selectedId) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = AppColors.ink,
        );
      }
    }
    if (suggested != null) _dashed(canvas, suggested);
    for (final n in hoods) {
      final c = centroid(n, size);
      final tp = TextPainter(
        text: TextSpan(
          text: n.name,
          style: AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700, fontSize: math.max(9, size.width / 34)),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: size.width / 4);
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _dashed(Canvas canvas, Path path) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.sun;
    for (final ui.PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 8, m.length)), paint);
        d += 14;
      }
    }
  }

  @override
  bool shouldRepaint(_NeighbourhoodPainter old) =>
      old.hoods != hoods || old.explored != explored || old.suggestedId != suggestedId || old.selectedId != selectedId;
}
