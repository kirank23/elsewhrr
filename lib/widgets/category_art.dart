import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'picture_painter.dart';
import 'scenes.dart';

/// Our own drawing for a kind of experience, shown until its host adds a
/// photo. Still, so a page full of them costs nothing.
class CategoryArt extends StatelessWidget {
  const CategoryArt(this.categoryId, {super.key, this.about = '', this.variant = 0});

  final String categoryId;

  /// What it shows, usually the title. A drawing never claims to be something
  /// else: only pottery gets the potter's wheel.
  final String about;

  /// 0 is the main drawing, 1 the thing itself on a street map, 2 a close-up.
  final int variant;

  static final RegExp _pottery = RegExp('pot|clay|ceramic', caseSensitive: false);

  static const Map<String, WelcomeScene> _scenes = <String, WelcomeScene>{
    'treks': WelcomeScene.trek,
    'food': WelcomeScene.chai,
    'workshops': WelcomeScene.pottery,
    'camping': WelcomeScene.squad,
  };

  static const Map<String, Color> _grounds = <String, Color>{'walks': AppColors.sunGlow, 'nightlife': AppColors.lilac, 'wellness': AppColors.mint};

  /// The second drawing never has the same ground as the first.
  Color _ground(bool second) {
    final first = _grounds[categoryId] ?? AppColors.sky;
    if (!second) return first;
    return first == AppColors.sky ? AppColors.sunGlow : AppColors.sky;
  }

  /// Scenes are drawn on a 100 × 110 board.
  static const double _sceneRatio = 1.1;

  @override
  Widget build(BuildContext context) {
    if (variant % 3 == 2) {
      return ClipRect(
        child: Transform.scale(
          scale: 1.7,
          alignment: const Alignment(0.1, 0.35),
          child: CategoryArt(categoryId, about: about),
        ),
      );
    }
    final second = variant % 3 == 1;
    final workshop = categoryId == 'workshops' && !_pottery.hasMatch(about);
    final scene = workshop || second ? null : _scenes[categoryId];
    return RepaintBoundary(
      child: ClipRect(
        child: scene == null
            ? CustomPaint(
                painter: _StreetsPainter(_ground(second)),
                child: FractionallySizedBox(
                  heightFactor: 0.86,
                  child: FittedBox(
                    child: CustomPaint(size: const Size.square(100), painter: PicturePainter(workshop ? 'social' : categoryId)),
                  ),
                ),
              )
            : FittedBox(
                fit: BoxFit.cover,
                alignment: const Alignment(0, 0.55),
                child: CustomPaint(size: const Size(100, 100 * _sceneRatio), painter: ScenePainter(scene, kAlwaysDismissedAnimation)),
              ),
      ),
    );
  }
}

/// City blocks and a dashed route, behind a drawn object.
class _StreetsPainter extends CustomPainter {
  const _StreetsPainter(this.ground);

  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final u = size.shortestSide / 100;
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final road = Paint()
      ..color = AppColors.surface.withValues(alpha: 0.7)
      ..strokeWidth = 9 * u;
    canvas
      ..drawLine(Offset(-10, h * 0.3), Offset(w + 10, h * 0.16), road)
      ..drawLine(Offset(-10, h * 0.86), Offset(w + 10, h * 0.7), road)
      ..drawLine(Offset(w * 0.2, -10), Offset(w * 0.3, h + 10), road)
      ..drawLine(Offset(w * 0.82, -10), Offset(w * 0.74, h + 10), road);
    final park = Paint()..color = AppColors.mint;
    for (final block in <Rect>[Rect.fromLTWH(w * 0.86, h * 0.3, w * 0.2, h * 0.3), Rect.fromLTWH(w * -0.04, h * 0.42, w * 0.2, h * 0.28)]) {
      canvas.drawRRect(RRect.fromRectAndRadius(block, Radius.circular(6 * u)), park);
    }
    final route = Path()
      ..moveTo(-10, h * 0.95)
      ..cubicTo(w * 0.2, h * 0.6, w * 0.3, h, w * 0.5, h * 0.8);
    final dash = Paint()
      ..color = AppColors.royal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * u
      ..strokeCap = StrokeCap.round;
    for (final m in route.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9 * u) {
        canvas.drawPath(m.extractPath(d, d + 4 * u), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_StreetsPainter old) => old.ground != ground;
}
