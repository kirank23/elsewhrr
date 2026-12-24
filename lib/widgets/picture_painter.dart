import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Simple drawn objects: one thing, two or three flat colours, ink outline.
/// Used by the category sheet. Drawn on a 100 × 100 board.
class PicturePainter extends CustomPainter {
  const PicturePainter(this.icon);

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
      case 'monsoon':
        _umbrella(canvas);
      case 'heritage':
        _arch(canvas);
      case 'social':
        _friends(canvas);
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

  void _umbrella(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(50, 52)
        ..lineTo(50, 74)
        ..arcToPoint(const Offset(36, 74), radius: const Radius.circular(7)),
      _line(),
    );
    _shape(
      canvas,
      Path()
        ..moveTo(17, 54)
        ..arcToPoint(const Offset(83, 54), radius: const Radius.circular(33))
        ..quadraticBezierTo(72, 45, 61, 54)
        ..quadraticBezierTo(50, 45, 39, 54)
        ..quadraticBezierTo(28, 45, 17, 54)
        ..close(),
      AppColors.royal,
    );
    canvas.drawLine(const Offset(50, 21), const Offset(50, 16), _line());
  }

  void _arch(Canvas canvas) {
    _shape(canvas, Path()..addRect(const Rect.fromLTRB(24, 34, 76, 78)), AppColors.catFood);
    _shape(
      canvas,
      Path()
        ..moveTo(38, 78)
        ..lineTo(38, 60)
        ..arcToPoint(const Offset(62, 60), radius: const Radius.circular(12))
        ..lineTo(62, 78)
        ..close(),
      AppColors.surface,
    );
    _shape(canvas, Path()..addRRect(RRect.fromLTRBR(18, 24, 82, 35, const Radius.circular(3))), AppColors.sun);
  }

  void _friends(Canvas canvas) {
    void person(double x, Color color) {
      _shape(
        canvas,
        Path()
          ..moveTo(x - 18, 76)
          ..arcToPoint(Offset(x + 18, 76), radius: const Radius.circular(18))
          ..close(),
        color,
      );
      _shape(canvas, Path()..addOval(Rect.fromCircle(center: Offset(x, 41), radius: 11)), color);
    }

    person(63, AppColors.sun);
    person(38, AppColors.coral);
  }

  @override
  bool shouldRepaint(PicturePainter old) => old.icon != icon;
}
