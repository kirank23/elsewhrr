import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// The moving pictures on Welcome, empty pages and a few cards. All drawn here, so there are no
/// photo rights to clear.
enum WelcomeScene {
  trek('Trekking up a hill at sunrise'),
  chai('Hot chai and a vada pav'),
  pottery('Hands shaping a pot on a wheel'),
  streak('Months ticked off on a calendar, beside a flame'),

  /// On the squad card in Passport.
  squad('Friends around a campfire at night'),

  /// On My trips, when a tab is empty.
  taxi('A taxi with luggage on the roof, driving by the sea'),
  photos('Holiday photos swaying on a string'),
  sail('A sailing boat on a calm, sunny sea'),

  /// On other empty pages, and the host card in Profile.
  letters('Letters flying into a red post box'),
  receipts('A till printing a receipt, with coins beside it'),
  stall('A host waving from a street stall');

  const WelcomeScene(this.label);

  final String label;
}

/// One eight-second clock for any number of pictures. With reduced motion it
/// stands still at the start.
class SceneClock extends StatefulWidget {
  const SceneClock({super.key, required this.builder});

  final Widget Function(BuildContext context, Animation<double> clock) builder;

  static const Duration loop = Duration(seconds: 8);

  @override
  State<SceneClock> createState() => _SceneClockState();
}

class _SceneClockState extends State<SceneClock> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: SceneClock.loop);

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

  @override
  Widget build(BuildContext context) => widget.builder(context, _c);
}

/// A scene filling its box, driven by a [SceneClock].
class ScenePicture extends StatelessWidget {
  const ScenePicture(this.scene, this.clock, {super.key});

  final WelcomeScene scene;
  final Animation<double> clock;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: scene.label,
    child: RepaintBoundary(
      child: CustomPaint(size: Size.infinite, painter: ScenePainter(scene, clock)),
    ),
  );
}

/// Several scenes on one clock.
class WelcomeSceneLoop extends StatelessWidget {
  const WelcomeSceneLoop({super.key, required this.builder});

  final Widget Function(BuildContext context, Widget Function(WelcomeScene scene) picture) builder;

  @override
  Widget build(BuildContext context) => SceneClock(builder: (context, clock) => builder(context, (scene) => ScenePicture(scene, clock)));
}

/// Draws a scene on a 100 × 110 board. Every motion fits the loop a whole
/// number of times, so it never jumps.
class ScenePainter extends CustomPainter {
  ScenePainter(this.scene, this.clock) : super(repaint: clock);

  final WelcomeScene scene;
  final Animation<double> clock;

  static const double _w = 100;
  static const double _h = 110;
  static const Rect _board = Rect.fromLTWH(-2, -2, _w + 4, _h + 4);

  static const Color _skin = Color(0xFFA0694A);
  static const Color _clay = Color(0xFFC8764A);

  double get _t => clock.value;

  /// A wave that repeats [times] per loop, from -1 to 1.
  double _wave(int times, [double phase = 0]) => math.sin((_t * times + phase) * math.pi * 2);

  static Paint _fill(Color c) => Paint()..color = c;

