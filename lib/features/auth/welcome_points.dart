import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// The little illustrations on the welcome screen, in the order they play.
enum PointArt { verified, split, quest, start, host }

/// Plays the welcome illustrations one after another, then rests, so only one
/// thing moves at a time. With reduced motion they stay in their resting state.
class WelcomeLoop extends StatefulWidget {
  const WelcomeLoop({super.key, required this.builder});

  /// Builds the screen; call `art` wherever an illustration goes.
  final Widget Function(BuildContext context, Widget Function(PointArt art, {Color color}) art) builder;

  @override
  State<WelcomeLoop> createState() => _WelcomeLoopState();
}

class _WelcomeLoopState extends State<WelcomeLoop> with SingleTickerProviderStateMixin {
  static const double _waitMs = 400;
  static const double _playMs = 1500;
  static const double _restMs = 1600;
  static final double _loopMs = _waitMs + _playMs * PointArt.values.length + _restMs;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _loopMs.round()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c
        ..stop()
        ..value = 0;
    } else if (!_c.isAnimating) {
      unawaited(_c.repeat());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _art(PointArt art, {Color color = AppColors.ink}) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => PointArtView(art, color: color, t: ((_c.value * _loopMs - _waitMs - art.index * _playMs) / _playMs).clamp(0.0, 1.0)),
        ),
      );

  @override
  Widget build(BuildContext context) => widget.builder(context, _art);
}

/// One frame of an illustration. [t] runs 0 to 1 and looks the same at both
/// ends, so it can rest at either.
class PointArtView extends StatelessWidget {
  const PointArtView(this.art, {super.key, this.t = 0, this.color = AppColors.ink});

  final PointArt art;
  final double t;

  /// Line colour of the plain arrow; the others are always outlined in ink.
  final Color color;

