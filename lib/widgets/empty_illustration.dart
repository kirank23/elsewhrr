import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Simple original illustration drawn in code: a sun over hills with an icon
/// in a bubble. No copyrighted art.
class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration({super.key, this.icon = Icons.explore_rounded, this.size = 160});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size * 0.8,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(child: CustomPaint(painter: _HillsPainter())),
            Positioned(
              bottom: size * 0.16,
              child: Container(
                width: size * 0.34,
                height: size * 0.34,
                decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.card),
                child: Icon(icon, size: size * 0.17, color: AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * 0.72, h * 0.28), w * 0.22, Paint()..color = AppColors.sunLight.withValues(alpha: 0.6));
    canvas.drawCircle(Offset(w * 0.72, h * 0.28), w * 0.14, Paint()..color = AppColors.sun);
    final back = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.28, h * 0.42, w * 0.56, h * 0.7)
      ..quadraticBezierTo(w * 0.8, h * 0.52, w, h * 0.66)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = AppColors.headerTop);
    final front = Path()..moveTo(0, h * 0.9);
    for (double x = 0; x <= w; x += w / 20) {
      front.lineTo(x, h * 0.86 + math.sin(x / w * math.pi * 2) * h * 0.03);
    }
    front
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..color = AppColors.skyLight);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
