import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/motion/motion.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../domain/area_quest.dart';
import '../domain/city_map.dart';
import 'city_map_painter.dart';
import 'map_spots.dart';

/// "Ghatkopar, Bronze, 4 of 10 done".
String areaSpoken(String name, AreaProgress? p) {
  if (p == null || !p.isLive) return '$name, coming soon';
  if (p.isGold) return '$name, gold, area complete';
  return '$name, ${p.tier == Tier.none ? 'not started' : p.tier.label}, ${p.completed} of ${p.rules.goldAt} done';
}

/// The city in its real shape. Pinch, pan and tap an area; the chosen one
/// fills the card and shows its quests as pins.
class CityMapView extends StatefulWidget {
  const CityMapView({
    super.key,
    required this.map,
    required this.passport,
    required this.onArea,
    required this.onQuest,
    this.selectedArea,
    this.quests = const <AreaQuest>[],
    this.selectedQuest,
    this.spots,
    this.onSpot,
    this.you,
  });

  /// Activities to pin instead of quests: the "Near you" view. Null shows
  /// quests.
  final List<MapSpot>? spots;
  final ValueChanged<MapSpot>? onSpot;

  /// Where the person is, when they share it.
  final (double, double)? you;

  final CityMap map;
  final CityPassport passport;
  final String? selectedArea;

  /// Quests of the chosen area.
  final List<AreaQuest> quests;
  final String? selectedQuest;

  /// Null clears the choice.
  final ValueChanged<String?> onArea;
  final ValueChanged<AreaQuest> onQuest;

  /// Small neighbours whose names would crowd the city view.
  static const Set<String> hiddenAtCity = <String>{
    'matunga',
    'santacruz',
    'andheri-e',
    'parel',
    'kurla'
  };

  @override
  State<CityMapView> createState() => _CityMapViewState();
}

