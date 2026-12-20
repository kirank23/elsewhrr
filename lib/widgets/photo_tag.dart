import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A see-through label on a photo: why a listing is here, "New", "3 left". The
/// photo shows through, and the ink text stays readable on any photo.
class PhotoTag extends StatelessWidget {
  const PhotoTag(this.text, {super.key, this.outlined = false});

  final String text;

  /// For "Sponsored", which has to stand out.
  final bool outlined;

  /// Ink on this over black is still 7:1.
  static const double opacity = 0.7;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: AppSpacing.xs),
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: opacity),
      borderRadius: AppRadii.pillR,
      border: outlined ? Border.all(width: 1.5) : null,
    ),
    child: Text(
      text,
      style: AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// A discount, as a shop's price tag: a point with a hole and its string.
class OfferTag extends StatelessWidget {
  const OfferTag(this.percentOff, {super.key});

  final int percentOff;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$percentOff% off',
    excludeSemantics: true,
    child: CustomPaint(
      painter: const _TagPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 3, 8, 5),
        child: Text('$percentOff% OFF', style: AppText.sticker.copyWith(color: AppColors.ink), maxLines: 1),
      ),
    ),
  );
}

class _TagPainter extends CustomPainter {
  const _TagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const line = 1.5;
    // Leaves room at the foot for the hard shadow.
    final h = size.height - 3;
    final r = Rect.fromLTWH(1, 1, size.width - 2, h - 1);
    final neck = r.left + 9;
    const c = 4.0;
    final tag = Path()
      ..moveTo(neck, r.top)
      ..lineTo(r.right - c, r.top)
      ..quadraticBezierTo(r.right, r.top, r.right, r.top + c)
      ..lineTo(r.right, r.bottom - c)
      ..quadraticBezierTo(r.right, r.bottom, r.right - c, r.bottom)
      ..lineTo(neck, r.bottom)
      ..lineTo(r.left, r.center.dy + 3)
      ..quadraticBezierTo(r.left - 1, r.center.dy, r.left, r.center.dy - 3)
      ..close();
    final ink = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final hole = Offset(neck + 2, r.center.dy);
    canvas
      ..drawPath(tag.shift(const Offset(0, 1.5)), Paint()..color = AppColors.ink)
      ..drawPath(tag, Paint()..color = AppColors.coral)
      ..drawPath(tag, ink)
      ..drawCircle(hole, 2.2, Paint()..color = AppColors.surface)
      ..drawCircle(hole, 2.2, ink..strokeWidth = 1.2)
      ..drawPath(
        Path()
          ..moveTo(hole.dx, hole.dy)
          ..cubicTo(hole.dx - 2, hole.dy - 8, hole.dx - 8, hole.dy - 10, hole.dx - 6, hole.dy - 14),
        ink,
      );
  }

  @override
  bool shouldRepaint(_TagPainter old) => false;
}
