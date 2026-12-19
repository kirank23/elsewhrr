import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// A still picture for a category: one object, two or three flat colours, on a
/// plain tint. Categories added later, without a picture, get their plain icon.
class CategoryArt extends StatelessWidget {
  const CategoryArt(this.icon, {super.key, this.size = 64});

  /// The category's icon key.
  final String icon;
  final double size;

  static const Map<String, Color> _tints = <String, Color>{
    'walks': AppColors.greenLight,
    'treks': AppColors.skyLight,
    'food': AppColors.sunLight,
    'workshops': AppColors.dangerLight,
    'camping': AppColors.greenLight,
    'water': AppColors.skyLight,
    'nightlife': AppColors.violetLight,
    'wellness': AppColors.dangerLight,
  };

  static Set<String> get drawn => _tints.keys.toSet();

  @override
  Widget build(BuildContext context) {
    final tint = _tints[icon];
    if (tint == null) return IconTile(AppIcons.of(icon), size: size);
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(color: tint, borderRadius: AppRadii.mdR),
        child: CustomPaint(size: Size.square(size), painter: _CategoryPainter(icon)),
      ),
    );
  }
}

/// Draws on a 100 × 100 board.
class _CategoryPainter extends CustomPainter {
  const _CategoryPainter(this.icon);

  final String icon;

  static Paint _line([double width = 3.4]) => Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static void _shape(Canvas canvas, Path path, Color color) => canvas
    ..drawPath(path, Paint()..color = color)
    ..drawPath(path, _line());

  static Path _poly(List<Offset> points) => Path()..addPolygon(points, true);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    switch (icon) {
      case 'walks':
        _pin(canvas);
      case 'treks':
        _mountain(canvas);
      case 'food':
        _chai(canvas);
      case 'workshops':
        _pot(canvas);
      case 'camping':
        _tent(canvas);
      case 'water':
        _kayak(canvas);
      case 'nightlife':
        _notes(canvas);
      case 'wellness':
        _lotus(canvas);
    }
    canvas.restore();
  }

  void _pin(Canvas canvas) {
    _shape(
      canvas,
      Path()
        ..moveTo(50, 80)
        ..cubicTo(45, 68, 30, 58, 30, 41)
        ..arcToPoint(const Offset(70, 41), radius: const Radius.circular(20))
        ..cubicTo(70, 58, 55, 68, 50, 80)
        ..close(),
      AppColors.coral,
    );
    _shape(canvas, Path()..addOval(Rect.fromCircle(center: const Offset(50, 41), radius: 7)), AppColors.surface);
  }

  void _mountain(Canvas canvas) {
    _shape(canvas, _poly(const <Offset>[Offset(50, 24), Offset(82, 76), Offset(18, 76)]), AppColors.catTrek);
    _shape(
      canvas,
      _poly(const <Offset>[Offset(50, 24), Offset(62, 43.5), Offset(55, 48), Offset(50, 43), Offset(45, 48), Offset(38, 43.5)]),
      AppColors.surface,
    );
  }

  void _chai(Canvas canvas) {
    for (final x in const <double>[43, 57]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 34)
          ..cubicTo(x - 5, 29, x + 5, 25, x, 20),
        _line(),
      );
    }
    _shape(canvas, _poly(const <Offset>[Offset(31, 42), Offset(69, 42), Offset(64, 80), Offset(36, 80)]), AppColors.surface);
    _shape(canvas, _poly(const <Offset>[Offset(32.3, 52), Offset(67.7, 52), Offset(64, 80), Offset(36, 80)]), AppColors.bronze);
  }

  void _pot(Canvas canvas) {
    _shape(
      canvas,
      Path()
        ..moveTo(37, 35)
        ..cubicTo(16, 46, 24, 76, 39, 78)
        ..lineTo(61, 78)
        ..cubicTo(76, 76, 84, 46, 63, 35)
        ..close(),
      AppColors.catFood,
    );
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(32, 26, 68, 36, const Radius.circular(4))), AppColors.catFood);
    canvas.drawLine(const Offset(28, 56), const Offset(72, 56), _line());
  }

  void _tent(Canvas canvas) {
    _shape(canvas, _poly(const <Offset>[Offset(50, 27), Offset(84, 76), Offset(16, 76)]), AppColors.sun);
    _shape(canvas, _poly(const <Offset>[Offset(50, 46), Offset(63, 76), Offset(37, 76)]), AppColors.surface);
  }

  void _kayak(Canvas canvas) {
    _shape(
      canvas,
      Path()
        ..moveTo(14, 43)
        ..quadraticBezierTo(50, 53, 86, 43)
        ..quadraticBezierTo(74, 64, 50, 64)
        ..quadraticBezierTo(26, 64, 14, 43)
        ..close(),
      AppColors.royal,
    );
    final wave = Path()..moveTo(20, 76);
    for (final x in const <double>[20, 40, 60]) {
      wave
        ..quadraticBezierTo(x + 5, 70, x + 10, 76)
        ..quadraticBezierTo(x + 15, 82, x + 20, 76);
    }
    canvas
      ..drawPath(wave, _line())
      ..drawLine(const Offset(40, 48), const Offset(64, 24), _line());
    canvas
      ..save()
      ..translate(67, 21)
      ..rotate(-0.785);
    _shape(canvas, Path()..addOval(const Rect.fromLTRB(-8, -5, 8, 5)), AppColors.surface);
    canvas.restore();
  }

  void _notes(Canvas canvas) {
    _shape(canvas, _poly(const <Offset>[Offset(40, 32), Offset(71, 25), Offset(71, 36), Offset(40, 43)]), AppColors.violet);
    canvas
      ..drawLine(const Offset(40, 32), const Offset(40, 69), _line())
      ..drawLine(const Offset(71, 25), const Offset(71, 62), _line());
    for (final at in const <Offset>[Offset(32, 70), Offset(63, 63)]) {
      _shape(canvas, Path()..addOval(Rect.fromCenter(center: at, width: 17, height: 13)), AppColors.violet);
    }
  }

  void _lotus(Canvas canvas) {
    void petal(double angle, double length, Color color) {
      canvas
        ..save()
        ..translate(50, 74)
        ..rotate(angle);
      _shape(
        canvas,
        Path()
          ..moveTo(0, 0)
          ..cubicTo(-18, -length * 0.4, -10, -length * 0.8, 0, -length)
          ..cubicTo(10, -length * 0.8, 18, -length * 0.4, 0, 0)
          ..close(),
        color,
      );
      canvas.restore();
    }

    const pink = Color(0xFFF2A3C4);
    petal(-0.95, 42, pink);
    petal(0.95, 42, pink);
    petal(0, 48, AppColors.surface);
  }

  @override
  bool shouldRepaint(_CategoryPainter old) => old.icon != icon;
}