class _CityMapViewState extends State<CityMapView>
    with TickerProviderStateMixin {
  final TransformationController _transform = TransformationController();
  late final AnimationController _move =
      AnimationController(vsync: this, duration: AppDurations.camera)
        ..addListener(_step);
  late final AnimationController _ink =
      AnimationController(vsync: this, duration: MotionTokens.hero)
        ..addListener(_inkStep);
  Matrix4Tween? _tween;
  MapCamera? _camera;
  String? _inkAreaId;
  AreaProgress? _inkFrom;

  /// The person moved the map themselves since the last choice.
  bool _moved = false;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransform);
    _ink.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _inkAreaId = null;
          _inkFrom = null;
        });
      }
    });
  }

  @override
  void didUpdateWidget(CityMapView old) {
    super.didUpdateWidget(old);
    for (final entry in widget.passport.areas.entries) {
      final before = old.passport.areas[entry.key];
      if (before != null && before.completed < entry.value.completed) {
        _startInk(entry.key, before);
        break;
      }
    }
    if (old.selectedArea != widget.selectedArea) {
      _moved = false;
      _focusSoon();
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _ink.dispose();
    _transform.dispose();
    super.dispose();
  }

  double get _zoom => _transform.value.getMaxScaleOnAxis();

  void _onTransform() {
    final z = _zoom > 1.01;
    if (z != _zoomed) setState(() => _zoomed = z);
  }

  void _step() =>
      _transform.value = _tween!.transform(Curves.ease.transform(_move.value));

  void _inkStep() {
    if (mounted) setState(() {});
  }

  void _startInk(String areaId, AreaProgress before) {
    _inkAreaId = areaId;
    _inkFrom = before;
    if (MotionSettings.instance.reduceMotion ||
        MediaQuery.disableAnimationsOf(context)) {
      _ink.value = 1;
      return;
    }
    _ink.forward(from: 0);
  }

  /// After layout, because the sheet changes the card's height.
  void _focusSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus();
      });

  void _focus() {
    final camera = _camera;
    if (camera == null) return;
    final area = widget.selectedArea == null
        ? null
        : widget.map.area(widget.selectedArea!);
    if (area == null) return _goTo(Matrix4.identity());
    final f = camera.focus(area.bounds);
    _goTo(_matrix(f.zoom, f.shift));
  }

  static Matrix4 _matrix(double zoom, Offset shift) => Matrix4.identity()
    ..translateByDouble(shift.dx, shift.dy, 0, 1)
    ..scaleByDouble(zoom, zoom, 1, 1);

  void _goTo(Matrix4 target) {
    _move.stop();
    if (MediaQuery.disableAnimationsOf(context)) {
      _transform.value = target;
      return;
    }
    _tween = Matrix4Tween(begin: _transform.value.clone(), end: target);
    unawaited(_move.forward(from: 0));
  }

  void _tap(TapUpDetails d) {
    final camera = _camera!;
    final hit = widget.map.hitTest(camera.toMap(d.localPosition),
        slop: 12 / (_zoom * camera.fit));
    if (hit != null) {
      if (hit.id != widget.selectedArea) widget.onArea(hit.id);
    } else if (widget.selectedArea != null) {
      widget.onArea(null);
    } else {
      _goTo(Matrix4.identity());
    }
  }

  void _showAll() {
    if (widget.selectedArea != null) return widget.onArea(null);
    _goTo(Matrix4.identity());
  }

  void _openCluster(PinCluster<AreaQuest> c) {
    final zoom = _zoom;
    // Pins at the same spot never come apart, so open the first one.
    if (zoom >= MapCamera.maxZoom - 0.01) return widget.onQuest(c.items.first);
    _moved = true;
    final next = (zoom * 1.5).clamp(1.0, MapCamera.maxZoom);
    final centre = _camera!.viewport.center(Offset.zero);
    _goTo(_matrix(next, centre - _transform.toScene(c.at) * next));
  }

  @override
  Widget build(BuildContext context) {
    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
          color: AppColors.mapWater, borderRadius: AppRadii.groupR),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadii.groupR,
        border: Border.all(width: AppSizes.outline),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final size = c.biggest;
          if (_camera?.viewport != size) {
            final first = _camera == null;
            _camera = MapCamera(viewport: size, map: widget.map.size);
            if (!_moved && (widget.selectedArea != null || !first)) {
              _focusSoon();
            }
          }
          final camera = _camera!;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              const RepaintBoundary(
                  child: CustomPaint(painter: WaterPainter())),
              // Zoomed in, a drag moves the map; zoomed out, it scrolls the page.
              MediaQuery(
                data: MediaQuery.of(context).copyWith(
                    gestureSettings: _zoomed
                        ? const DeviceGestureSettings(touchSlop: 6)
                        : null),
                child: InteractiveViewer(
                  transformationController: _transform,
                  minScale: 1,
                  maxScale: MapCamera.maxZoom,
                  panEnabled: _zoomed,
                  boundaryMargin: EdgeInsets.symmetric(
                      horizontal: size.width / 4, vertical: size.height / 4),
                  onInteractionStart: (_) {
                    _move.stop();
                  },
                  onInteractionUpdate: (d) {
                    if (d.scale != 1 || d.focalPointDelta != Offset.zero) {
                      _moved = true;
                    }
                  },
                  onInteractionEnd: (_) {
                    if (!_zoomed) _goTo(Matrix4.identity());
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: _tap,
                    excludeFromSemantics: true,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: size,
                        painter: CityMapPainter(
                          map: widget.map,
                          progress: widget.passport.areas,
                          camera: camera,
                          transform: _transform,
                          selectedId: widget.selectedArea,
                          inkAreaId: _inkAreaId,
                          inkProgress: _ink.value,
                          inkFrom: _inkFrom,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: _transform,
                builder: (context, _) => Stack(
                    clipBehavior: Clip.hardEdge,
                    children: _overlay(context, camera)),
              ),
              Positioned(
                  right: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                  // Clear of the share button in the corner.
                  left: AppSizes.tapTarget + AppSpacing.sm,
                  child: _Credit(widget.map.attribution,
                      url: widget.map.licenseUrl)),
              if (widget.selectedArea != null || _zoomed)
                Positioned(
                  left: AppSpacing.sm,
                  top: AppSpacing.sm,
                  child: _MapPill(
                      label: 'All ${widget.map.cityName}',
                      icon: Icons.zoom_out_map_rounded,
                      onTap: _showAll),
                )
              else
                const Positioned(
                  right: AppSpacing.sm,
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: IgnorePointer(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: _MapPill(label: 'Tap an area · pinch to zoom'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          'Map of ${widget.map.cityName} areas, ${widget.map.areas.length} areas. Use the list button for a list.',
      child: card,
    );
  }

  List<Widget> _overlay(BuildContext context, MapCamera camera) {
    final m = _transform.value;
    final view = Offset.zero & camera.viewport;
    Offset onScreen(Offset mapPoint) =>
        MatrixUtils.transformPoint(m, camera.toScene(mapPoint));

    final out = <Widget>[];
    final cityView = widget.selectedArea == null && _zoom < 1.2;
    if (cityView) {
      for (final w in widget.map.waterLabels) {
        out.add(
          _At(
            onScreen(w.at),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RotatedBox(
                  quarterTurns: w.vertical ? 3 : 0,
                  child: Text(
                    w.text,
                    style: AppText.overline
                        .copyWith(fontSize: 8, color: AppColors.mapWaterText),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    // Names, in a fixed order; one that would touch another is left out.
    final scaler = TextScaler.linear(
        MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4));
    final style = AppText.caption.copyWith(
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        fontSize: cityView ? 9 : 11,
        height: 1.1);
    final taken = <Rect>[
      // "All Mumbai" or the hint, the share button and the credit line.
      if (!cityView) const Rect.fromLTWH(0, 0, 140, 56),
      if (cityView) Rect.fromLTWH(view.width - 170, 0, 170, 34),
      Rect.fromLTWH(0, view.height - 48, 48, 48),
      Rect.fromLTWH(view.width * 0.3, view.height - 26, view.width * 0.7, 26),
    ];
    for (final a in widget.map.areas) {
      if (a.id == widget.selectedArea) continue;
      final at = onScreen(a.label);
      if (!view.contains(at)) continue;
      out.add(
        _At(
          at,
          child: Semantics(
            button: true,
            label: areaSpoken(a.name, widget.passport.areas[a.id]),
            onTap: () => widget.onArea(a.id),
            child: const SizedBox.square(dimension: AppSizes.tapTarget),
          ),
        ),
      );
      if (cityView && CityMapView.hiddenAtCity.contains(a.id)) continue;
      final painter = TextPainter(
        text: TextSpan(text: a.shortName, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final box = Rect.fromCenter(
          center: at, width: painter.width + 4, height: painter.height + 2);
      painter.dispose();
      final inside =
          view.contains(box.topLeft) && view.contains(box.bottomRight);
      if (!inside || taken.any((r) => r.overlaps(box))) continue;
      taken.add(box);
      out.add(
        _At(
          at,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Opacity(
                opacity: cityView ? 1 : 0.75,
                child: _Halo(a.shortName, style: style, scaler: scaler),
              ),
            ),
          ),
        ),
      );
    }

    if (widget.spots case final spots?) {
      _spots(out, spots, onScreen, view, taken);
      return out;
    }
    if (widget.selectedArea == null) return out;
    AreaQuest? chosen;
    final pins = <(AreaQuest, Offset)>[];
    for (final q in widget.quests) {
      if (q.place == null || q.areaId != widget.selectedArea) continue;
      if (q.id == widget.selectedQuest) {
        chosen = q;
        continue;
      }
      pins.add((
        q,
        onScreen(widget.map.projection.toMap(q.place!.lat, q.place!.lng))
      ));
    }
    for (final c in PinCluster.group(pins)) {
      if (!view.inflate(20).contains(c.at)) continue;
      final q = c.items.first;
      out.add(
        _At(
          c.at,
          key: ValueKey<String>('pin-${q.id}'),
          child: c.items.length == 1
              ? QuestPin(quest: q, onTap: () => widget.onQuest(q))
              : QuestClusterPin(
                  numbers: <int>[for (final x in c.items) x.sort],
                  onTap: () => _openCluster(c)),
        ),
      );
    }
    if (chosen case final q?) {
      out.add(
        _At(
          onScreen(widget.map.projection.toMap(q.place!.lat, q.place!.lng)),
          key: ValueKey<String>('pin-${q.id}'),
          child: QuestPin(
              quest: q, selected: true, onTap: () => widget.onQuest(q)),
        ),
      );
    }
    return out;
  }
}

extension on _CityMapViewState {
  /// Activity pins. Each has its name beside it unless that would run into
  /// another; crowded ones are just the bubble.
  void _spots(List<Widget> out, List<MapSpot> spots, Offset Function(Offset) onScreen, Rect view, List<Rect> taken) {
    if (widget.you case final y?) {
      final at = onScreen(widget.map.projection.toMap(y.$1, y.$2));
      if (view.contains(at)) out.add(_At(at, child: const IgnorePointer(child: YouDot())));
    }
    // Area names stay readable under the pins, but the pins win.
    final placed = <Rect>[...taken.take(taken.length.clamp(0, 4))];
    const r = SpotPin.bubble / 2;
    for (final s in spots) {
      final at = onScreen(widget.map.projection.toMap(s.lat, s.lng));
      if (!view.deflate(r).contains(at)) continue;
      final dot = Rect.fromCircle(center: at, radius: r);
      if (placed.any((p) => p.overlaps(dot.deflate(8)))) continue;
      final label = Rect.fromLTWH(at.dx + r, at.dy - 16, SpotPin.labelWidth + AppSpacing.xs, 32);
      final roomy = view.contains(label.bottomRight) && !placed.any((p) => p.overlaps(label));
      placed
        ..add(dot)
        ..addAll(<Rect>[if (roomy) label]);
      out.add(
        Positioned(
          key: ValueKey<String>('spot-${s.id}'),
          left: at.dx - r,
          top: at.dy - r,
          child: SpotPin(spot: s, showLabel: roomy, onTap: () => widget.onSpot?.call(s)),
        ),
      );
    }
  }
}

/// Centres [child] on a point of the card.
class _At extends StatelessWidget {
  const _At(this.at, {super.key, required this.child});

  final Offset at;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
        left: at.dx,
        top: at.dy,
        child: FractionalTranslation(
            translation: const Offset(-0.5, -0.5), child: child),
      );
}

/// Ink text with a white edge, readable on any fill.
class _Halo extends StatelessWidget {
  const _Halo(this.text, {required this.style, required this.scaler});

  final String text;
  final TextStyle style;
  final TextScaler scaler;

  @override
  Widget build(BuildContext context) => Stack(
        children: <Widget>[
          Text(
            text,
            textScaler: scaler,
            style: style
                .copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 3
                    ..strokeJoin = StrokeJoin.round
                    ..color = AppColors.surface,
                )
                .withoutColor(),
          ),
          Text(text, textScaler: scaler, style: style),
        ],
      );
}

extension on TextStyle {
  /// A style can't have both a colour and a foreground paint.
  TextStyle withoutColor() => TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        foreground: foreground,
      );
}

class _Credit extends StatelessWidget {
  const _Credit(this.text, {this.url});

  final String text;
  final String? url;

  Future<void> _open(BuildContext context) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse(url!),
          mode: LaunchMode.externalApplication);
    } on Object {
      // Said below.
    }
    if (!ok && context.mounted) {
      Toast.show(context, 'Couldn’t open the licence. It’s also in Settings.',
          kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomRight,
        // Only the pill takes taps, so the map around it still works.
        child: Semantics(
          link: url != null,
          label: url == null ? text : '$text. Read the licence',
          excludeSemantics: true,
          onTap: url == null ? null : () => _open(context),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: url == null ? null : () => _open(context),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm - 2, vertical: AppSpacing.xxs),
              decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.8),
                  borderRadius: AppRadii.pillR),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(text,
                    style: AppText.caption.copyWith(fontSize: 8, height: 1.2)),
              ),
            ),
          ),
        ),
      );
}

