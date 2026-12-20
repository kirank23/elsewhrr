import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';

/// Bronze, silver and gold as prizes, each with its own shape and movement: a
/// medal swinging on its ribbon, a shield that flips like a coin, and a
/// trophy in turning light. One not earned yet is a grey outline standing
/// still. With reduced motion none of them move.
class PrizeBadge extends StatelessWidget {
  const PrizeBadge(this.tier, {super.key, this.earned = true, this.size = 72}) : assert(tier != Tier.none, 'There is no badge for no stamp');

  final Tier tier;
  final bool earned;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: '${tier.label} badge${earned ? '' : ', not earned yet'}',
    child: RepaintBoundary(
      child: earned
          ? SceneClock(
              builder: (_, clock) => CustomPaint(size: Size.square(size), painter: PrizePainter(tier, clock)),
            )
          : CustomPaint(size: Size.square(size), painter: PrizePainter(tier, kAlwaysDismissedAnimation, earned: false)),
    ),
  );
}

/// Draws on a 100 × 100 board. [clock] runs 0 to 1 and repeats, so everything
/// turns a whole number of times.
class PrizePainter extends CustomPainter {
  PrizePainter(this.tier, this.clock, {this.earned = true}) : super(repaint: clock);

  final Tier tier;
  final Animation<double> clock;
  final bool earned;

  late double _t;

  double _wave(int times, [double phase = 0]) => math.sin((_t * times + phase) * math.pi * 2);

  /// 0 to 1 over a short part of each of [times] turns, and 0 otherwise.
  double _burst(int times, double share, [double phase = 0]) {
    final u = (_t * times + phase) % 1;
    return u < share ? u / share : 0;
  }