  /// Sits with a line of body text, and grows with it.
  static const double size = 28;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(MediaQuery.textScalerOf(context).scale(size)), painter: _ArtPainter(art, t, color));
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.art, this.t, this.color);

  final PointArt art;
  final double t;
  final Color color;

  static final Paint _ink = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = AppSizes.outline
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill(Color c) => Paint()..color = c;

  /// Progress of the part of the timeline between [a] and [b].
  double _seg(double a, double b, [Curve curve = Curves.easeInOut]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  /// 1 at rest, falls to 0 over the first part, then returns between [a] and
  /// [b].
  double _outIn(double a, double b, Curve curve) => t < a ? 1 - _seg(0, 0.14) : _seg(a, b, curve);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 48)
      ..translate(24, 24);
    switch (art) {
      case PointArt.verified:
        _verified(canvas);
      case PointArt.split:
        _split(canvas);
      case PointArt.quest:
        _quest(canvas);
      case PointArt.start:
        _start(canvas);
      case PointArt.host:
        _host(canvas);
    }
    canvas.restore();
  }

  /// Fills and outlines [path] over a hard ink shadow.
  void _pop(Canvas canvas, Path path, Color color) {
    canvas
      ..drawPath(path.shift(const Offset(0, 2)), _fill(AppColors.ink))
      ..drawPath(path, _fill(color))
      ..drawPath(path, _ink);
  }

  /// Short rays that shoot out and vanish.
  void _burst(Canvas canvas, Offset at, double p, double from, double to, List<Color> colors, {double start = 0, double sweep = math.pi * 2}) {
    if (p <= 0 || p >= 1) return;
    final n = colors.length;
    for (var i = 0; i < n; i++) {
      final a = start + sweep * i / n;
      final dir = Offset(math.cos(a), math.sin(a));
      final head = from + (to - from) * p;
      final tail = from + (to - from) * math.max(0, p * 1.5 - 0.5);
      canvas.drawLine(
        at + dir * tail,
        at + dir * head,
        Paint()
          ..color = colors[i]
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// A seal that turns once and stamps down while its tick draws itself.
  void _verified(Canvas canvas) {
    const petals = 10;
    final seal = Path();
    for (var i = 0; i <= 120; i++) {
      final a = math.pi * 2 * i / 120;
      final r = 16.2 + 1.5 * math.cos(a * petals);
      final p = Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? seal.moveTo(p.dx, p.dy) : seal.lineTo(p.dx, p.dy);
    }
    seal.close();

    _burst(
        canvas,
        Offset.zero,
        _seg(0.62, 1, Curves.easeOut),
        17,
        24,
        const <Color>[
          AppColors.sun,
          AppColors.coral,
          AppColors.royal,
          AppColors.sun,
          AppColors.coral,
          AppColors.royal,
          AppColors.sun,
          AppColors.coral,
        ],
        start: math.pi / 8);

    final scale = t < 0.4 ? 1 - 0.2 * _seg(0, 0.4) : 0.8 + 0.2 * _seg(0.4, 0.75, Curves.easeOutBack);
    final turned = seal.transform((Matrix4.diagonal3Values(scale, scale, 1)..rotateZ(math.pi * 2 * _seg(0, 0.62, Curves.easeInOutCubic))).storage);
    _pop(canvas, turned, AppColors.royal);

    final tick = Path()
      ..moveTo(-7, 0.5)
      ..lineTo(-2, 5.5)
      ..lineTo(7.5, -5);
    final drawn = _outIn(0.48, 0.74, Curves.easeOut);
    if (drawn > 0) {
      final m = tick.computeMetrics().first;
      canvas.drawPath(
        m.extractPath(0, m.length * drawn),
        Paint()
          ..color = AppColors.onInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  Paint _rupeeInk(double opacity, {double width = 2.4}) => Paint()
    ..color = AppColors.ink.withValues(alpha: opacity)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// A bill that closes up, shivers, then tears into two shares.
  void _split(Canvas canvas) {
    final apart = _outIn(0.44, 0.74, Curves.easeOutBack);
    final shiver = t > 0.14 && t < 0.44 ? math.sin((t - 0.14) / 0.3 * math.pi * 6) * 0.07 : 0.0;

    const tear = <Offset>[Offset(0, -17), Offset(0.9, -12), Offset(-0.9, -7), Offset(0.9, -2), Offset(-0.9, 3), Offset(0.9, 8), Offset(0, 15)];
    Path half(double side) {
      final p = Path()..moveTo(tear.first.dx, tear.first.dy);
      for (final o in tear.skip(1)) {
        p.lineTo(o.dx, o.dy);
      }
      // The scalloped foot of a till receipt.
      return p
        ..lineTo(side * 4, 18)
        ..lineTo(side * 8, 15)
        ..lineTo(side * 13, 18)
        ..lineTo(side * 13, -17)
        ..close();
    }

    // One big rupee on the whole bill; a small one on each share.
    final share = apart.clamp(0.0, 1.0);
    final rupee = Path()
      ..moveTo(-6, -9)
      ..lineTo(6, -9)
      ..moveTo(-6, -4)
      ..lineTo(6, -4)
      ..moveTo(-6, -9)
      ..lineTo(-2, -9)
      ..cubicTo(4, -9, 4, 1, -2, 1)
      ..lineTo(-6, 1)
      ..lineTo(3, 10);

    _burst(
      canvas,
      const Offset(0, -15),
      _seg(0.46, 0.8, Curves.easeOut),
      2,
      9,
      const <Color>[AppColors.coral, AppColors.sun, AppColors.coral],
      start: -math.pi * 0.8,
      sweep: math.pi * 0.9,
    );

    canvas
      ..save()
      ..rotate(shiver);
    for (final (side, color) in const <(double, Color)>[(-1, AppColors.sun), (1, AppColors.sky)]) {
      final shape = half(side);
      canvas
        ..save()
        ..translate(side * 4 * apart, 0)
        ..rotate(side * 0.12 * apart);
      _pop(canvas, shape, color);
      canvas
        ..clipPath(shape)
        ..drawPath(rupee, _rupeeInk(1 - share))
        ..translate(side * 7, -1)
        ..scale(0.58)
        ..drawPath(rupee, _rupeeInk(share, width: 3.2))
        ..restore();
    }
    canvas.restore();
  }

  /// A dotted trail that walks to a flag, which then springs up.
  void _quest(Canvas canvas) {
    const foot = Offset(5, 12);
    final ground = Rect.fromCenter(center: foot + const Offset(0, 2), width: 24, height: 9);
    canvas
      ..drawOval(ground.shift(const Offset(0, 2)), _fill(AppColors.ink))
      ..drawOval(ground, _fill(AppColors.greenLight))
      ..drawOval(ground, _ink);

    final trail = Path()
      ..moveTo(-20, 18)
      ..cubicTo(-8, 16, -23, 4, -13, 1)
      ..cubicTo(-5, -1, -8, 8, -1, 12);
    final m = trail.computeMetrics().first;
    const dots = 7;
    final walked = _outIn(0.14, 0.5, Curves.linear) * dots;
    for (var i = 0; i < dots; i++) {
      final s = (walked - i).clamp(0.0, 1.0);
      if (s > 0) canvas.drawCircle(m.getTangentForOffset(m.length * i / dots)!.position, 1.6 * s, _fill(AppColors.ink));
    }

    final up = _outIn(0.48, 0.74, Curves.easeOutBack);
    _burst(
      canvas,
      const Offset(11, -10),
      _seg(0.62, 1, Curves.easeOut),
      11,
      17,
      const <Color>[AppColors.sun, AppColors.royal, AppColors.sun, AppColors.violet, AppColors.royal, AppColors.sun],
      start: -math.pi * 0.95,
      sweep: math.pi * 1.1,
    );
    if (up <= 0) return;

    // Ripples along the cloth, and is still again by the end.
    final wave = math.sin(_seg(0.6, 1, Curves.linear) * math.pi * 4) * 2 * (1 - _seg(0.6, 1, Curves.linear));
    final flag = Path()
      ..moveTo(0, -30)
      ..cubicTo(5, -33 + wave, 9, -27 - wave, 16, -30 + wave)
      ..lineTo(13, -23.5 + wave)
      ..lineTo(16, -17 + wave)
      ..cubicTo(9, -14 - wave, 5, -20 + wave, 0, -17)
      ..close();
    canvas
      ..save()
      ..translate(foot.dx, foot.dy + 1)
      ..scale(1, up);
    _pop(canvas, flag, AppColors.coral);
    canvas
      ..drawLine(
        Offset.zero,
        const Offset(0, -32),
        Paint()
          ..color = AppColors.ink
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  /// An arrow that sets off to the right and arrives again from the left.
  void _start(Canvas canvas) {
    final x = t < 0.4 ? 48 * _seg(0, 0.4, Curves.easeInBack) : -48 * (1 - _seg(0.4, 0.85, Curves.easeOutBack));
    canvas
      ..clipRect(const Rect.fromLTRB(-24, -24, 24, 24))
      ..drawPath(
        Path()
          ..moveTo(x - 13, 0)
          ..lineTo(x + 13, 0)
          ..moveTo(x + 3, -10)
          ..lineTo(x + 13, 0)
          ..lineTo(x + 3, 10),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  /// A little shop that opens up: the awning drops and the lights come on.
  void _host(Canvas canvas) {
    final open = _outIn(0.3, 0.66, Curves.easeOutBack);
    final lit = open.clamp(0.0, 1.0);
    _burst(
      canvas,
      const Offset(0, -15),
      _seg(0.5, 0.95, Curves.easeOut),
      5,
      10,
      const <Color>[AppColors.sun, AppColors.royal, AppColors.coral, AppColors.sun],
      start: -math.pi * 0.85,
      sweep: math.pi * 0.95,
    );

    _pop(canvas, Path()..addRect(const Rect.fromLTRB(-14, -8, 14, 18)), AppColors.surface);
    final glass = Color.lerp(AppColors.inkSoft, AppColors.sun, lit)!;
    for (final r in const <Rect>[Rect.fromLTRB(-10, 4, -1, 12), Rect.fromLTRB(3, 4, 10, 18)]) {
      canvas
        ..drawRect(r, _fill(glass))
        ..drawRect(r, _ink);
    }

    // Five stripes with scalloped ends, rolled up to a third when closed.
    canvas
      ..save()
      ..translate(0, -15)
      ..scale(1, 0.35 + 0.65 * open);
    const stripe = 7.6;
    for (var i = 0; i < 5; i++) {
      final top = -14 + i * 5.6;
      final foot = -19 + i * stripe;
      final p = Path()
        ..moveTo(top, 0)
        ..lineTo(top + 5.6, 0)
        ..lineTo(foot + stripe, 12)
        ..arcToPoint(Offset(foot, 12), radius: const Radius.circular(stripe / 2))
        ..close();
      canvas
        ..drawPath(p, _fill(i.isEven ? AppColors.coral : AppColors.surface))
        ..drawPath(p, _ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArtPainter old) => old.t != t || old.art != art || old.color != color;
}
