import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes.dart';
import '../../../core/extensions/datetime_x.dart';
import '../../../core/money.dart';
import '../../../data/providers.dart' hide CheckInResult;
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../domain/area_quest.dart';
import '../domain/check_in.dart';
import '../domain/city_map.dart';
import '../passport_providers.dart';

/// What to say after a check-in that counted. Null for gold: it has a screen.
String? checkInMessage(AreaQuest quest, CheckInResult r, String areaName, PassportRules rules) {
  final done = r.completed ?? 0;
  final tier = r.tier ?? Tier.none;
  if (r.tierUp && tier == Tier.gold) return null;
  if (r.tierUp) return '${tier.label} in $areaName · ${rules.goldAt - done} more to gold';
  if (tier == Tier.gold) return 'Quest done in $areaName';
  return 'Quest done · $done of ${rules.goldAt} in $areaName';
}

/// The nearest open area that isn't gold yet.
MapArea? nextDoor(CityMap map, CityPassport passport, String fromId) {
  final from = map.area(fromId);
  if (from == null) return null;
  final open = map.areas.where((a) => a.id != fromId && (passport.areas[a.id]?.isLive ?? false) && !passport.areas[a.id]!.isGold).toList()
    ..sort((a, b) => (a.label - from.label).distance.compareTo((b.label - from.label).distance));
  return open.firstOrNull;
}

/// A round gold stamp with its words slowly circling it, a beating star and a
/// gleam. Crisp at any size.
class GoldStamp extends StatelessWidget {
  const GoldStamp({super.key, required this.area, required this.city, required this.year, required this.quests, this.size = 240, this.still = false});

  final String area;
  final String city;
  final int year;
  final int quests;
  final double size;

  /// For pictures that are shared or printed.
  final bool still;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Gold stamp, $area, $city, $year, $quests of $quests quests',
    child: RepaintBoundary(child: still ? _paint(kAlwaysDismissedAnimation) : SceneClock(builder: (_, clock) => _paint(clock))),
  );

  Widget _paint(Animation<double> clock) => CustomPaint(
    size: Size.square(size),
    painter: _StampPainter(clock, words: '${area.toUpperCase()} · ${city.toUpperCase()} · GOLD · $year ·', centre: '$quests/$quests'),
  );
}

class _StampPainter extends CustomPainter {
  _StampPainter(this.clock, {required this.words, required this.centre}) : super(repaint: clock);

  final Animation<double> clock;

  final String words;
  final String centre;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    final t = clock.value;
    canvas
      ..save()
      ..scale(s);
    const c = Offset(100, 100);
    Paint line(double w, [Color color = AppColors.ink]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    canvas
      ..drawCircle(c.translate(0, 4), 94, Paint()..color = AppColors.ink)
      ..drawCircle(c, 94, Paint()..color = AppColors.sun)
      ..drawCircle(c, 94, line(4))
      ..drawCircle(c, 60, Paint()..color = AppColors.sunLight)
      ..drawCircle(c, 60, line(2.5));
    for (int i = 0; i < 48; i++) {
      final a = i * math.pi / 24;
      canvas.drawLine(c + Offset.fromDirection(a, 86), c + Offset.fromDirection(a, 89), line(1.4));
    }

    // Letters around the ring, spread to fill it once.
    final chars = words.characters.toList();
    final base = AppText.h3.copyWith(fontSize: 17, height: 1, letterSpacing: 0);
    TextPainter lay(String t, TextStyle st) => TextPainter(
      text: TextSpan(text: t, style: st),
      textDirection: TextDirection.ltr,
    )..layout();
    var letters = chars.map((ch) => lay(ch, base)).toList();
    const radius = 72.0;
    const round = 2 * math.pi * radius;
    double sum() => letters.fold(0, (w, p) => w + p.width);
    if (sum() > round * 0.94) {
      final small = base.copyWith(fontSize: 17 * round * 0.94 / sum());
      for (final p in letters) {
        p.dispose();
      }
      letters = chars.map((ch) => lay(ch, small)).toList();
    }
    final gap = ((round - sum()) / letters.length).clamp(0.0, 8.0);
    var angle = t * 2 * math.pi - math.pi / 2 - (sum() + gap * letters.length) / radius / 2;
    for (final p in letters) {
      final step = (p.width + gap) / radius;
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(angle + step / 2 + math.pi / 2)
        ..translate(0, -radius);
      p.paint(canvas, Offset(-p.width / 2, -p.height / 2));
      canvas.restore();
      angle += step;
      p.dispose();
    }

    final star = Path();
    for (int i = 0; i < 10; i++) {
      final at = const Offset(100, 84) + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, (i.isEven ? 25 : 11) * (1 + 0.07 * math.sin(t * 8 * math.pi)));
      i == 0 ? star.moveTo(at.dx, at.dy) : star.lineTo(at.dx, at.dy);
    }
    star.close();
    canvas
      ..drawPath(star, Paint()..color = AppColors.coral)
      ..drawPath(star, line(2.5)..strokeJoin = StrokeJoin.round);
    final n = lay(centre, AppText.h1.copyWith(fontSize: 26, height: 1));
    n.paint(canvas, Offset(100 - n.width / 2, 115));
    n.dispose();
    // A gleam, twice a turn.
    final u = (t * 2 + 0.5) % 1 / 0.2;
    if (t > 0 && u < 1) {
      final x = -60 + 320 * u;
      canvas
        ..clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: 92)))
        ..drawPath(
          Path()..addPolygon(<Offset>[Offset(x, 0), Offset(x + 24, 0), Offset(x - 36, 200), Offset(x - 60, 200)], true),
          Paint()..color = AppColors.surface.withValues(alpha: 0.5),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.words != words || old.centre != centre || old.clock != clock;
}