class _MapPill extends StatelessWidget {
  const _MapPill({required this.label, this.icon, this.onTap});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final button = onTap != null;
    final pill = Container(
      padding: EdgeInsets.symmetric(
          horizontal: button ? AppSpacing.md : AppSpacing.sm + 2,
          vertical: button ? AppSpacing.sm : AppSpacing.xs),
      decoration: BoxDecoration(
        color: button
            ? AppColors.surface
            : AppColors.surface.withValues(alpha: 0.85),
        borderRadius: AppRadii.pillR,
        border: button ? Border.all(width: AppSizes.outline) : null,
        boxShadow: button ? AppShadows.popSmall : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            AppIcon(icon, size: AppSizes.iconSm),
            const SizedBox(width: AppSpacing.xs)
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: TextScaler.linear(
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4)),
              style: button
                  ? AppText.chip.copyWith(fontWeight: FontWeight.w800)
                  : AppText.caption.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
    if (!button) return pill;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        pop: true,
        builder: (_, _) => ConstrainedBox(
          constraints: const BoxConstraints(
              minHeight: AppSizes.tapTarget, minWidth: AppSizes.tapTarget),
          child: Align(
              alignment: Alignment.topLeft,
              widthFactor: 1,
              heightFactor: 1,
              child: pill),
        ),
      ),
    );
  }
}

