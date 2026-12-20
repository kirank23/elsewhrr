import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/theme.dart';
import 'animated_icons.dart';
import 'brand_logo.dart';
import 'sticker.dart';

/// A QR code on a marigold pass: the wordmark and a sticker on top, the code
/// on a white panel, and who it belongs to below the tear line. A glint runs
/// over it now and then.
class QrCard extends StatelessWidget {
  const QrCard({
    super.key,
    required this.data,
    required this.title,
    this.caption,
    this.tag = 'Ticket',
    this.color = AppColors.sun,
    this.centre,
    this.size = AppSizes.qr,
    this.footer,
  });

  final String data;
  final String title;
  final String? caption;

  /// The sticker in the corner.
  final String tag;
  final Color color;

  /// Sits in the middle of the code, at most [centreSize] wide. The code
  /// carries enough spare data to be read around it.
  final Widget? centre;
  final double size;
  final Widget? footer;

  static const double centreSize = 40;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.md),
          child: Row(
            children: <Widget>[
              const BrandLogo(BrandMark.wordmarkBlack, height: 20, semanticLabel: null),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Sticker(tag, color: AppColors.surface, angle: AppTilt.stickerAlt),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadii.panelR,
            border: Border.all(width: AppSizes.outline),
          ),
          child: Semantics(
            label: 'QR code. $title',
            image: true,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                QrImageView(
                  data: data,
                  size: size,
                  padding: EdgeInsets.zero,
                  errorCorrectionLevel: centre == null ? QrErrorCorrectLevel.M : QrErrorCorrectLevel.H,
                  backgroundColor: AppColors.surface,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.ink),
                  dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.circle, color: AppColors.ink),
                ),
                if (centre != null)
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                    child: SizedBox.square(dimension: centreSize, child: centre),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const SizedBox(
          height: 20,
          width: double.infinity,
          child: CustomPaint(painter: _TearLine()),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xs, AppSpacing.xl, AppSpacing.lg),
          child: Column(
            children: <Widget>[
              Text(title, style: AppText.h2, textAlign: TextAlign.center),
              if (caption != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  caption!,
                  style: AppText.small.copyWith(color: AppColors.onTag(color)),
                  textAlign: TextAlign.center,
                ),
              ],
              if (footer != null) ...<Widget>[const SizedBox(height: AppSpacing.md), footer!],
            ],
          ),
        ),
      ],
    );
    return Center(
      child: Container(
        width: size + AppSpacing.lg * 2 + AppSpacing.xl * 2,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadii.cardR,
          border: Border.all(width: AppSizes.outline),
          boxShadow: AppShadows.popLarge,
        ),
        // Painted under the white panel, so it never crosses the code.
        child: PeriodicMotion(
          duration: const Duration(milliseconds: 1100),
          delay: const Duration(milliseconds: 500),
          rest: const Duration(seconds: 5),
          builder: (context, t) => CustomPaint(painter: _Glint(t), child: content),
        ),
      ),
    );
  }
}

/// Two notches and a dashed line, as on a ticket.
class _TearLine extends CustomPainter {
  const _TearLine();

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final line = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.outline;
    for (double x = 18; x < size.width - 18; x += 11) {
      canvas.drawLine(Offset(x, y), Offset(x + 6, y), line);
    }
    for (final (x, start) in <(double, double)>[(0, -1.5708), (size.width, 1.5708)]) {
      final notch = Rect.fromCircle(center: Offset(x, y), radius: 9);
      canvas
        ..drawArc(notch, start, 3.1416, true, Paint()..color = AppColors.bg)
        ..drawArc(notch, start, 3.1416, false, line);
    }
  }

  @override
  bool shouldRepaint(_TearLine old) => false;
}

/// Light sweeping across the pass.
class _Glint extends CustomPainter {
  const _Glint(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final x = -80 + (size.width + 160) * Curves.easeInOut.transform(t);
    canvas
      ..save()
      ..clipRRect(AppRadii.cardR.toRRect(Offset.zero & size))
      ..drawPath(
        Path()..addPolygon(<Offset>[Offset(x, 0), Offset(x + 34, 0), Offset(x - 26, size.height), Offset(x - 60, size.height)], true),
        Paint()..color = AppColors.surface.withValues(alpha: 0.35),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Glint old) => old.t != t;
}
