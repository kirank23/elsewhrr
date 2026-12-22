import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'animated_icons.dart';
import 'app_icon.dart';

/// How an icon in a box moves.
enum IconMotion { ring, beat, turn, wave, bob, slide, scan }

/// An icon that makes one small move when it appears and again every few
/// seconds, in a way that suits it. Boxes take turns, so a page of them never
/// moves all at once. Still with reduced motion.
class MovingIcon extends StatelessWidget {
  const MovingIcon(
    this.icon, {
    super.key,
    this.size = AppSizes.iconMd,
    this.color = AppColors.ink,
    this.motion,
  });

  final IconData icon;
  final double size;
  final Color color;

  /// Defaults to what suits [icon].
  final IconMotion? motion;

  static const Duration _rest = Duration(milliseconds: 5200);

  static final Map<IconData, IconMotion> _motions = <IconData, IconMotion>{
    for (final i in const <IconData>[
      Icons.notifications_none_rounded,
      Icons.notifications_rounded,
      Icons.campaign_rounded,
      Icons.timer_rounded,
      Icons.hourglass_top_rounded,
    ])
      i: IconMotion.ring,
    for (final i in const <IconData>[
      Icons.favorite_rounded,
      Icons.favorite_border_rounded,
      Icons.health_and_safety_outlined,
      Icons.contact_emergency_rounded,
      Icons.approval_rounded,
      Icons.stars_rounded,
      Icons.star_rounded,
      Icons.verified_rounded,
      Icons.add_rounded,
    ])
      i: IconMotion.beat,
    for (final i in const <IconData>[
      Icons.qr_code_2_rounded,
      Icons.savings_rounded,
      Icons.savings_outlined,
      Icons.payments_rounded,
      Icons.percent_rounded,
      Icons.settings_rounded,
      Icons.emoji_events_rounded,
    ])
      i: IconMotion.turn,
    for (final i in const <IconData>[
      Icons.contacts_rounded,
      Icons.people_rounded,
      Icons.people_outline_rounded,
      Icons.person_rounded,
      Icons.card_giftcard_rounded,
      Icons.local_offer_rounded,
      Icons.local_offer_outlined,
      Icons.storefront_rounded,
    ])
      i: IconMotion.wave,
    Icons.qr_code_scanner_rounded: IconMotion.scan,
    Icons.logout_rounded: IconMotion.slide,
    Icons.local_shipping_rounded: IconMotion.slide,
  };

  static IconMotion motionOf(IconData icon) => _motions[icon] ?? IconMotion.bob;

  @override
  Widget build(BuildContext context) {
    final m = motion ?? motionOf(icon);
    final child = AppIcon(icon, size: size, color: color);
    return PeriodicMotion(
      duration: Duration(milliseconds: m == IconMotion.scan ? 1500 : 900),
      delay: const Duration(milliseconds: 250),
      rest: _rest,
      builder: (context, t) => frame(m, t, child, size),
    );
  }

  /// One frame. Both ends look like the plain icon.
  static Widget frame(IconMotion motion, double t, Widget icon, double size) {
    final swell = math.sin(t * math.pi);
    return switch (motion) {
      IconMotion.ring => Transform.rotate(
        angle: 0.4 * math.sin(t * math.pi * 6) * (1 - t),
        alignment: Alignment.topCenter,
        child: icon,
      ),
      IconMotion.beat => Transform.scale(
        scale: 1 + 0.24 * math.sin(t * math.pi * 2).abs() * (1 - t * 0.4),
        child: icon,
      ),
      IconMotion.turn => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.004)
          ..rotateY(math.pi * 2 * (t == 1 ? 0 : Curves.easeInOut.transform(t))),
        child: icon,
      ),
      IconMotion.wave => Transform.translate(
        offset: Offset(0, -size * 0.1 * swell),
        child: Transform.rotate(
          angle: 0.32 * math.sin(t * math.pi * 4) * (1 - t),
          child: icon,
        ),
      ),
      IconMotion.bob => Transform.translate(
        offset: Offset(
          0,
          -size * 0.2 * math.sin(t * math.pi * 2).abs() * (1 - t * 0.5),
        ),
        child: icon,
      ),
      // Out through the door, and back in from the other side.
      IconMotion.slide => Transform.translate(
        offset: Offset(
          size * 0.28 * math.sin(t * math.pi * 2) * (1 - t * 0.3),
          0,
        ),
        child: icon,
      ),
      IconMotion.scan => CustomPaint(
        foregroundPainter: _ScanLine(t),
        child: icon,
      ),
    };
  }
}

/// The scanner's light, down and back up.
class _ScanLine extends CustomPainter {
  const _ScanLine(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final y = size.height * (0.5 - 0.36 * math.cos(t * math.pi * 4));
    canvas.drawLine(
      Offset(size.width * 0.04, y),
      Offset(size.width * 0.96, y),
      Paint()
        ..color = AppColors.coral.withValues(
          alpha: math.min(1, math.sin(t * math.pi) * 2.5),
        )
        ..strokeWidth = math.max(2, size.height * 0.1)
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ScanLine old) => old.t != t;
}
