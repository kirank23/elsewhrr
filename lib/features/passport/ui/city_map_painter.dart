import 'package:flutter/material.dart';

import '../../../theme/theme.dart';
import '../domain/area_progress.dart';
import '../domain/city_map.dart';

/// Fill of an area, by how far the person is.
Color areaFill(AreaProgress? p) {
  if (p == null || !p.isLive) return AppColors.mapSoon;
  if (p.isGold) return AppColors.sun;
  return p.inProgress ? AppColors.sky : AppColors.surface;
}

/// The water behind the map, with small waves.
class WaterPainter extends CustomPainter {
  const WaterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.mapWater);
    final line = Paint()
      ..color = AppColors.mapWave
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const gap = 34.0;
    var odd = false;
    for (double y = 14; y < size.height; y += gap / 1.6) {
      final path = Path();
      for (double x = odd ? 8 : 25; x < size.width; x += gap * 1.6) {
        path
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 4, y - 4, x + 8, y)
          ..quadraticBezierTo(x + 12, y + 4, x + 16, y);
      }
      canvas.drawPath(path, line);
      odd = !odd;
    }
  }

  @override
  bool shouldRepaint(WaterPainter old) => false;
}

/// Shoreline, areas and borders. Labels and pins are widgets on top.
class CityMapPainter extends CustomPainter {
  CityMapPainter({required this.map, required this.progress, required this.camera, required this.transform, this.selectedId}) : super(repaint: transform);

  final CityMap map;
  final Map<String, AreaProgress> progress;
  final MapCamera camera;
  final TransformationController transform;
  final String? selectedId;

  static const double border = 1.2;
  static const double selectedBorder = 3.5;
  static const double dimmed = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    // Line widths are in screen pixels, so they don't grow with the zoom.
    final px = 1 / (camera.fit * transform.value.getMaxScaleOnAxis());
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * px
      ..strokeJoin = StrokeJoin.round;

    canvas
      ..save()
      ..translate(camera.origin.dx, camera.origin.dy)
      ..scale(camera.fit)
      ..drawPath(map.outline, stroke(AppColors.surface, 9))
      ..drawPath(map.outline, Paint()..color = AppColors.surface);

    final hatch = <double, Paint>{};
    for (final a in map.areas) {
      final p = progress[a.id];
      final alpha = selectedId == null || selectedId == a.id ? 1.0 : dimmed;
      canvas.drawPath(a.path, Paint()..color = areaFill(p).withValues(alpha: alpha));
      if (p != null && p.isLive) continue;
      final paint = hatch.putIfAbsent(alpha, () => stroke(AppColors.mapHatch.withValues(alpha: alpha), 2));
      canvas
        ..save()
        ..clipPath(a.path);
      final b = a.bounds;
      for (double x = b.left - b.height; x < b.right; x += 6) {
        canvas.drawLine(Offset(x, b.bottom), Offset(x + b.height, b.top), paint);
      }
      canvas.restore();
    }
    for (final a in map.areas) {
      if (a.id == selectedId) continue;
      canvas.drawPath(a.path, stroke(AppColors.ink.withValues(alpha: selectedId == null ? 1 : dimmed), border));
    }
    if (selectedId case final id?) {
      if (map.area(id) case final a?) canvas.drawPath(a.path, stroke(AppColors.royal, selectedBorder));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CityMapPainter old) =>
      old.map != map || old.progress != progress || old.selectedId != selectedId || old.camera.viewport != camera.viewport || old.transform != transform;
}
