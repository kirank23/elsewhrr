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

  static double scaleForWidth(double width) =>
      (width / referenceWidth).clamp(minScale, maxScale);

  static double scale(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return scaleForWidth(size.shortestSide);
  }

  static double size(BuildContext context, double value) =>
      value * scale(context);

  static EdgeInsets padding(BuildContext context, EdgeInsetsGeometry value) {
    final resolved = value.resolve(Directionality.of(context));
    final factor = scale(context);
    return EdgeInsets.fromLTRB(
      resolved.left * factor,
      resolved.top * factor,
      resolved.right * factor,
      resolved.bottom * factor,
    );
  }

  static BorderRadius radius(BuildContext context, BorderRadius value) {
    final factor = scale(context);
    return BorderRadius.only(
      topLeft: Radius.elliptical(
        value.topLeft.x * factor,
        value.topLeft.y * factor,
      ),
      topRight: Radius.elliptical(
        value.topRight.x * factor,
        value.topRight.y * factor,
      ),
      bottomLeft: Radius.elliptical(
        value.bottomLeft.x * factor,
        value.bottomLeft.y * factor,
      ),
      bottomRight: Radius.elliptical(
        value.bottomRight.x * factor,
        value.bottomRight.y * factor,
      ),
    );
  }
}