/// A small round button for a corner of the map, the size of a pin with a full
/// tap target.
class MapIconButton extends StatelessWidget {
  const MapIconButton(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: Pressable(
          onTap: onTap,
          pop: true,
          builder: (_, _) => SizedBox.square(
            dimension: AppSizes.tapTarget,
            child: Center(
              child: _PinCircle(
                  color: AppColors.surface, child: AppIcon(icon, size: 16)),
            ),
          ),
        ),
      );
}

Color questColor(QuestKind k) => switch (k) {
      QuestKind.booked => AppColors.sun,
      QuestKind.selfGuided => AppColors.sky,
      QuestKind.seasonal => AppColors.lilac,
      QuestKind.social => AppColors.mint,
    };

/// A numbered quest on the map. The circle is 30 px, the tap target 44.
class QuestPin extends StatelessWidget {
  const QuestPin(
      {super.key,
      required this.quest,
      required this.onTap,
      this.selected = false});

  final AreaQuest quest;
  final VoidCallback onTap;
  final bool selected;

  static const double size = 30;

  @override
  Widget build(BuildContext context) => _PinTarget(
        label:
            'Quest ${quest.sort}: ${quest.title}, ${quest.done ? 'done' : 'not done'}',
        selected: selected,
        onTap: onTap,
        child: Transform.scale(
          scale: selected ? 1.2 : 1,
          child: _PinCircle(
            color: selected
                ? AppColors.ink
                : (quest.done ? AppColors.mint : questColor(quest.kind)),
            child: quest.done && !selected
                ? const AppIcon(Icons.check_rounded, size: 18)
                : Text(
                    '${quest.sort}',
                    textScaler: TextScaler.noScaling,
                    style: AppText.chip.copyWith(
                        fontSize: 13,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: selected ? AppColors.onInk : AppColors.ink),
                  ),
          ),
        ),
      );
}

