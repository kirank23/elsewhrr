import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// The city at the top of Home, with a map pin that hops now and then. A new
/// city slides in and makes the pin hop straight away.
class CityButton extends StatelessWidget {
  const CityButton({super.key, required this.city, this.onTap});

  final String city;

  /// Null when there is only one city.
  final VoidCallback? onTap;

  static const double _pinFrom = 88;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: onTap != null,
      label: 'City: $city${onTap == null ? '' : '. Change city'}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0.85),
        borderRadius: AppRadii.pillR,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
            child: LayoutBuilder(
              builder: (context, c) {
                // A long streak beside it on a small phone leaves room for the name only.
                final pin = c.maxWidth >= _pinFrom;
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: pin ? AppSpacing.sm : AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (pin) ...<Widget>[
                        HoppingPin(key: ValueKey<String>(city)),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Flexible(
                        child: AnimatedSwitcher(
                          duration: still ? Duration.zero : AppDurations.page,
                          switchInCurve: AppDurations.enter,
                          transitionBuilder: (child, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.6),
                                end: Offset.zero,
                              ).animate(a),
                              child: child,
                            ),
                          ),
                          child: Text(
                            city,
                            key: ValueKey<String>(city),
                            style: AppText.chip,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (onTap != null && pin)
                        const AppIcon(
                          Icons.keyboard_arrow_down_rounded,
                          size: AppSizes.iconMd,
                          color: AppColors.ink,
                        )
                      else if (pin)
                        const SizedBox(width: AppSpacing.xxs),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Hops when it appears, then every few seconds.
class HoppingPin extends StatelessWidget {
  const HoppingPin({super.key});

  @override
  Widget build(BuildContext context) => PeriodicMotion(
    duration: const Duration(milliseconds: 1100),
    rest: const Duration(seconds: 4),
    builder: (context, t) => PinView(t: t),
  );
}

/// One frame of the hop. [t] runs 0 to 1 and looks the same at both ends.
class PinView extends StatelessWidget {
  const PinView({super.key, this.t = 0});

  final double t;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(20, 28), painter: _PinPainter(t));
}

class _PinPainter extends CustomPainter {
  const _PinPainter(this.t);

  final double t;

  static final Paint _ink = Paint()
    ..color = AppColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8
    ..strokeJoin = StrokeJoin.round;

  double _seg(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final foot = Offset(size.width / 2, size.height - 5);
    final lift = math.sin(_seg(0.16, 0.6) * math.pi);
    // Crouches before the hop and again as it lands.
    final squash =
        0.16 * math.sin(_seg(0, 0.18) * math.pi) +
        0.2 * math.sin(_seg(0.58, 0.82) * math.pi);

    final ring = _seg(0.58, 1);
    if (ring > 0 && ring < 1) {
      canvas.drawOval(
        Rect.fromCenter(
          center: foot,
          width: 6 + 13 * ring,
          height: 2.5 + 5 * ring,
        ),
        Paint()
          ..color = AppColors.accentRed.withValues(alpha: 1 - ring)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: foot,
        width: 8 - 4 * lift,
        height: 3 - 1.4 * lift,
      ),
      Paint()..color = AppColors.ink.withValues(alpha: 0.3 - 0.15 * lift),
    );

    canvas
      ..save()
      ..translate(foot.dx, foot.dy - 5 * lift)
      ..scale(1 + squash * 0.7, 1 - squash);
    final pin = Path()
      ..moveTo(0, 0)
      ..cubicTo(-2, -4, -6.5, -6.5, -6.5, -10.5)
      ..arcToPoint(const Offset(6.5, -10.5), radius: const Radius.circular(6.5))
      ..cubicTo(6.5, -6.5, 2, -4, 0, 0)
      ..close();
    canvas
      ..drawPath(pin, Paint()..color = AppColors.accentRed)
      ..drawPath(pin, _ink)
      ..drawCircle(
        const Offset(0, -10.5),
        2.3,
        Paint()..color = AppColors.surface,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.t != t;
}
