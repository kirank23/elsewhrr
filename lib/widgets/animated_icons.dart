import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Plays a short motion when it appears, when [trigger] changes, and again
/// after each [rest] (null plays it once). Nothing runs in between, and nothing at all with reduced
/// motion or when [active] is false. [builder] gets 0 to 1; both ends must look
/// the same.
class PeriodicMotion extends StatefulWidget {
  const PeriodicMotion({super.key, required this.duration, required this.builder, this.rest, this.trigger, this.active = true});

  final Duration duration;
  final Duration? rest;
  final Object? trigger;
  final bool active;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<PeriodicMotion> createState() => _PeriodicMotionState();
}

class _PeriodicMotionState extends State<PeriodicMotion> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)
    ..addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      if (widget.rest case final rest?) _next = Timer(rest, _play);
    });
  Timer? _next;

  void _play() {
    _next?.cancel();
    _next = null;
    if (mounted) unawaited(_c.forward(from: 0));
  }

  void _stop() {
    _next?.cancel();
    _next = null;
    _c
      ..stop()
      ..value = 0;
  }

  bool get _allowed => widget.active && !MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_allowed) {
      _stop();
    } else if (!_c.isAnimating && _next == null) {
      _play();
    }
  }

  @override
  void didUpdateWidget(PeriodicMotion old) {
    super.didUpdateWidget(old);
    if (!_allowed) {
      if (old.active) _stop();
    } else if (!old.active || old.trigger != widget.trigger) {
      _play();
    }
  }

  @override
  void dispose() {
    _next?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(animation: _c, builder: (context, _) => widget.builder(context, _c.value)),
  );
}

/// A bell that rings while there is something [unread], and again when more
/// arrives.
class RingingBell extends StatelessWidget {
  const RingingBell({super.key, required this.unread, this.size = 22, this.color = AppColors.ink, this.icon = Icons.notifications_none_rounded});

  final int unread;
  final double size;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => PeriodicMotion(
    duration: const Duration(milliseconds: 1000),
    rest: const Duration(seconds: 7),
    trigger: unread,
    active: unread > 0,
    builder: (context, t) => frame(t, Icon(icon, size: size, color: color)),
  );

  /// Swings from its top and dies down.
  static Widget frame(double t, Widget bell) =>
      Transform.rotate(alignment: const Alignment(0, -0.8), angle: 0.42 * math.sin(t * math.pi * 6) * (1 - t), child: bell);
}

/// The streak flame: flares up and settles.
class FlickeringFlame extends StatelessWidget {
  const FlickeringFlame({super.key, this.size = AppSizes.iconSm, this.color = AppColors.sun});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => PeriodicMotion(
    duration: const Duration(milliseconds: 1200),
    rest: const Duration(seconds: 9),
    builder: (context, t) => frame(t, size: size, color: color),
  );

  static Widget frame(double t, {double size = AppSizes.iconSm, Color color = AppColors.sun}) {
    final flare = math.sin(t * math.pi);
    return Transform(
      alignment: Alignment.bottomCenter,
      transform: Matrix4.diagonal3Values(1 - 0.08 * flare, 1 + 0.22 * flare * (0.6 + 0.4 * math.sin(t * math.pi * 7).abs()), 1)
        ..rotateZ(0.1 * math.sin(t * math.pi * 5) * flare),
      child: Icon(Icons.local_fire_department_rounded, size: size, color: Color.lerp(color, AppColors.coral, 0.55 * flare)),
    );
  }
}

/// The wishlist heart. Saving makes it beat with a little burst; removing
/// shrinks it back. Still until then, so lists stay calm while scrolling.
class HeartIcon extends StatefulWidget {
  const HeartIcon({super.key, required this.saved, this.size = 22, this.idleColor = AppColors.ink, this.savedColor = AppColors.danger});

  final bool saved;
  final double size;

  /// Outline colour before it's saved.
  final Color idleColor;
  final Color savedColor;

  @override
  State<HeartIcon> createState() => _HeartIconState();
}

