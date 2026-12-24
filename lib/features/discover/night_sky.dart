import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/animated_icons.dart';

/// A midnight sky with a moon, stars that twinkle now and then and one that
/// shoots across. Behind [child], which sets the size. Still with reduced
/// motion. [NightSky.page] fills a whole screen with it.
class NightSky extends StatelessWidget {
  const NightSky({super.key, required this.child}) : page = false;

  const NightSky.page({super.key, required this.child}) : page = true;

  final Widget child;
  final bool page;

  @override
  Widget build(BuildContext context) => PeriodicMotion(
    duration: const Duration(milliseconds: 2400),
    rest: const Duration(seconds: 4),
    builder: (context, t) => RepaintBoundary(
      child: CustomPaint(
        painter: page ? NightSkyPainter.page(t, top: MediaQuery.paddingOf(context).top) : NightSkyPainter(t),
        child: RepaintBoundary(child: child),
      ),
    ),
  );
}

/// One frame of the sky. [t] 0 and 1 look the same.
class NightSkyPainter extends CustomPainter {
  const NightSkyPainter(this.t) : page = false, top = 0;

  const NightSkyPainter.page(this.t, {required this.top}) : page = true;

  final double t;
  final bool page;

  /// The status bar's height: a page's moon sits below it, by the title.
  final double top;

  /// A page's stars, the same every time. Small and soft, as words and cards
  /// go over them.
  static final List<(double, double, double, bool)> _pageStars = () {
    final r = math.Random(7);
    return <(double, double, double, bool)>[
      for (var i = 0; i < 64; i++) (r.nextDouble(), r.nextDouble(), i % 9 == 0 ? 3 + r.nextDouble() * 1.6 : 0.8 + r.nextDouble() * 0.7, i % 9 == 0),
    ];
  }();

  /// Where (0 to 1 across and down), how big, and whether it's a four-point
  /// sparkle instead of a dot. Kept to the edges, away from the words.
  static const List<(double, double, double, bool)> _stars = <(double, double, double, bool)>[
    (0.03, 0.16, 1.2, false),
    (0.21, 0.10, 1.4, false),
    (0.36, 0.07, 1, false),
    (0.52, 0.10, 3.4, true),
    (0.62, 0.22, 1.2, false),
    (0.70, 0.08, 1.4, false),
    (0.76, 0.34, 4.6, true),
    (0.83, 0.62, 1.3, false),
    (0.79, 0.86, 3.6, true),
    (0.92, 0.88, 1.4, false),
    (0.97, 0.56, 1.1, false),
    (0.60, 0.93, 1.2, false),
    (0.40, 0.94, 1, false),
    (0.19, 0.93, 3, true),
    (0.03, 0.84, 1.3, false),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas
      ..drawRect(
        box,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[AppColors.ink, AppColors.night, AppColors.nightGlow],
          ).createShader(page ? Rect.fromLTWH(0, 0, size.width * 1.4, size.height * 1.4) : box),
      )
      ..save()
      ..clipRect(box);
    _moon(canvas, page ? Offset(size.width - 40, top + 30) : Offset(size.width * 0.9, size.height * 0.2));
    for (final (i, (x, y, r, sparkle)) in (page ? _pageStars : _stars).indexed) {
      // Each star dims and brightens in its own time.
      final glow = 0.75 + 0.25 * math.cos((t * (1 + i % 2) + i * 0.17) * math.pi * 2);
      final at = Offset(size.width * x, size.height * y);
      final paint = Paint()..color = (sparkle ? AppColors.sunGlow : AppColors.onInk).withValues(alpha: page ? glow * 0.7 : glow);
      if (sparkle) {
        canvas.drawPath(_sparkle(at, r * (0.7 + 0.3 * glow)), paint);
      } else {
        canvas.drawCircle(at, r, paint);
      }
    }
    _shootingStar(canvas, size);
    canvas.restore();
  }

  static void _moon(Canvas canvas, Offset at) {
    canvas
      ..drawCircle(at, 20, Paint()..color = AppColors.sunGlow.withValues(alpha: 0.12))
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: at, radius: 10)),
          Path()..addOval(Rect.fromCircle(center: at + const Offset(-5, -3), radius: 9)),
        ),
        Paint()..color = AppColors.sunGlow,
      );
  }

  static Path _sparkle(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r);

  void _shootingStar(Canvas canvas, Size size) {
    final p = (t - 0.2) / 0.35;
    if (p <= 0 || p >= 1) return;
    final head = Offset(size.width * (0.3 + 0.5 * p), size.height * (0.02 + 0.3 * p));
    final tail = head - (page ? Offset(size.width * 0.16, size.height * 0.05) : Offset(size.width * 0.12, size.height * 0.08));
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: <Color>[
            AppColors.onInk.withValues(alpha: 0),
            AppColors.onInk.withValues(alpha: math.sin(p * math.pi)),
          ],
        ).createShader(Rect.fromPoints(tail, head)),
    );
  }

  @override
  bool shouldRepaint(NightSkyPainter old) => old.t != t || old.page != page || old.top != top;
}