/// Quests too close together to show apart.
class QuestClusterPin extends StatelessWidget {
  const QuestClusterPin(
      {super.key, required this.numbers, required this.onTap});

  final List<int> numbers;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _PinTarget(
        label: 'Quests ${numbers.join(', ')}, close together. Zoom in',
        onTap: onTap,
        // Two circles, so a bubble of five isn't mistaken for quest five.
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Transform.translate(
              offset: const Offset(5, -4),
              child: const _PinCircle(
                  color: AppColors.track, child: SizedBox.shrink()),
            ),
            _PinCircle(
              color: AppColors.surface,
              child: Text(
                '${numbers.length}',
                textScaler: TextScaler.noScaling,
                style: AppText.chip.copyWith(
                    fontSize: 13, height: 1, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );
}

class _PinTarget extends StatelessWidget {
  const _PinTarget(
      {required this.label,
      required this.onTap,
      required this.child,
      this.selected = false});

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(
            dimension: AppSizes.tapTarget,
            child: Center(child: child),
          ),
        ),
      );
}

class _PinCircle extends StatelessWidget {
  const _PinCircle({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: QuestPin.size,
        height: QuestPin.size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(width: AppSizes.outline),
          boxShadow: AppShadows.popSmall,
        ),
        child: child,
      );
}
