import 'package:flutter/material.dart';

/// Small, bounded adjustments for the device's shortest logical side.
///
/// Flutter already converts physical pixels to logical pixels, but two phones
/// can still expose noticeably different logical widths. The bounds keep the
/// design stable while giving compact phones a little more room and larger
/// phones a little more breathing space.
abstract final class AppResponsive {
  static const double referenceWidth = 390;
  static const double minScale = 0.90;
  static const double maxScale = 1.08;

  static double scaleForWidth(double width) => (width / referenceWidth).clamp(minScale, maxScale);

  static double scale(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return scaleForWidth(size.shortestSide);
  }

  /// The most a word that has a narrow column to itself may grow.
  static const double maxTightText = 1.6;

  /// How tight text is here: its size against the width of the screen. 1 on
  /// the reference phone; more with larger text or a narrower screen.
  static double crowding(BuildContext context) => MediaQuery.textScalerOf(context).scale(1) * referenceWidth / MediaQuery.sizeOf(context).width;

  /// Keeps a word in a narrow column from growing past what fits.
  static Widget tight({required Widget child}) => MediaQuery.withClampedTextScaling(maxScaleFactor: maxTightText, child: child);

  /// True when a label and what sits beside it need a line each.
  static bool stacks(BuildContext context) => crowding(context) > 1.4;

  /// [base] lines on a large phone, and more where text is tight.
  static int lines(BuildContext context, int base) {
    final c = crowding(context);
    if (c <= 0.97) return base;
    if (c <= 1.15) return base + 1;
    return c <= 1.4 ? base + 2 : base + 4;
  }

  static double size(BuildContext context, double value) => value * scale(context);

  static EdgeInsets padding(BuildContext context, EdgeInsetsGeometry value) {
    final resolved = value.resolve(Directionality.of(context));
    final factor = scale(context);
    return EdgeInsets.fromLTRB(resolved.left * factor, resolved.top * factor, resolved.right * factor, resolved.bottom * factor);
  }

  static BorderRadius radius(BuildContext context, BorderRadius value) {
    final factor = scale(context);
    return BorderRadius.only(
      topLeft: Radius.elliptical(value.topLeft.x * factor, value.topLeft.y * factor),
      topRight: Radius.elliptical(value.topRight.x * factor, value.topRight.y * factor),
      bottomLeft: Radius.elliptical(value.bottomLeft.x * factor, value.bottomLeft.y * factor),
      bottomRight: Radius.elliptical(value.bottomRight.x * factor, value.bottomRight.y * factor),
    );
  }
}