  static Paint _line(Color c, [double width = 1.8]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static final Paint _ink = _line(AppColors.ink);

  static void _shape(Canvas canvas, Path path, Color color) => canvas
    ..drawPath(path, _fill(color))
    ..drawPath(path, _ink);

  static void _sky(Canvas canvas, List<Color> colors) =>
      canvas.drawRect(_board, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors).createShader(_board));

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / _w, size.height / _h);
    switch (scene) {
      case WelcomeScene.streak:
        _streak(canvas);
      case WelcomeScene.chai:
        _chai(canvas);
      case WelcomeScene.pottery:
        _pottery(canvas);
      case WelcomeScene.trek:
        _trek(canvas);
      case WelcomeScene.squad:
        _squad(canvas);
      case WelcomeScene.taxi:
        _taxi(canvas);
      case WelcomeScene.photos:
        _photos(canvas);
      case WelcomeScene.sail:
        _sail(canvas);
      case WelcomeScene.letters:
        _letters(canvas);
      case WelcomeScene.receipts:
        _receipts(canvas);
      case WelcomeScene.stall:
        _stall(canvas);
    }
    canvas.restore();
  }

  // ------------------------------------------------------------- squad

  void _squad(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.violetText, AppColors.violet, AppColors.lilac]);
    for (final (i, (x, y)) in const <(double, double)>[(10, 12), (26, 26), (44, 9), (62, 20), (90, 40), (7, 42)].indexed) {
      canvas.drawCircle(Offset(x, y), 1.3, _fill(AppColors.surface.withValues(alpha: 0.65 + 0.35 * _wave(2, i / 6))));
    }
    canvas
      ..drawCircle(const Offset(82, 17), 9, _fill(AppColors.sunLight))
      ..drawCircle(const Offset(82, 17), 9, _ink);

    // Hills, then the ground they sit on.
    _shape(
      canvas,
      Path()
        ..moveTo(-4, 66)
        ..quadraticBezierTo(20, 42, 46, 62)
        ..quadraticBezierTo(74, 38, 104, 60)
        ..lineTo(104, 90)
        ..lineTo(-4, 90)
        ..close(),
      AppColors.violetText,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(-4, 80)
        ..quadraticBezierTo(50, 70, 104, 80)
        ..lineTo(104, _h + 4)
        ..lineTo(-4, _h + 4)
        ..close(),
      AppColors.catTrek,
    );

    // Four friends. Each bobs in turn, so a little wave goes round.
    _friend(canvas, const Offset(35, 80), AppColors.sky, 0.25, lift: 0);
    _friend(canvas, const Offset(65, 80), AppColors.coral, 0.5, lift: 0);
    _friend(canvas, const Offset(15, 90), AppColors.sun, 0, lift: -1);
    _friend(canvas, const Offset(85, 90), AppColors.mint, 0.75, lift: 1);

    // The fire in the middle, with sparks.
    final glow = 17 + 1.5 * _wave(5);
    canvas.drawCircle(const Offset(50, 90), glow, _fill(AppColors.sunGlow.withValues(alpha: 0.35)));
    canvas
      ..drawLine(const Offset(40, 101), const Offset(60, 96), _line(AppColors.ink, 7))
      ..drawLine(const Offset(40, 96), const Offset(60, 101), _line(AppColors.ink, 7))
      ..drawLine(const Offset(40, 101), const Offset(60, 96), _line(AppColors.catHeritage, 3.6))
      ..drawLine(const Offset(40, 96), const Offset(60, 101), _line(AppColors.catHeritage, 3.6));
    Path flame(double w, double h, double sway) => Path()
      ..moveTo(50 - w, 92)
      ..quadraticBezierTo(50 - w - 1, 92 - h * 0.5, 50 + sway, 96 - h - 4)
      ..quadraticBezierTo(50 + w + 2, 92 - h * 0.45, 50 + w, 92)
      ..quadraticBezierTo(50, 100, 50 - w, 92)
      ..close();
    _shape(canvas, flame(9, 25 + 2 * _wave(6), 2.5 * _wave(3)), AppColors.coral);
    canvas.drawPath(flame(5, 15 + 2 * _wave(8, 0.3), 1.8 * _wave(4)), _fill(AppColors.sun));
    for (var i = 0; i < 5; i++) {
      final f = (_t * 4 + i / 5) % 1;
      canvas.drawCircle(Offset(50 + (i - 2) * 4 + 3 * math.sin((f + i / 5) * math.pi * 2), 68 - 34 * f), 1.4 * (1 - f) + 0.3, _fill(AppColors.sun));
    }
  }

  /// Someone sitting; [lift] raises an arm to the left (-1) or right (1).
  void _friend(Canvas canvas, Offset seat, Color top, double phase, {required int lift}) {
    canvas
      ..save()
      ..translate(seat.dx, seat.dy - 1.6 * math.max(0, _wave(4, phase)));
    if (lift != 0) {
      final hand = Offset(lift * 12.0, -25 + 2.5 * _wave(4, phase));
      canvas
        ..drawLine(Offset(lift * 6.0, -9), hand, _line(AppColors.ink, 6.4))
        ..drawLine(Offset(lift * 6.0, -9), hand, _line(top, 3))
        ..drawCircle(hand, 2.6, _fill(_skin))
        ..drawCircle(hand, 2.6, _line(AppColors.ink, 1.4));
    }
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-8.5, -14, 8.5, 6, const Radius.circular(7))), top);
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(0, -20), radius: 7)), _skin);
    canvas
      ..drawArc(Rect.fromCircle(center: const Offset(0, -20.5), radius: 7), math.pi, math.pi, true, _fill(AppColors.ink))
      ..drawCircle(const Offset(-2.6, -18.5), 0.9, _fill(AppColors.ink))
      ..drawCircle(const Offset(2.6, -18.5), 0.9, _fill(AppColors.ink))
      ..drawArc(Rect.fromCircle(center: const Offset(0, -17.5), radius: 2.6), 0.4, math.pi - 0.8, false, _line(AppColors.ink, 1.1))
      ..restore();
  }

  // -------------------------------------------------------------- chai

  void _chai(Canvas canvas) {
    final colors = AppColors.categoryGradients['food']!;
    _sky(canvas, <Color>[colors.first, Color.lerp(colors.first, colors.last, 0.6)!]);

    // Bunting, as on a street stall.
    const flags = <Color>[AppColors.surface, AppColors.sun, AppColors.sky, AppColors.coral, AppColors.surface, AppColors.sun];
    Offset string(double x) => Offset(x, 6 + 9 * math.sin(x / _w * math.pi));
    final cord = Path()..moveTo(-2, 6);
    for (double x = 0; x <= _w + 2; x += 4) {
      cord.lineTo(x, string(x).dy);
    }
    canvas.drawPath(cord, _ink);
    for (final (i, c) in flags.indexed) {
      final a = string(4.0 + i * 16);
      final b = string(16.0 + i * 16);
      final tip = Offset((a.dx + b.dx) / 2 + 2.2 * _wave(2, i / 6), (a.dy + b.dy) / 2 + 13);
      _shape(canvas, Path()..addPolygon(<Offset>[a, b, tip], true), c);
    }

    canvas
      ..drawRect(const Rect.fromLTRB(-2, 88, _w + 2, _h + 2), _fill(AppColors.catHeritage))
      ..drawLine(const Offset(-2, 88), const Offset(_w + 2, 88), _ink)
      ..drawLine(const Offset(8, 99), const Offset(38, 99), _line(AppColors.ink.withValues(alpha: 0.25)))
      ..drawLine(const Offset(56, 103), const Offset(92, 103), _line(AppColors.ink.withValues(alpha: 0.25)));

    // Steam: ribbons that climb and thin out.
    for (final (i, x) in const <double>[24, 34, 44].indexed) {
      for (var k = 0; k < 12; k++) {
        final f = k / 12;
        Offset at(double f) => Offset(x + (1.5 + 3 * f) * math.sin((f * 1.1 - _t * 3 + i * 0.3) * math.pi * 2), 47 - 24 * f);
        canvas.drawLine(at(f), at(f + 1 / 12), _line(AppColors.surface.withValues(alpha: 0.95 * (1 - f)), 3.2 - 1.2 * f));
      }
    }

    // A ribbed cutting-chai glass.
    Path glass(double top) {
      double half(double y) => 17 - 4.5 * (y - 50) / 41;
      return Path()
        ..moveTo(34 - half(top), top)
        ..lineTo(34 + half(top), top)
        ..lineTo(34 + half(91), 91)
        ..lineTo(34 - half(91), 91)
        ..close();
    }

    final level = 57 + 0.6 * _wave(2);
    canvas
      ..drawPath(glass(50), _fill(AppColors.surface.withValues(alpha: 0.55)))
      ..drawPath(glass(level), _fill(AppColors.bronze))
      ..drawOval(Rect.fromCenter(center: Offset(34, level), width: 31.5, height: 5), _fill(const Color(0xFFDDB07C)));
    for (final x in const <double>[-9, -3, 3, 9]) {
      canvas.drawLine(Offset(34 + x * 1.1, 65), Offset(34 + x * 0.9, 88), _line(AppColors.surface.withValues(alpha: 0.4), 1.8));
    }
    canvas
      ..drawPath(glass(50), _ink)
      ..drawOval(Rect.fromCenter(center: const Offset(34, 50), width: 34, height: 6), _ink);

    // A vada pav that gives a little hop twice a loop.
    final hop = 3 * math.pow(math.max(0, _wave(2, 0.5)), 2);
    canvas
      ..save()
      ..translate(73, 91);
    _shape(canvas, Path()..addOval(Rect.fromCenter(center: const Offset(0, 1), width: 42, height: 7)), AppColors.surface);
    // Soft white pav below and above, a round fried vada bulging out between.
    const pav = Color(0xFFF6DDB0);
    const crust = Color(0xFFC9803C);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-15, -8, 13, 0, const Radius.circular(4))), pav);
    canvas.translate(0, -hop * 0.5);
    _shape(canvas, Path()..addOval(const Rect.fromLTRB(-17, -20, 16, -4)), AppColors.gold);
    for (final (x, y) in const <(double, double)>[(-11, -10), (-4, -8), (4, -9), (11, -11)]) {
      canvas.drawCircle(Offset(x, y), 1.1, _fill(crust));
    }
    canvas.translate(0, -hop * 0.5);
    _shape(
      canvas,
      Path()
        ..moveTo(-15, -14)
        ..cubicTo(-18, -28, -10, -29, -1, -29)
        ..cubicTo(9, -29, 16, -28, 13, -14)
        ..quadraticBezierTo(-1, -17, -15, -14)
        ..close(),
      pav,
    );
    canvas
      // The baked top of the pav.
      ..drawPath(
        Path()
          ..moveTo(-12, -24)
          ..quadraticBezierTo(-1, -28, 10, -24),
        _line(crust, 3.6),
      )
      ..restore()
      // A fried green chilli on the side.
      ..drawPath(
        Path()
          ..moveTo(87, 90)
          ..quadraticBezierTo(95, 89, 96, 80),
        _line(AppColors.ink, 6),
      )
      ..drawPath(
        Path()
          ..moveTo(87, 90)
          ..quadraticBezierTo(95, 89, 96, 80),
        _line(AppColors.green, 3),
      );
  }

  // ----------------------------------------------------------- pottery

  void _pottery(Canvas canvas) {
    final colors = AppColors.categoryGradients['workshops']!;
    _sky(canvas, <Color>[AppColors.sunLight, colors.first]);

    // Finished pots on a shelf.
    canvas.drawLine(const Offset(-2, 27), const Offset(_w + 2, 27), _line(AppColors.ink, 2.6));
    for (final (x, w, h, c) in const <(double, double, double, Color)>[
      (16, 12, 13, AppColors.sky),
      (36, 9, 17, AppColors.coral),
      (66, 14, 11, AppColors.sun),
      (86, 9, 15, AppColors.greenLight),
    ]) {
      _shape(
        canvas,
        Path()
          ..moveTo(x - w * 0.28, 26 - h)
          ..lineTo(x + w * 0.28, 26 - h)
          ..quadraticBezierTo(x + w * 0.85, 26 - h * 0.4, x + w * 0.35, 26)
          ..lineTo(x - w * 0.35, 26)
          ..quadraticBezierTo(x - w * 0.85, 26 - h * 0.4, x - w * 0.28, 26 - h)
          ..close(),
        c,
      );
    }

    // The wheel, its marks going round.
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(43, 92, 57, _h + 4)), AppColors.inkSoft);
    final disc = Rect.fromCenter(center: const Offset(50, 92), width: 70, height: 17);
    _shape(canvas, Path()..addOval(disc.shift(const Offset(0, 4))), AppColors.inkSoft);
    _shape(canvas, Path()..addOval(disc), AppColors.silver);
    for (var i = 0; i < 7; i++) {
      final a = (i / 7 + _t * 6) * math.pi * 2;
      canvas.drawOval(Rect.fromCenter(center: Offset(50 + 29 * math.cos(a), 92 + 6 * math.sin(a)), width: 5, height: 2.4), _fill(AppColors.ink));
    }

    // The pot grows tall and settles wide, over and over.
    final rise = _wave(1);
    final top = 47 - 5 * rise;
    final belly = 21 - 3 * rise;
    final lip = 11 + 1.5 * rise;
    final pot = Path()
      ..moveTo(50 - lip, top)
      ..cubicTo(50 - lip + 1, top + 8, 50 - belly - 5, top + 12, 50 - belly, 78)
      ..quadraticBezierTo(50 - 18, 90, 50 - 12, 92)
      ..lineTo(50 + 12, 92)
      ..quadraticBezierTo(50 + 18, 90, 50 + belly, 78)
      ..cubicTo(50 + belly + 5, top + 12, 50 + lip - 1, top + 8, 50 + lip, top)
      ..close();
    canvas
      ..drawPath(pot, _fill(_clay))
      ..save()
      ..clipPath(pot);
    for (var i = 0; i < 4; i++) {
      final y = top + 13 + i * (74 - top) / 4;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(50, y), width: 56, height: 8),
        0.1,
        math.pi - 0.2,
        false,
        _line(AppColors.ink.withValues(alpha: 0.22), 1.6),
      );
    }
    // Wet clay catching the light as it turns.
    final glint = 50 - 9 + 4 * _wave(6);
    canvas
      ..drawLine(Offset(glint, top + 14), Offset(glint - 3, 80), _line(AppColors.surface.withValues(alpha: 0.35), 4))
      ..restore()
      ..drawPath(pot, _ink);
    _shape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(50, top), width: lip * 2, height: 6)), Color.lerp(_clay, AppColors.ink, 0.45)!);

    // Two hands follow the sides up and down.
    final hold = 68 - 5 * rise;
    for (final side in const <double>[-1, 1]) {
      final hand = Offset(50 + side * (belly + 3), hold);
      final wrist = Offset(50 + side * 40, hold + 10);
      final elbow = Offset(50 + side * 58, hold + 17);
      canvas
        ..drawLine(wrist, hand, _line(AppColors.ink, 12.6))
        ..drawLine(wrist, hand, _line(_skin, 9))
        ..drawLine(elbow, wrist, _line(AppColors.ink, 17.6))
        ..drawLine(elbow, wrist, _line(AppColors.royal, 14))
        ..drawLine(hand + Offset(-side * 1, -5), hand + Offset(-side * 3, -9), _line(AppColors.ink, 7.6))
        ..drawLine(hand + Offset(-side * 1, -4), hand + Offset(-side * 3, -9), _line(_skin, 4.4));
    }
  }

  // -------------------------------------------------------------- trek

  /// The hill climbs gently to the right.
  static double _hill(double x) => 91 - (x - 50) * 0.1;

  void _trek(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.sky, AppColors.sunLight]);

    final sun = Offset(24, 30 + 1.2 * _wave(1));
    canvas
      ..drawCircle(sun, 14 + 1.2 * _wave(2), _fill(AppColors.sunGlow.withValues(alpha: 0.5)))
      ..drawCircle(sun, 9.5, _fill(AppColors.sun))
      ..drawCircle(sun, 9.5, _ink);

    // The summit, with a flag to aim for.
    _shape(
      canvas,
      Path()
        ..moveTo(-4, 72)
        ..lineTo(18, 48)
        ..lineTo(30, 58)
        ..lineTo(66, 22)
        ..lineTo(104, 62)
        ..lineTo(104, 90)
        ..lineTo(-4, 90)
        ..close(),
      AppColors.violetLight,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(66, 22)
        ..lineTo(55, 33)
        ..lineTo(61, 36)
        ..lineTo(66, 32)
        ..lineTo(72, 37)
        ..lineTo(77.5, 34)
        ..close(),
      AppColors.surface,
    );
    final flutter = 1.4 * _wave(8);
    canvas.drawLine(const Offset(66, 22), const Offset(66, 8), _line(AppColors.ink, 2));
    _shape(
      canvas,
      Path()
        ..moveTo(66, 8)
        ..quadraticBezierTo(72, 6 + flutter, 79, 10 + flutter)
        ..quadraticBezierTo(72, 13 - flutter, 66, 15)
        ..close(),
      AppColors.coral,
    );

    for (final (start, y, size) in const <(double, double, double)>[(0.1, 46, 0.8), (0.9, 16, 0.6)]) {
      final x = ((_t + start) % 1) * 150 - 25;
      for (final (dx, dy, r) in const <(double, double, double)>[(-8, 1, 5), (0, -2, 7.5), (9, 1, 5.5)]) {
        canvas.drawCircle(Offset(x + dx * size, y + dy * size), r * size, _fill(AppColors.surface));
      }
    }

    _shape(
      canvas,
      Path()
        ..moveTo(-4, 78)
        ..quadraticBezierTo(24, 62, 52, 72)
        ..quadraticBezierTo(80, 80, 104, 62)
        ..lineTo(104, _h + 4)
        ..lineTo(-4, _h + 4)
        ..close(),
      AppColors.mapExplored,
    );

    // The near hill slides past underfoot, so the walker gets somewhere.
    for (final (start, size) in const <(double, double)>[(0.05, 1), (0.4, 0.75), (0.72, 0.9)]) {
      final x = (1 - (_t + start) % 1) * 140 - 20;
      _pine(canvas, Offset(x, _hill(x) + 2), size);
    }
    _shape(
      canvas,
      Path()
        ..moveTo(-4, _hill(-4))
        ..lineTo(104, _hill(104))
        ..lineTo(104, _h + 4)
        ..lineTo(-4, _h + 4)
        ..close(),
      AppColors.catTrek,
    );
    for (var i = 0; i < 6; i++) {
      final x = (1 - (_t * 2 + i / 6) % 1) * 132 - 16;
      final y = _hill(x) + (i.isEven ? 8 : 14);
      canvas.drawLine(Offset(x, y), Offset(x + 6, y - 0.6), _line(AppColors.surface.withValues(alpha: 0.55), 1.8));
    }
    _walker(canvas, Offset(47, _hill(47)));
  }

  void _pine(Canvas canvas, Offset foot, double size) {
    canvas
      ..save()
      ..translate(foot.dx, foot.dy)
      ..scale(size)
      ..drawLine(Offset.zero, const Offset(0, -8), _line(AppColors.ink, 3));
    for (final (y, half, tall) in const <(double, double, double)>[(-6, 9, 13), (-14, 7, 12)]) {
      _shape(
        canvas,
        Path()
          ..moveTo(-half, y)
          ..lineTo(0, y - tall)
          ..lineTo(half, y)
          ..close(),
        AppColors.green,
      );
    }
    canvas.restore();
  }

  /// A trekker with a rucksack and a stick, standing at [foot].
  void _walker(Canvas canvas, Offset foot) {
    const steps = 8;
    final swing = _wave(steps);
    canvas
      ..save()
      ..translate(foot.dx, foot.dy - 0.8 * _wave(steps * 2, 0.25).abs());

    const hip = Offset(0, -16);
    void leg(double s, Color color) {
      final lift = 2.5 * math.max(0, _wave(steps, s > 0 ? 0.25 : 0.75));
      final toe = Offset(7 * s * swing, -1.5 - lift);
      final knee = Offset(3.5 * s * swing + 2, -9 - lift * 0.6);
      final path = Path()
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(knee.dx, knee.dy)
        ..lineTo(toe.dx, toe.dy);
      canvas
        ..drawPath(path, _line(AppColors.ink, 7))
        ..drawPath(path, _line(color, 3.8))
        ..drawLine(toe, toe + const Offset(3.5, 0), _line(AppColors.ink, 5));
    }

    leg(-1, AppColors.inkSoft);

    canvas
      ..save()
      ..translate(0, -15)
      ..rotate(0.12);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-16, -21, -3, -2, const Radius.circular(4))), AppColors.coral);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-15, -26, -4, -21, const Radius.circular(2.5))), AppColors.sky);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-6, -20, 6, 1, const Radius.circular(5))), AppColors.sun);
    canvas
      ..drawLine(const Offset(-1, -19), const Offset(-3, -8), _line(AppColors.ink, 2))
      ..drawCircle(const Offset(1, -27), 6.5, _fill(_skin))
      ..drawCircle(const Offset(1, -27), 6.5, _ink);
    _shape(
      canvas,
      Path()
        ..moveTo(-6, -28)
        ..arcToPoint(const Offset(8, -28), radius: const Radius.circular(7))
        ..lineTo(13, -27.5)
        ..lineTo(12, -26)
        ..lineTo(-6, -26)
        ..close(),
      AppColors.royal,
    );
    canvas.restore();

    leg(1, AppColors.royal);

    final hand = Offset(13 + 2 * swing, -23);
    canvas
      ..drawLine(hand + const Offset(-1, -5), Offset(15 + 5 * swing, 0), _line(AppColors.ink, 2.2))
      ..drawLine(const Offset(3, -29), hand, _line(AppColors.ink, 6.4))
      ..drawLine(const Offset(3, -29), hand, _line(_skin, 3.4))
      ..restore();
  }

  // ------------------------------------------------------------ streak

  void _streak(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.violetLight, AppColors.sunLight]);

    // A calendar on the wall, one box a month.
    canvas
      ..save()
      ..translate(38, 48)
      ..rotate(-0.05 + 0.012 * _wave(1));
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-31, -29, 31, 33, const Radius.circular(6))), AppColors.surface);
    _shape(
      canvas,
      Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-31, -29, 31, -13), topLeft: const Radius.circular(6), topRight: const Radius.circular(6))),
      AppColors.royal,
    );
    for (final x in const <double>[-16, 16]) {
      canvas
        ..drawLine(Offset(x, -34), Offset(x, -24), _line(AppColors.ink, 5.6))
        ..drawLine(Offset(x, -34), Offset(x, -24), _line(AppColors.silver, 2.4));
    }

    // Six months get ticked in turn, rest, then clear. The loop starts with all
    // six, so the still picture is a full streak.
    final u = (_t + 0.72) % 1;
    final clear = 1 - ((u - 0.92) / 0.08).clamp(0.0, 1.0);
    for (var i = 0; i < 6; i++) {
      final at = Offset(-19.0 + (i % 3) * 19, i < 3 ? -2 : 18);
      final cell = RRect.fromRectAndRadius(Rect.fromCenter(center: at, width: 14, height: 14), const Radius.circular(3.5));
      canvas
        ..drawRRect(cell, _fill(AppColors.bg))
        ..drawRRect(cell, _line(AppColors.ink, 1.4));
      final on = ((u - 0.04 - i * 0.1) / 0.05).clamp(0.0, 1.0);
      if (on == 0 || clear == 0) continue;
      final grow = Curves.easeOutBack.transform(on) * clear;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(grow);
      _shape(
        canvas,
        Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 14, height: 14), const Radius.circular(3.5))),
        AppColors.sun,
      );
      canvas
        ..drawPath(
          Path()
            ..moveTo(-3.6, 0.2)
            ..lineTo(-1, 3)
            ..lineTo(3.8, -3),
          _line(AppColors.ink, 2.4),
        )
        ..restore();
    }
    canvas.restore();

    // Sparks, then the flame.
    for (final (x, p) in const <(double, double)>[(68, 0), (80, 0.35), (90, 0.7)]) {
      final f = (_t * 3 + p) % 1;
      canvas.drawCircle(Offset(x + 2 * _wave(3, p), 56 - 34 * f), 1.8 * (1 - f), _fill(AppColors.coral));
    }
    final lick = 2.4 * _wave(5);
    final tall = 2 * _wave(4, 0.2);
    Path flame(double k) => Path()
      ..moveTo(0, 0)
      ..cubicTo(-15 * k, 0, -19 * k, -13 * k, -13 * k, -23 * k)
      ..cubicTo(-11 * k, -19 * k, -8 * k, -18 * k, -6 * k, -19 * k)
      ..cubicTo(-9 * k, -32 * k, -1 * k, -40 * k, (4 + lick) * k, (-46 - tall) * k)
      ..cubicTo(4 * k, -35 * k, 18 * k, -27 * k, 17 * k, -13 * k)
      ..cubicTo(16 * k, -4 * k, 9 * k, 0, 0, 0)
      ..close();
    canvas
      ..save()
      ..translate(77, 93);
    _shape(canvas, flame(1), AppColors.coral);
    canvas
      ..translate(0, -2)
      ..drawPath(flame(0.58), _fill(AppColors.sun))
      ..drawPath(flame(0.28), _fill(AppColors.surface))
      ..restore();
  }

  // -------------------------------------------------------------- taxi

  void _taxi(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.sky, AppColors.sunLight]);
    final sun = Offset(78, 22 + 1.2 * _wave(1));
    canvas
      ..drawCircle(sun, 13 + 1.2 * _wave(2), _fill(AppColors.sunGlow.withValues(alpha: 0.5)))
      ..drawCircle(sun, 9, _fill(AppColors.sun))
      ..drawCircle(sun, 9, _ink);
    _cloud(canvas, Offset(((_t + 0.25) % 1) * 150 - 25, 14), 0.7);

    // The city across the bay goes by once a loop.
    for (final (start, w, h, c) in const <(double, double, double, Color)>[
      (0.02, 15, 26, AppColors.violetLight),
      (0.16, 12, 38, AppColors.surface),
      (0.30, 17, 20, AppColors.lilac),
      (0.46, 12, 32, AppColors.violetLight),
      (0.60, 16, 24, AppColors.surface),
      (0.76, 12, 36, AppColors.lilac),
      (0.89, 13, 18, AppColors.violetLight),
    ]) {
      final x = (1 - (_t + start) % 1) * 140 - 20;
      _shape(canvas, Path()..addRect(Rect.fromLTWH(x - w / 2, 64 - h, w, h + 4)), c);
      for (var y = 64 - h + 6; y < 58; y += 7) {
        canvas
          ..drawLine(Offset(x - 2.5, y), Offset(x - 2.5, y + 1.5), _line(AppColors.ink.withValues(alpha: 0.45), 1.6))
          ..drawLine(Offset(x + 2.5, y), Offset(x + 2.5, y + 1.5), _line(AppColors.ink.withValues(alpha: 0.45), 1.6));
      }
    }
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(-4, 64, _w + 4, 82)), AppColors.royal);
    for (final (i, (x, y)) in const <(double, double)>[(14, 69), (46, 72), (80, 69)].indexed) {
      final dx = 3 * _wave(2, i / 3);
      canvas.drawLine(Offset(x + dx, y), Offset(x + 9 + dx, y), _line(AppColors.surface.withValues(alpha: 0.6), 1.6));
    }
    // Sea wall, then the road with its marks rushing back.
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(-4, 78, _w + 4, 86)), AppColors.surface);
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(-4, 86, _w + 4, _h + 4)), AppColors.inkSoft);
    for (var i = 0; i < 4; i++) {
      final x = (1 - (_t * 5 + i / 4) % 1) * 136 - 20;
      canvas.drawLine(Offset(x, 105), Offset(x + 13, 105), _line(AppColors.sun, 2.4));
    }

    // Puffs from the exhaust.
    for (var i = 0; i < 3; i++) {
      final f = (_t * 6 + i / 3) % 1;
      canvas.drawCircle(Offset(15 - 16 * f, 89 - 6 * f), 1.5 + 2.5 * f, _fill(AppColors.surface.withValues(alpha: 0.8 * (1 - f))));
    }

    canvas
      ..save()
      ..translate(50, 95 - 0.9 * _wave(12).abs());

    // Luggage, hopping a little behind the car's own bounce.
    final hop = 1.4 * math.max(0, _wave(6, 0.15));
    canvas
      ..save()
      ..translate(0, -hop);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-19, -52, 0, -38, const Radius.circular(3))), AppColors.coral);
    canvas
      ..drawLine(const Offset(-14, -51), const Offset(-14, -39), _line(AppColors.ink, 1.5))
      ..drawLine(const Offset(-5, -51), const Offset(-5, -39), _line(AppColors.ink, 1.5))
      ..drawArc(const Rect.fromLTRB(-13, -56, -6, -48), math.pi, math.pi, false, _ink);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(2, -47, 17, -38, const Radius.circular(4.5))), AppColors.sky);
    canvas
      ..drawLine(const Offset(6.5, -46), const Offset(6.5, -39), _line(AppColors.ink, 1.5))
      ..restore()
      ..drawLine(const Offset(-21, -36.5), const Offset(19, -36.5), _line(AppColors.ink, 2.6));

    // Black body, yellow roof: a Mumbai kaali-peeli.
    _shape(
      canvas,
      Path()
        ..moveTo(-26, -18)
        ..lineTo(-20, -32)
        ..quadraticBezierTo(-19, -35, -15, -35)
        ..lineTo(13, -35)
        ..quadraticBezierTo(17, -35, 19, -32)
        ..lineTo(26, -18)
        ..close(),
      AppColors.sun,
    );
    for (final window in const <List<Offset>>[
      <Offset>[Offset(-21, -19), Offset(-16, -31), Offset(-2, -31), Offset(-2, -19)],
      <Offset>[Offset(2, -19), Offset(2, -31), Offset(14, -31), Offset(20, -19)],
    ]) {
      _shape(canvas, Path()..addPolygon(window, true), AppColors.surface);
    }
    // The traveller in the back looks out.
    canvas
      ..save()
      ..clipRect(const Rect.fromLTRB(-20, -30, -3, -19.6))
      ..drawCircle(Offset(-9, -22 - 0.6 * _wave(4)), 4.6, _fill(_skin))
      ..drawArc(Rect.fromCircle(center: Offset(-9, -22.5 - 0.6 * _wave(4)), radius: 4.8), math.pi, math.pi, true, _fill(AppColors.ink))
      ..restore();
    _shape(
      canvas,
      Path()
        ..moveTo(-38, -4)
        ..lineTo(-38, -14)
        ..quadraticBezierTo(-37, -19, -31, -19)
        ..lineTo(27, -19)
        ..quadraticBezierTo(38, -17, 39, -10)
        ..lineTo(39, -4)
        ..close(),
      AppColors.ink,
    );
    canvas
      ..drawLine(const Offset(-36, -10.5), const Offset(34, -10.5), _line(AppColors.sun, 2.6))
      ..drawLine(const Offset(5, -15), const Offset(9, -15), _line(AppColors.silver, 1.6))
      ..drawCircle(const Offset(37, -12), 2.6, _fill(AppColors.sunLight))
      ..drawCircle(const Offset(37, -12), 2.6, _line(AppColors.ink, 1.2));
    canvas.restore();

    // Wheels stay on the road while the body bounces.
    for (final x in const <double>[28, 73]) {
      final hub = Offset(x, 93);
      canvas
        ..drawCircle(hub, 7.5, _fill(AppColors.ink))
        ..drawCircle(hub, 4.4, _fill(AppColors.silver));
      for (var i = 0; i < 3; i++) {
        final a = (_t * 10 + i / 6) * math.pi * 2;
        final spoke = Offset(math.cos(a), math.sin(a)) * 3.8;
        canvas.drawLine(hub - spoke, hub + spoke, _line(AppColors.ink, 1.2));
      }
    }
  }

  static void _cloud(Canvas canvas, Offset at, double size) {
    for (final (dx, dy, r) in const <(double, double, double)>[(-8, 1, 5), (0, -2, 7.5), (9, 1, 5.5)]) {
      canvas.drawCircle(at + Offset(dx, dy) * size, r * size, _fill(AppColors.surface));
    }
  }

  // ------------------------------------------------------------ photos

  void _photos(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.lilac, AppColors.sunLight]);

    // Fairy lights on the upper string, twinkling in turn.
    Offset string(double x, double top, double sag) => Offset(x, top + sag * math.sin(x / _w * math.pi));
    void cord(double top, double sag) {
      final path = Path()..moveTo(-2, top);
      for (double x = 0; x <= _w + 2; x += 4) {
        path.lineTo(x, string(x, top, sag).dy);
      }
      canvas.drawPath(path, _ink);
    }

    cord(5, 5);
    for (var i = 0; i < 7; i++) {
      final at = string(7 + i * 14.4, 5, 5) + const Offset(0, 4);
      final lit = 0.5 + 0.5 * _wave(3, i / 7);
      canvas
        ..drawCircle(at, 4 + 2 * lit, _fill(AppColors.sunGlow.withValues(alpha: 0.6 * lit)))
        ..drawCircle(at, 2.5, _fill(Color.lerp(AppColors.surface, AppColors.sun, lit)!))
        ..drawCircle(at, 2.5, _line(AppColors.ink, 1.2));
    }

    cord(27, 6);
    _print(canvas, string(27, 27, 6), 0.09 * _wave(2) - 0.05, _beachPrint);
    _print(canvas, string(73, 27, 6), 0.09 * _wave(2, 0.3) + 0.05, _hillPrint);

    // A camera on the table; its flash goes off twice a loop.
    canvas
      ..drawRect(const Rect.fromLTRB(-2, 98, _w + 2, _h + 2), _fill(AppColors.catHeritage))
      ..drawLine(const Offset(-2, 98), const Offset(_w + 2, 98), _ink);
    final flash = ((_t * 2 + 0.6) % 1 / 0.16).clamp(0.0, 1.0);
    final press = math.sin(flash * math.pi);
    canvas
      ..save()
      ..translate(50, 101 + press);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(5, -29 + press, 13, -22, const Radius.circular(1.5))), AppColors.coral);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-11, -28, 1, -20, const Radius.circular(2))), AppColors.sunLight);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-19, -23, 19, 0, const Radius.circular(5))), AppColors.royal);
    canvas
      ..drawLine(const Offset(-18, -16), const Offset(18, -16), _line(AppColors.surface, 1.6))
      ..drawCircle(const Offset(0, -11), 8.5, _fill(AppColors.surface))
      ..drawCircle(const Offset(0, -11), 8.5, _ink)
      ..drawCircle(const Offset(0, -11), 5, _fill(AppColors.ink))
      ..drawCircle(const Offset(-1.6, -12.8), 1.4, _fill(AppColors.surface));
    if (press > 0.01) {
      const bulb = Offset(-5, -24);
      canvas.drawCircle(bulb, 15 * press, _fill(AppColors.surface.withValues(alpha: 0.55 * press)));
      for (var i = 0; i < 8; i++) {
        final a = i / 8 * math.pi * 2;
        final ray = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(bulb + ray * (6 + 5 * flash), bulb + ray * (9 + 9 * flash), _line(AppColors.sun.withValues(alpha: press), 2.2));
      }
    }
    canvas.restore();
  }

  /// A white-edged print that swings from its peg at [peg].
  void _print(Canvas canvas, Offset peg, double angle, void Function(Canvas canvas) picture) {
    const view = Rect.fromLTRB(-14, 5, 14, 31);
    canvas
      ..save()
      ..translate(peg.dx, peg.dy)
      ..rotate(angle);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-17.5, 1.5, 17.5, 39, const Radius.circular(2.5))), AppColors.surface);
    canvas
      ..save()
      ..clipRect(view);
    picture(canvas);
    canvas
      ..restore()
      ..drawRect(view, _line(AppColors.ink, 1.4));
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-2, -4, 2, 5, const Radius.circular(1))), AppColors.catFood);
    canvas.restore();
  }

  void _beachPrint(Canvas canvas) {
    canvas
      ..drawRect(const Rect.fromLTRB(-14, 5, 14, 22), _fill(AppColors.sky))
      ..drawCircle(const Offset(-6, 12), 3.6, _fill(AppColors.sun))
      ..drawRect(const Rect.fromLTRB(-14, 18, 14, 25), _fill(AppColors.royal))
      ..drawRect(const Rect.fromLTRB(-14, 24, 14, 31), _fill(AppColors.sunLight))
      ..drawPath(
        Path()
          ..moveTo(8, 29)
          ..quadraticBezierTo(8, 20, 5, 14),
        _line(AppColors.catHeritage, 2.4),
      );
    for (final tip in const <Offset>[Offset(-3, 15), Offset(0, 9), Offset(9, 8), Offset(13, 14)]) {
      canvas.drawLine(const Offset(5, 14), tip, _line(AppColors.green, 2.6));
    }
  }

  void _hillPrint(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTRB(-14, 5, 14, 31), _fill(AppColors.coral));
    canvas.drawCircle(const Offset(5, 13), 4, _fill(AppColors.sunLight));
    _shape(canvas, Path()..addPolygon(const <Offset>[Offset(-18, 32), Offset(-5, 13), Offset(8, 32)], true), AppColors.violet);
    _shape(canvas, Path()..addPolygon(const <Offset>[Offset(-4, 33), Offset(8, 19), Offset(20, 33)], true), AppColors.catTrek);
  }

  // -------------------------------------------------------------- sail

  void _sail(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.sky, AppColors.mintLight]);
    const sun = Offset(22, 24);
    for (var i = 0; i < 10; i++) {
      final a = (i / 10 + _t / 5) * math.pi * 2;
      final ray = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(sun + ray * 13, sun + ray * (16.5 + _wave(3, i.isEven ? 0 : 0.5)), _line(AppColors.sun, 2.4));
    }
    canvas
      ..drawCircle(sun, 9.5, _fill(AppColors.sun))
      ..drawCircle(sun, 9.5, _ink);
    _cloud(canvas, Offset(((_t + 0.55) % 1) * 150 - 25, 18), 0.8);

    // Two gulls glide over, flapping.
    for (final (start, y, flaps) in const <(double, double, int)>[(0.15, 34, 6), (0.27, 42, 7)]) {
      final x = ((_t + start) % 1) * 130 - 15;
      final wing = 2.5 + 2 * _wave(flaps, start);
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, y - wing)
          ..quadraticBezierTo(x - 2, y - wing - 1, x, y)
          ..quadraticBezierTo(x + 2, y - wing - 1, x + 6, y - wing),
        _ink,
      );
    }

    // Rows of swell; each drifts one whole wave at a time so the loop joins up.
    void swell(double y, double height, int times, Color color) {
      const length = 26.0;
      final path = Path()..moveTo(-6, _h + 4);
      for (double x = -6; x <= _w + 6; x += 2) {
        path.lineTo(x, y + height * math.sin((x / length + _t * times) * math.pi * 2));
      }
      path
        ..lineTo(_w + 6, _h + 4)
        ..close();
      _shape(canvas, path, color);
    }

    swell(72, 1.4, 2, AppColors.mapWave);

    canvas
      ..save()
      ..translate(56, 85 + 1.8 * _wave(2))
      ..rotate(0.06 * _wave(2, 0.2));
    final puff = 2.5 * _wave(3);
    canvas.drawLine(const Offset(0, -3), const Offset(0, -55), _line(AppColors.ink, 2.6));
    _shape(
      canvas,
      Path()
        ..moveTo(2.5, -50)
        ..quadraticBezierTo(23 + puff, -32, 25, -12)
        ..lineTo(2.5, -12)
        ..close(),
      AppColors.surface,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(-2.5, -44)
        ..quadraticBezierTo(-10 + puff * 0.5, -26, -19, -12)
        ..lineTo(-2.5, -12)
        ..close(),
      AppColors.sun,
    );
    final flutter = 1.2 * _wave(8);
    _shape(
      canvas,
      Path()
        ..moveTo(0, -60)
        ..quadraticBezierTo(5, -61 + flutter, 11, -57 + flutter)
        ..lineTo(0, -53)
        ..close(),
      AppColors.coral,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(-26, -8)
        ..lineTo(29, -8)
        ..quadraticBezierTo(24, 7, 14, 8)
        ..lineTo(-14, 8)
        ..quadraticBezierTo(-23, 5, -26, -8)
        ..close(),
      AppColors.coral,
    );
    canvas
      ..drawLine(const Offset(-21, -2), const Offset(23, -2), _line(AppColors.surface, 2))
      ..restore();

    swell(90, 2, 3, AppColors.royal);
    swell(101, 1.8, 4, AppColors.violetText);
  }

  // ----------------------------------------------------------- letters

  void _letters(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.sky, AppColors.sunLight]);
    _cloud(canvas, Offset(((_t + 0.15) % 1) * 150 - 25, 16), 0.75);
    _cloud(canvas, Offset(((_t + 0.7) % 1) * 150 - 25, 34), 0.5);
    _shape(
      canvas,
      Path()
        ..moveTo(-4, 92)
        ..quadraticBezierTo(50, 82, 104, 92)
        ..lineTo(104, _h + 4)
        ..lineTo(-4, _h + 4)
        ..close(),
      AppColors.catTrek,
    );

    // A round Indian post box: the body, its base and a domed cap.
    final gulp = math.max(0, _wave(4, 0.62)).toDouble();
    canvas
      ..save()
      ..translate(64, 98)
      ..scale(1 + 0.03 * gulp, 1 - 0.03 * gulp);
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-19, -7, 19, 1, const Radius.circular(2.5))), AppColors.ink);
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(-16, -52, 16, -7)), AppColors.coral);
    canvas.drawRect(const Rect.fromLTRB(9, -51, 15, -8), _fill(AppColors.ink.withValues(alpha: 0.14)));
    _shape(
      canvas,
      Path()
        ..moveTo(-20, -52)
        ..quadraticBezierTo(-17, -68, 0, -69)
        ..quadraticBezierTo(17, -68, 20, -52)
        ..close(),
      AppColors.coral,
    );
    canvas
      ..drawLine(const Offset(-9, -44), const Offset(9, -44), _line(AppColors.ink, 5))
      ..drawRRect(RRect.fromLTRBR(-9, -34, 9, -18, const Radius.circular(2)), _fill(AppColors.surface))
      ..drawRRect(RRect.fromLTRBR(-9, -34, 9, -18, const Radius.circular(2)), _line(AppColors.ink, 1.4));
    for (final (y, w) in const <(double, double)>[(-30, 5.5), (-26, 5.5), (-22, 3)]) {
      canvas.drawLine(Offset(-5.5, y), Offset(w, y), _line(AppColors.ink, 1.3));
    }
    canvas.restore();

    // Letters arc in from the left and drop into the slot, one after another.
    for (final (i, color) in const <Color>[AppColors.surface, AppColors.sun, AppColors.surface, AppColors.mint].indexed) {
      final f = (_t + i / 4 + 0.1) % 1;
      if (f > 0.9) continue;
      final k = f / 0.9;
      final at = Offset(-14 + 76 * k, 46 - 34 * math.sin(k * math.pi) + 8 * k);
      final shrink = k < 0.82 ? 1.0 : 1 - (k - 0.82) / 0.18;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(-0.5 + 0.9 * k)
        ..scale(math.max(0.01, shrink));
      _shape(canvas, Path()..addRRect(RRect.fromLTRBR(-11, -7.5, 11, 7.5, const Radius.circular(1.5))), color);
      canvas
        ..drawPath(
          Path()
            ..moveTo(-11, -7)
            ..lineTo(0, 1.5)
            ..lineTo(11, -7),
          _line(AppColors.ink, 1.5),
        )
        ..restore();
    }
  }

  // ---------------------------------------------------------- receipts

  void _receipts(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.mintLight, AppColors.sunLight]);
    for (final (x, y, p) in const <(double, double, double)>[(14, 20, 0), (86, 16, 0.4), (90, 50, 0.7), (10, 56, 0.25)]) {
      final s = 1.2 + 2 * math.max(0, _wave(3, p));
      canvas.drawPath(
        Path()..addPolygon(<Offset>[Offset(x, y - s * 1.5), Offset(x + s * 0.6, y), Offset(x, y + s * 1.5), Offset(x - s * 0.6, y)], true),
        _fill(AppColors.sun),
      );
    }
    canvas
      ..drawRect(const Rect.fromLTRB(-2, 92, _w + 2, _h + 2), _fill(AppColors.catHeritage))
      ..drawLine(const Offset(-2, 92), const Offset(_w + 2, 92), _ink);

    // The bill climbs out of the till line by line, waits, then is torn off.
    final u = (_t * 2 + 0.6) % 1;
    final out = Curves.easeOut.transform((u / 0.55).clamp(0.0, 1.0));
    final off = Curves.easeIn.transform(((u - 0.86) / 0.14).clamp(0.0, 1.0));
    final tall = 42 * out;
    canvas
      ..save()
      ..translate(44 + 10 * off, 62 - 46 * off)
      ..rotate(0.35 * off);
    if (tall > 2 && off < 1) {
      final bill = Path()
        ..moveTo(-15, 0)
        ..lineTo(-15, -tall);
      for (var i = 0; i < 5; i++) {
        bill
          ..lineTo(-12 + i * 6.0, -tall - 3)
          ..lineTo(-9 + i * 6.0, -tall);
      }
      bill
        ..lineTo(15, 0)
        ..close();
      _shape(canvas, bill, AppColors.surface);
      canvas
        ..save()
        ..clipPath(bill);
      for (final (i, w) in const <double>[14, 9, 14, 11].indexed) {
        final y = -tall + 7 + i * 7.5;
        canvas
          ..drawLine(Offset(-10, y), Offset(-10 + w, y), _line(AppColors.ink.withValues(alpha: 0.45), 1.8))
          ..drawLine(Offset(7, y), Offset(10, y), _line(AppColors.green, 1.8));
      }
      canvas.restore();
    }
    canvas.restore();

    // The till.
    _shape(
      canvas,
      Path()
        ..moveTo(18, 94)
        ..lineTo(23, 60)
        ..lineTo(65, 60)
        ..lineTo(70, 94)
        ..close(),
      AppColors.royal,
    );
    canvas.drawLine(const Offset(27, 62), const Offset(61, 62), _line(AppColors.ink, 4));
    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 4; c++) {
        final lit = ((_t * 24).floor() % 8) == r * 4 + c && out < 1;
        _shape(
          canvas,
          Path()..addRRect(RRect.fromLTRBR(28 + c * 8.5, 69 + r * 8, 34 + c * 8.5, 74 + r * 8, const Radius.circular(1.2))),
          lit ? AppColors.sun : AppColors.surface,
        );
      }
    }
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(15, 87, 73, 97, const Radius.circular(2.5))), AppColors.violet);

    // Coins, the top one spinning.
    for (var i = 0; i < 3; i++) {
      _shape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(86, 95.0 - i * 4), width: 18, height: 7)), AppColors.gold);
    }
    final lift = 4 + 3 * _wave(2).abs();
    final side = math.cos(_t * 4 * math.pi * 2).abs();
    _shape(canvas, Path()..addOval(Rect.fromCenter(center: Offset(86, 74 - lift), width: 3 + 12 * side, height: 15)), AppColors.sun);
  }

  // ------------------------------------------------------------- stall

  void _stall(Canvas canvas) {
    _sky(canvas, const <Color>[AppColors.sunLight, AppColors.catFood]);
    final sun = Offset(80, 22 + _wave(1));
    canvas
      ..drawCircle(sun, 8, _fill(AppColors.sun))
      ..drawCircle(sun, 8, _ink)
      ..drawRect(const Rect.fromLTRB(-2, 98, _w + 2, _h + 2), _fill(AppColors.inkSoft))
      ..drawLine(const Offset(-2, 98), const Offset(_w + 2, 98), _ink)
      // The back of the stall and its poles.
      ..drawRect(const Rect.fromLTRB(16, 36, 84, 74), _fill(AppColors.violetText));
    for (final x in const <double>[16, 84]) {
      canvas.drawLine(Offset(x, 34), Offset(x, 98), _line(AppColors.ink, 3.4));
    }

    // Lamps swaying under the awning.
    for (final (x, p) in const <(double, double)>[(27, 0), (74, 0.4)]) {
      final sway = 2 * _wave(2, p);
      final bulb = Offset(x + sway, 54);
      canvas
        ..drawLine(Offset(x, 40), bulb, _line(AppColors.ink, 1.3))
        ..drawCircle(bulb, 7 + 1.2 * _wave(4, p), _fill(AppColors.sunGlow.withValues(alpha: 0.5)))
        ..drawCircle(bulb, 3.2, _fill(AppColors.sun))
        ..drawCircle(bulb, 3.2, _line(AppColors.ink, 1.2));
    }

    // The host, waving hello.
    final nod = 0.8 * _wave(4);
    final hand = Offset(68 + 3.5 * _wave(4), 47 - 1.5 * _wave(8).abs());
    canvas
      ..drawLine(const Offset(58, 70), hand, _line(AppColors.ink, 7))
      ..drawLine(const Offset(58, 70), hand, _line(AppColors.mint, 3.6))
      ..drawCircle(hand, 3.2, _fill(_skin))
      ..drawCircle(hand, 3.2, _line(AppColors.ink, 1.4));
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(39, 63, 61, 90, const Radius.circular(9))), AppColors.mint);
    final head = Offset(50, 55 + nod);
    canvas
      ..drawCircle(head, 8.4, _fill(_skin))
      ..drawCircle(head, 8.4, _ink)
      ..drawArc(Rect.fromCircle(center: head + const Offset(0, -0.6), radius: 8.4), math.pi, math.pi, true, _fill(AppColors.ink))
      ..drawCircle(head + const Offset(-3, 1.6), 1, _fill(AppColors.ink))
      ..drawCircle(head + const Offset(3, 1.6), 1, _fill(AppColors.ink))
      ..drawArc(Rect.fromCircle(center: head + const Offset(0, 2.6), radius: 3), 0.4, math.pi - 0.8, false, _line(AppColors.ink, 1.2));

    // The counter, with jars and a "come in" heart.
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(11, 77, 89, 98)), AppColors.surface);
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(8, 73, 92, 79)), AppColors.catHeritage);
    for (final (x, c) in const <(double, Color)>[(20, AppColors.sky), (31, AppColors.coral), (80, AppColors.sun)]) {
      _shape(canvas, Path()..addRRect(RRect.fromLTRBR(x - 4, 63, x + 4, 73, const Radius.circular(2))), c);
      canvas.drawLine(Offset(x - 3, 62.4), Offset(x + 3, 62.4), _line(AppColors.ink, 2.6));
    }
    final beat = 1 + 0.12 * _wave(6).abs();
    canvas
      ..save()
      ..translate(50, 89)
      ..scale(beat);
    _shape(
      canvas,
      Path()
        ..moveTo(0, 5)
        ..cubicTo(-10, -1, -5, -8, 0, -3)
        ..cubicTo(5, -8, 10, -1, 0, 5)
        ..close(),
      AppColors.coral,
    );
    canvas.restore();

    // The awning, its scallops rippling in the breeze.
    const stripe = 80 / 6;
    for (var i = 0; i < 6; i++) {
      final x = 10 + i * stripe;
      final drop = 40 + 1.6 * _wave(3, i / 6);
      _shape(
        canvas,
        Path()
          ..moveTo(16 + i * 68 / 6, 22)
          ..lineTo(16 + (i + 1) * 68 / 6, 22)
          ..lineTo(x + stripe, drop)
          ..arcToPoint(Offset(x, drop), radius: const Radius.circular(stripe / 2))
          ..close(),
        i.isEven ? AppColors.coral : AppColors.surface,
      );
    }
  }

  @override
  bool shouldRepaint(ScenePainter old) => old.scene != scene || old.clock != clock;
}