/// The gold celebration. Opens by itself once per area, and again from "See
/// stamp", then without confetti.
class GoldStampScreen extends ConsumerStatefulWidget {
  const GoldStampScreen({super.key, required this.areaId});

  final String areaId;

  @override
  ConsumerState<GoldStampScreen> createState() => _GoldStampScreenState();
}

class _GoldStampScreenState extends ConsumerState<GoldStampScreen> {
  final GlobalKey _card = GlobalKey();
  bool? _first;
  bool _sharing = false;

  void _close() => context.canPop() ? context.pop() : context.go(Routes.passport);

  void _seen(AreaStamp s) {
    if (_first != null) return;
    _first = !s.seen;
    if (s.seen) return;
    unawaited(HapticFeedback.mediumImpact());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(passportRepositoryProvider).markCelebrated(widget.areaId));
    });
  }

  Future<void> _share(AreaStamp s) async {
    setState(() => _sharing = true);
    final text = '${s.areaName} is gold on Elsewhrr.';
    try {
      final box = _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: StoryCard.output.width / box.size.width);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          files: <XFile>[XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png', name: 'elsewhrr-${s.areaId}-gold.png')],
          fileNameOverrides: <String>['elsewhrr-${s.areaId}-gold.png'],
        ),
      );
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t open sharing on this device.', kind: ToastKind.error);
    }
    if (mounted) setState(() => _sharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final stamps = ref.watch(stampsProvider);
    final city = ref.watch(passportCityProvider);
    final map = ref.watch(cityMapProvider(city)).value;
    final passport = ref.watch(cityPassportProvider(city)).value;
    final stamp = stamps.value?.where((s) => s.areaId == widget.areaId).firstOrNull;
    if (stamp != null) _seen(stamp);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: stamp == null
            ? SafeArea(
                child: stamps.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.sun))
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          child: AppCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Text('No gold here yet', style: AppText.h3),
                                const SizedBox(height: AppSpacing.md),
                                AppButton(label: 'Back to the map', onPressed: _close),
                              ],
                            ),
                          ),
                        ),
                      ),
              )
            : _celebration(stamp, map, passport),
      ),
    );
  }

  Widget _celebration(AreaStamp s, CityMap? map, CityPassport? passport) {
    final still = MediaQuery.disableAnimationsOf(context);
    final quests = passport?.rules.goldAt ?? 10;
    final area = map?.area(s.areaId)?.name ?? s.areaName;
    final next = map == null || passport == null ? null : nextDoor(map, passport, s.areaId);
    final onInk = AppText.h1.copyWith(color: AppColors.onInk);
    final year = s.goldAt.ist.year;
    Widget stamp = GoldStamp(area: s.areaName, city: s.cityName, year: year, quests: quests);
    if (!still) {
      stamp = stamp
          .animate()
          .scale(begin: const Offset(1.8, 1.8), duration: AppDurations.camera, curve: Curves.easeOutBack)
          .rotate(begin: -0.12, end: 0, duration: AppDurations.camera, curve: Curves.easeOutBack)
          .fadeIn(duration: AppDurations.tap);
    }
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Off screen, only there to be turned into the story picture.
        Positioned(
          left: -2000,
          top: 0,
          child: ExcludeSemantics(
            child: RepaintBoundary(
              key: _card,
              child: StoryCard(stamp: s, areaName: area, quests: quests),
            ),
          ),
        ),
        const ExcludeSemantics(child: CustomPaint(painter: _ConfettiPainter())),
        if (_first ?? false) const IgnorePointer(child: AppLottie(AppLotties.confetti, decorative: true)),
        SafeArea(
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerRight,
                child: AppIconButton(icon: Icons.close_rounded, label: 'Close', filled: true, onPressed: _close),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.xl),
                  child: ContentWidth(
                    maxWidth: 480,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(child: stamp),
                        const SizedBox(height: AppSpacing.lg),
                        HighlightText('$area is gold.', highlight: 'gold.', highlighted: true, style: onInk, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '$quests quests done in $area.${passport == null ? '' : ' ${passport.goldCount} of ${passport.areaCount} ${s.cityName} areas done.'}',
                          style: AppText.body.copyWith(color: AppColors.mutedOnInk),
                          textAlign: TextAlign.center,
                        ),
                        if (s.rewardCode != null && s.rewardPaise > 0) ...<Widget>[const SizedBox(height: AppSpacing.lg), _Reward(stamp: s)],
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: 'Share to your story',
                          variant: AppButtonVariant.sun,
                          icon: Icons.ios_share_rounded,
                          loading: _sharing,
                          onPressed: _sharing ? null : () => _share(s),
                        ),
                        if (next != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          AppButton.secondary(
                            label: 'Next door: ${next.shortName} · ${passport!.areas[next.id]!.shown}/$quests',
                            onPressed: () {
                              ref.read(passportPickProvider.notifier).area(next.id);
                              context.go(Routes.passport);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Reward extends StatelessWidget {
  const _Reward({required this.stamp});

  final AreaStamp stamp;

  @override
  Widget build(BuildContext context) {
    final ends = stamp.rewardEndsAt;
    return AppCard(
      shadow: false,
      child: Row(
        children: <Widget>[
          const IconTile(Icons.local_offer_rounded, color: AppColors.sunLight),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${Money.format(stamp.rewardPaise)} off your next experience', style: AppText.title),
                Text('Anywhere on Elsewhrr${ends == null ? '' : ' · valid until ${ends.longDate}'} · code ${stamp.rewardCode}', style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A few still shapes behind the stamp.
class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter();

  static const List<(double, double, double, Color)> _bits = <(double, double, double, Color)>[
    (0.10, 0.12, 0.4, AppColors.coral),
    (0.86, 0.16, 1.1, AppColors.sky),
    (0.07, 0.34, 2.0, AppColors.mint),
    (0.92, 0.36, 0.7, AppColors.lilac),
    (0.18, 0.05, 1.6, AppColors.sun),
    (0.72, 0.06, 2.6, AppColors.coral),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, turn, color) in _bits) {
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(turn)
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-9, -4, 18, 8), const Radius.circular(3)), Paint()..color = color)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}

/// The picture shared to a story: 1080 × 1920 once exported.
class StoryCard extends StatelessWidget {
  const StoryCard({super.key, required this.stamp, required this.areaName, required this.quests});

  final AreaStamp stamp;
  final String areaName;
  final int quests;

  static const Size output = Size(1080, 1920);
  static const Size _size = Size(360, 640);

  @override
  Widget build(BuildContext context) => MediaQuery(
    // The picture is the same whatever text size the phone uses.
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
    child: SizedBox.fromSize(
      size: _size,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: <Color>[AppColors.sky, AppColors.skyLight]),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.huge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const BrandLogo(BrandMark.wordmark, height: 44),
              GoldStamp(area: stamp.areaName, city: stamp.cityName, year: stamp.goldAt.ist.year, quests: quests, size: 270, still: true),
              Column(
                children: <Widget>[
                  FittedBox(child: HighlightText('$areaName is gold.', highlight: 'gold.', highlighted: true, header: false)),
                  const SizedBox(height: AppSpacing.sm),
                  Text('$quests quests done in ${stamp.cityName}', style: AppText.body),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