class _HeartIconState extends State<HeartIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600), value: 1);

  @override
  void didUpdateWidget(HeartIcon old) {
    super.didUpdateWidget(old);
    if (old.saved != widget.saved && !MediaQuery.disableAnimationsOf(context)) unawaited(_c.forward(from: 0));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => HeartView(saved: widget.saved, t: _c.value, size: widget.size, idleColor: widget.idleColor, savedColor: widget.savedColor),
  );
}

/// One frame of the heart. At [t] 1 it rests.
class HeartView extends StatelessWidget {
  const HeartView({super.key, required this.saved, this.t = 1, this.size = 22, this.idleColor = AppColors.ink, this.savedColor = AppColors.danger});

  final bool saved;
  final double t;
  final double size;
  final Color idleColor;
  final Color savedColor;

  @override
  Widget build(BuildContext context) {
    final scale = saved ? (t < 0.2 ? 1 - 0.5 * (t / 0.2) : 0.5 + 0.5 * Curves.elasticOut.transform((t - 0.2) / 0.8)) : 1 - 0.25 * math.sin(t * math.pi);
    return CustomPaint(
      painter: saved && t < 1 ? _HeartBurst(t) : null,
      child: Transform.scale(
        scale: scale,
        child: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: size, color: saved ? savedColor : idleColor),
      ),
    );
  }
}

class _HeartBurst extends CustomPainter {
  const _HeartBurst(this.t);

  final double t;

  static const List<Color> _colors = <Color>[AppColors.coral, AppColors.sun, AppColors.royal, AppColors.coral, AppColors.sun, AppColors.violet];

  @override
  void paint(Canvas canvas, Size size) {
    final p = Curves.easeOut.transform(((t - 0.15) / 0.6).clamp(0.0, 1.0));
    if (p <= 0 || p >= 1) return;
    final centre = size.center(Offset.zero);
    for (final (i, color) in _colors.indexed) {
      final a = -math.pi / 2 + math.pi * 2 * i / _colors.length;
      final at = centre + Offset(math.cos(a), math.sin(a)) * size.width * (0.4 + 0.45 * p);
      canvas.drawCircle(at, 2 * (1 - p), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_HeartBurst old) => old.t != t;
}

/// How a tab's icon moves.
enum TabMotion {
  /// The compass swings right round: Explore.
  spin,

  /// The sparkles twinkle: Plan.
  twinkle,

  /// The seal turns like a coin: Passport.
  turn,

  /// The ticket waves: Trips.
  wave,

  /// A plain spring, once.
  pop,
}

/// A bottom tab's icon. Moves when its tab is picked, and now and then while
/// it stays open; the other tabs keep still.
class TabIcon extends StatelessWidget {
  const TabIcon(this.icon, {super.key, required this.motion, required this.active, required this.color, this.size = AppSizes.iconMd + 2});

  final IconData icon;
  final TabMotion motion;
  final bool active;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => PeriodicMotion(
    duration: const Duration(milliseconds: 900),
    rest: motion == TabMotion.pop ? null : const Duration(seconds: 11),
    active: active,
    builder: (context, t) => frame(motion, t, Icon(icon, size: size, color: color)),
  );

  static Widget frame(TabMotion motion, double t, Widget icon) {
    final swell = math.sin(t * math.pi);
    return switch (motion) {
      TabMotion.spin => Transform.rotate(angle: math.pi * 2 * (t == 1 ? 0 : Curves.easeInOutBack.transform(t)), child: icon),
      TabMotion.twinkle => Transform.rotate(
        angle: 0.35 * math.sin(t * math.pi * 2),
        child: Transform.scale(scale: 1 + 0.28 * math.sin(t * math.pi * 4) * (1 - t), child: icon),
      ),
      TabMotion.turn => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.004)
          ..rotateY(math.pi * 2 * (t == 1 ? 0 : Curves.easeInOut.transform(t))),
        child: icon,
      ),
      TabMotion.wave => Transform.translate(
        offset: Offset(0, -2.5 * swell),
        child: Transform.rotate(angle: 0.38 * math.sin(t * math.pi * 4) * (1 - t), child: icon),
      ),
      TabMotion.pop => Transform.scale(scale: 1 + 0.25 * swell, child: icon),
    };
  }
}