  static Paint _fill(Color c) => Paint()..color = c;
  static Paint _line([double w = 3, Color c = AppColors.ink]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  Color _c(Color c) => earned ? c : AppColors.track;

  void _shape(Canvas canvas, Path p, Color color) => canvas
    ..drawPath(p, _fill(_c(color)))
    ..drawPath(p, _line());

  static Path _star(Offset c, double out, double inner, [int points = 5]) => Path()
    ..addPolygon(<Offset>[for (int i = 0; i < points * 2; i++) c + Offset.fromDirection(-math.pi / 2 + i * math.pi / points, i.isEven ? out : inner)], true);

  void _sparkle(Canvas canvas, Offset at, double size, Color color) {
    if (size <= 0.2) return;
    canvas.drawPath(_star(at, size, size * 0.32, 4), _fill(color));
    canvas.drawPath(_star(at, size, size * 0.32, 4), _line(1.2));
  }

  /// A band of light crossing [within].
  void _gleam(Canvas canvas, Path within, double u) {
    if (u <= 0) return;
    final x = -30 + 160 * u;
    canvas
      ..save()
      ..clipPath(within)
      ..drawPath(
        Path()..addPolygon(<Offset>[Offset(x, 0), Offset(x + 13, 0), Offset(x - 17, 100), Offset(x - 30, 100)], true),
        _fill(AppColors.surface.withValues(alpha: 0.65)),
      )
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _t = clock.value;
    canvas
      ..save()
      ..scale(size.width / 100);
    switch (tier) {
      case Tier.bronze:
        _bronze(canvas);
      case Tier.silver:
        _silver(canvas);
      case Tier.gold || Tier.none:
        _gold(canvas);
    }
    canvas.restore();
  }

  /// A medal on a striped ribbon, swinging from its pin.
  void _bronze(Canvas canvas) {
    canvas
      ..save()
      ..translate(50, 8)
      ..rotate(0.16 * _wave(3))
      ..translate(-50, -8);
    for (final (a, b, color) in const <(double, double, Color)>[(30, 50, AppColors.coral), (70, 50, AppColors.royal)]) {
      final side = a < b ? 1 : -1;
      _shape(
        canvas,
        Path()..addPolygon(<Offset>[Offset(a, 8), Offset(a + 17.0 * side, 8), Offset(b + 8.0 * side, 44), Offset(b - 8.0 * side, 44)], true),
        color,
      );
      canvas.drawLine(Offset(a + 8.5 * side, 10), Offset(b, 43), _line(2.6, earned ? AppColors.surface : AppColors.line));
    }
    const c = Offset(50, 65);
    canvas.drawCircle(c + const Offset(0, 3), 29, _fill(AppColors.ink));
    final disc = _star(c, 30, 27, 16);
    _shape(canvas, disc, AppColors.bronze);
    final face = Path()..addOval(Rect.fromCircle(center: c, radius: 20));
    _shape(canvas, face, AppColors.bronzeLight);
    _shape(canvas, _star(c, 13.5, 6), AppColors.bronze);
    _gleam(canvas, disc, _burst(2, 0.22, 0.6));
    canvas.restore();
  }

  /// A winged shield that flips over like a coin, then rests.
  void _silver(Canvas canvas) {
    final flip = Curves.easeInOut.transform(_burst(2, 0.28, 0.7));
    final turn = math.cos(flip * math.pi * 2);
    final bob = 1.6 * _wave(4);
    for (final side in const <double>[-1, 1]) {
      canvas
        ..save()
        ..translate(50, 46 + bob)
        ..scale(side, 1)
        ..rotate(-0.12 - 0.12 * _wave(4, 0.2).abs());
      _shape(
        canvas,
        Path()
          ..moveTo(1, -14)
          ..quadraticBezierTo(38, -32, 47, -24)
          ..quadraticBezierTo(47, -15, 40, -10)
          ..quadraticBezierTo(45, -6, 39, 0)
          ..quadraticBezierTo(38, 8, 1, 14)
          ..close(),
        AppColors.sky,
      );
      canvas.restore();
    }
    canvas
      ..save()
      ..translate(50, 50 + bob)
      // Never quite edge-on, or the outline would collapse to a line.
      ..scale(turn.abs() < 0.08 ? 0.08 : turn.abs(), 1);
    Path shield(double k) => Path()
      ..moveTo(0, -36 * k)
      ..quadraticBezierTo(14 * k, -26 * k, 27 * k, -26 * k)
      ..quadraticBezierTo(30 * k, 14 * k, 0, 38 * k)
      ..quadraticBezierTo(-30 * k, 14 * k, -27 * k, -26 * k)
      ..quadraticBezierTo(-14 * k, -26 * k, 0, -36 * k)
      ..close();
    canvas.drawPath(shield(1).shift(const Offset(0, 4)), _fill(AppColors.ink));
    _shape(canvas, shield(1), AppColors.silver);
    _shape(canvas, shield(0.72), turn < 0 ? AppColors.silver : AppColors.surface);
    for (final y in const <double>[-8, 3]) {
      canvas.drawPath(
        Path()
          ..moveTo(-10, y + 8)
          ..lineTo(0, y)
          ..lineTo(10, y + 8),
        _line(4.4, earned ? AppColors.royal : AppColors.muted),
      );
    }
    canvas.restore();
    if (earned) {
      for (final (x, y, p) in const <(double, double, double)>[(16, 76, 0), (85, 70, 0.35), (80, 10, 0.65)]) {
        _sparkle(canvas, Offset(x, y), 7 * math.max(0, _wave(3, p)), AppColors.surface);
      }
    }
  }

  /// A trophy hopping in front of a slowly turning sunburst.
  void _gold(Canvas canvas) {
    const c = Offset(50, 48);
    if (earned) {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(_t * math.pi * 2);
      for (int i = 0; i < 12; i++) {
        final long = i.isEven ? 47.0 : 41.0;
        canvas
          ..rotate(math.pi / 6)
          ..drawPath(
            Path()..addPolygon(<Offset>[const Offset(0, -12), Offset(-6.5, -long), Offset(6.5, -long)], true),
            _fill(i.isEven ? AppColors.sun : AppColors.coral),
          );
      }
      canvas.restore();
    }
    final hop = _burst(4, 0.3, 0.8);
    final lift = -7 * math.sin(hop * math.pi);
    canvas
      ..save()
      ..translate(0, lift);
    for (final side in const <double>[-1, 1]) {
      final handle = Path()
        ..moveTo(50 + side * 20, 27)
        ..cubicTo(50 + side * 42, 23, 50 + side * 38, 50, 50 + side * 14, 51);
      canvas
        ..drawPath(handle, _line(9))
        ..drawPath(handle, _line(4, _c(AppColors.gold)));
    }
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(45, 58, 55, 74)), AppColors.gold);
    final cup = Path()
      ..moveTo(26, 19)
      ..lineTo(74, 19)
      ..cubicTo(74, 46, 66, 61, 50, 62)
      ..cubicTo(34, 61, 26, 46, 26, 19)
      ..close();
    _shape(canvas, cup, AppColors.sun);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(22, 13, 78, 23, const Radius.circular(4))), AppColors.gold);
    _shape(canvas, _star(const Offset(50, 40), 12 + 1.5 * _wave(4), 5.4), AppColors.coral);
    _gleam(canvas, cup, _burst(2, 0.2, 0.3));
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(33, 72, 67, 81, const Radius.circular(3))), AppColors.gold);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(26, 80, 74, 92, const Radius.circular(3))), AppColors.violet);
    canvas.restore();
    if (earned) {
      for (final (x, y, p) in const <(double, double, double)>[(12, 22, 0.1), (90, 30, 0.45), (14, 74, 0.75)]) {
        _sparkle(canvas, Offset(x, y), 8 * math.max(0, _wave(3, p)), AppColors.surface);
      }
    }
  }

  @override
  bool shouldRepaint(PrizePainter old) => old.tier != tier || old.earned != earned || old.clock != clock;
}

/// A bronze or silver just won. Gold has a screen of its own.
class TierUpSheet extends StatelessWidget {
  const TierUpSheet({super.key, required this.tier, required this.message});

  final Tier tier;

  /// "Silver in Ghatkopar · 4 more to gold".
  final String message;

  static Future<void> show(BuildContext context, Tier tier, String message) => BottomSheetX.show<void>(
    context,
    overNav: true,
    builder: (_) => TierUpSheet(tier: tier, message: message),
  );

  @override
  Widget build(BuildContext context) {
    final parts = message.split(' · ');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (_, k, badge) => Transform.scale(scale: math.max(0.01, k), child: badge),
              child: PrizeBadge(tier, size: 168),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(parts.first, style: AppText.h1, textAlign: TextAlign.center),
          if (parts.length > 1) Text(parts.last, style: AppText.bodyMuted, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Keep exploring', variant: AppButtonVariant.sun, onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}
