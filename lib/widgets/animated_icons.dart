import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/sounds.dart';
import '../theme/theme.dart';
import 'app_button.dart';

/// Plays a short motion when it appears, when [trigger] changes, and again
/// after each [rest] (null plays it once). Nothing runs in between, and nothing at all with reduced
/// motion or when [active] is false. [builder] gets 0 to 1; both ends must look
/// the same. With a [delay], the first motion waits as well.
class PeriodicMotion extends StatefulWidget {
  const PeriodicMotion({
    super.key,
    required this.duration,
    required this.builder,
    this.rest,
    this.delay,
    this.trigger,
    this.active = true,
  });

  final Duration duration;
  final Duration? rest;
  final Duration? delay;
  final Object? trigger;
  final bool active;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<PeriodicMotion> createState() => _PeriodicMotionState();
}

class _PeriodicMotionState extends State<PeriodicMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration)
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

  void _start() {
    if (widget.delay case final delay?) {
      _next?.cancel();
      _next = Timer(delay, _play);
    } else {
      _play();
    }
  }

  void _stop() {
    _next?.cancel();
    _next = null;
    _c
      ..stop()
      ..value = 0;
  }

  bool get _allowed =>
      widget.active && !MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_allowed) {
      _stop();
    } else if (!_c.isAnimating && _next == null) {
      _start();
    }
  }

  @override
  void didUpdateWidget(PeriodicMotion old) {
    super.didUpdateWidget(old);
    if (!_allowed) {
      if (old.active) _stop();
    } else if (old.trigger != widget.trigger) {
      _play();
    } else if (!old.active) {
      _start();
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
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) => widget.builder(context, _c.value),
    ),
  );
}

/// The notifications button. Tapping it rings the bell out loud, then opens
/// the list.
class BellButton extends StatefulWidget {
  const BellButton({
    super.key,
    required this.label,
    required this.unread,
    required this.onOpen,
    this.icon = Icons.notifications_none_rounded,
  });

  final String label;
  final int unread;
  final VoidCallback onOpen;
  final IconData icon;

  /// Long enough to see it ring.
  static const Duration ring = Duration(milliseconds: 450);

  @override
  State<BellButton> createState() => _BellButtonState();
}

class _BellButtonState extends State<BellButton> {
  Timer? _opening;
  int _taps = 0;

  void _tap() {
    if (_opening != null) return;
    Sounds.play(Sounds.bell);
    if (MediaQuery.disableAnimationsOf(context)) return widget.onOpen();
    setState(() {
      _taps++;
      _opening = Timer(BellButton.ring, () {
        setState(() => _opening = null);
        widget.onOpen();
      });
    });
  }

  @override
  void dispose() {
    _opening?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppIconButton(
    filled: true,
    icon: widget.icon,
    label: widget.label,
    onPressed: _tap,
    child: RingingBell(
      unread: widget.unread,
      taps: _taps,
      loud: _opening != null,
      icon: widget.icon,
    ),
  );
}

/// A bell that sways now and then, and rings while there is something
/// [unread], when more arrives, and on each of its [taps].
class RingingBell extends StatelessWidget {
  const RingingBell({
    super.key,
    required this.unread,
    this.taps = 0,
    this.loud = false,
    this.size = 22,
    this.color = AppColors.ink,
    this.icon = Icons.notifications_none_rounded,
  });

  final int unread;
  final int taps;

  /// Shows sound waves.
  final bool loud;
  final double size;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => PeriodicMotion(
    duration: const Duration(milliseconds: 1000),
    rest: Duration(seconds: unread > 0 ? 7 : 11),
    trigger: (unread, taps),
    builder: (context, t) => frame(
      t,
      Icon(icon, size: size, color: color),
      swing: loud || unread > 0 ? 0.42 : 0.2,
      loud: loud,
    ),
  );

  /// Swings from its top and dies down.
  static Widget frame(
    double t,
    Widget bell, {
    double swing = 0.42,
    bool loud = false,
  }) => CustomPaint(
    painter: loud && t > 0 && t < 1 ? _BellWaves(t) : null,
    child: Transform.rotate(
      alignment: const Alignment(0, -0.8),
      angle: swing * math.sin(t * math.pi * 6) * (1 - t),
      child: bell,
    ),
  );
}

/// Two arcs spreading out on each side of the bell.
class _BellWaves extends CustomPainter {
  const _BellWaves(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    for (final (i, color) in const <Color>[
      AppColors.accentRed,
      AppColors.royal,
    ].indexed) {
      final p = ((t * 2 - i * 0.25) % 1).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = color.withValues(alpha: (1 - p) * (1 - t))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      final box = Rect.fromCircle(
        center: centre,
        radius: size.width * (0.5 + 0.35 * p),
      );
      canvas
        ..drawArc(box, -0.5, 1, false, paint)
        ..drawArc(box, math.pi - 0.5, 1, false, paint);
    }
  }

  @override
  bool shouldRepaint(_BellWaves old) => old.t != t;
}

/// The streak flame: flares up and settles.
class FlickeringFlame extends StatelessWidget {
  const FlickeringFlame({
    super.key,
    this.size = AppSizes.iconSm,
    this.color = AppColors.sun,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => PeriodicMotion(
    duration: const Duration(milliseconds: 1200),
    rest: const Duration(seconds: 9),
    builder: (context, t) => frame(t, size: size, color: color),
  );

  static Widget frame(
    double t, {
    double size = AppSizes.iconSm,
    Color color = AppColors.sun,
  }) {
    final flare = math.sin(t * math.pi);
    return Transform(
      alignment: Alignment.bottomCenter,
      transform: Matrix4.diagonal3Values(
        1 - 0.08 * flare,
        1 + 0.22 * flare * (0.6 + 0.4 * math.sin(t * math.pi * 7).abs()),
        1,
      )..rotateZ(0.1 * math.sin(t * math.pi * 5) * flare),
      child: Icon(
        Icons.local_fire_department_rounded,
        size: size,
        color: Color.lerp(color, AppColors.coral, 0.55 * flare),
      ),
    );
  }
}

/// The wishlist heart. Until it's saved it gives a soft double beat every few
/// seconds, each at its own pace so a list never beats together. Saving makes
/// it jump with a little burst, then rest; removing shrinks it back.
class HeartIcon extends StatefulWidget {
  const HeartIcon({
    super.key,
    required this.saved,
    this.size = 22,
    this.idleColor = AppColors.ink,
    this.savedColor = AppColors.accentRed,
    this.onPhoto = false,
  });

  final bool saved;
  final double size;

  /// Outline colour before it's saved.
  final Color idleColor;
  final Color savedColor;

  /// White outline over a see-through fill, so it shows on any photo without a
  /// circle behind it.
  final bool onPhoto;

  @override
  State<HeartIcon> createState() => _HeartIconState();
}

class _HeartIconState extends State<HeartIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );

  @override
  void didUpdateWidget(HeartIcon old) {
    super.didUpdateWidget(old);
    if (old.saved != widget.saved && !MediaQuery.disableAnimationsOf(context))
      unawaited(_c.forward(from: 0));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pace = (widget.key ?? this).hashCode % 2500;
    return PeriodicMotion(
      duration: const Duration(milliseconds: 900),
      delay: Duration(milliseconds: 1500 + pace),
      rest: Duration(milliseconds: 4500 + pace),
      active: !widget.saved,
      builder: (context, idle) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => HeartView(
          saved: widget.saved,
          t: _c.value,
          idle: idle,
          size: widget.size,
          idleColor: widget.idleColor,
          savedColor: widget.savedColor,
          onPhoto: widget.onPhoto,
        ),
      ),
    );
  }
}

/// One frame of the heart. At [t] 1 it rests; [idle] is the soft double beat.
class HeartView extends StatelessWidget {
  const HeartView({
    super.key,
    required this.saved,
    this.t = 1,
    this.idle = 0,
    this.size = 22,
    this.idleColor = AppColors.ink,
    this.savedColor = AppColors.accentRed,
    this.onPhoto = false,
  });

  final bool saved;
  final double t;
  final double idle;
  final double size;
  final Color idleColor;
  final Color savedColor;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    const softRed = Color(0xFFEF7B85);
    final colorPulse = saved && t < 1
        ? Curves.easeInOut.transform(math.sin(t * math.pi))
        : 0.0;
    final heartColor = Color.lerp(savedColor, softRed, 0.32 * colorPulse)!;
    final scale = saved
        ? (t < 0.2
              ? 1 - 0.5 * (t / 0.2)
              : 0.5 + 0.5 * Curves.elasticOut.transform((t - 0.2) / 0.8))
        : (1 - 0.25 * math.sin(t * math.pi)) *
              (1 + 0.2 * math.sin(idle * math.pi * 2).abs() * (1 - 0.5 * idle));
    return CustomPaint(
      painter: saved && t < 1 ? _HeartBurst(t) : null,
      child: Transform.scale(
        scale: scale,
        child: onPhoto
            ? Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Icon(
                    Icons.favorite_rounded,
                    size: size,
                    color: saved
                        ? heartColor
                        : AppColors.ink.withValues(alpha: 0.35),
                  ),
                  if (!saved)
                    Icon(
                      Icons.favorite_border_rounded,
                      size: size,
                      color: AppColors.onInk,
                      shadows: <Shadow>[Shadow(color: AppColors.ink.withValues(alpha: 0.6), blurRadius: 3)],
                    ),
                ],
              )
            : Icon(
                saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: size,
                color: saved ? heartColor : idleColor,
              ),
      ),
    );
  }
}

class _HeartBurst extends CustomPainter {
  const _HeartBurst(this.t);

  final double t;

  static const List<Color> _colors = <Color>[
    AppColors.accentRed,
    AppColors.sun,
    AppColors.royal,
    AppColors.accentRed,
    AppColors.sun,
    AppColors.violet,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final p = Curves.easeOut.transform(((t - 0.15) / 0.6).clamp(0.0, 1.0));
    if (p <= 0 || p >= 1) return;
    final centre = size.center(Offset.zero);
    for (final (i, color) in _colors.indexed) {
      final a = -math.pi / 2 + math.pi * 2 * i / _colors.length;
      final at =
          centre +
          Offset(math.cos(a), math.sin(a)) * size.width * (0.4 + 0.45 * p);
      canvas.drawCircle(at, 2 * (1 - p), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_HeartBurst old) => old.t != t;
}

/// A big heart that springs up over a photo when it's saved, then floats away.
/// Nothing shows at any other time.
class HeartPop extends StatefulWidget {
  const HeartPop({super.key, required this.saved});

  final bool saved;

  @override
  State<HeartPop> createState() => _HeartPopState();
}

class _HeartPopState extends State<HeartPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
    value: 1,
  );

  @override
  void didUpdateWidget(HeartPop old) {
    super.didUpdateWidget(old);
    if (MediaQuery.disableAnimationsOf(context)) return;
    if (widget.saved && !old.saved) unawaited(_c.forward(from: 0));
    if (!widget.saved && old.saved) _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => HeartPopView(t: _c.value),
        ),
      ),
    ),
  );
}

/// One frame of the big heart. Gone at [t] 0 and 1.
class HeartPopView extends StatelessWidget {
  const HeartPopView({super.key, required this.t, this.size = 88});

  final double t;
  final double size;

  @override
  Widget build(BuildContext context) {
    const softRed = Color(0xFFEF7B85);
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final grow = Curves.easeOutBack.transform((t / 0.35).clamp(0.0, 1.0));
    final leave = Curves.easeIn.transform(((t - 0.6) / 0.4).clamp(0.0, 1.0));
    return Transform.translate(
      offset: Offset(0, -size * 0.5 * leave),
      child: Transform.rotate(
        angle: 0.16 * math.sin(t * math.pi * 3) * (1 - t),
        child: Transform.scale(
          scale: grow * (1 + 0.15 * leave),
          child: Opacity(
            opacity: 1 - leave,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(
                  Icons.favorite_rounded,
                  size: size,
                  color: Color.lerp(
                    AppColors.accentRed,
                    softRed,
                    0.35 * Curves.easeInOut.transform(math.sin(t * math.pi)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
  const TabIcon(
    this.icon, {
    super.key,
    required this.motion,
    required this.active,
    required this.color,
    this.size = AppSizes.iconMd + 2,
  });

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
    builder: (context, t) =>
        frame(motion, t, Icon(icon, size: size, color: color)),
  );

  static Widget frame(TabMotion motion, double t, Widget icon) {
    final swell = math.sin(t * math.pi);
    return switch (motion) {
      TabMotion.spin => Transform.rotate(
        angle: math.pi * 2 * (t == 1 ? 0 : Curves.easeInOutBack.transform(t)),
        child: icon,
      ),
      TabMotion.twinkle => Transform.rotate(
        angle: 0.35 * math.sin(t * math.pi * 2),
        child: Transform.scale(
          scale: 1 + 0.28 * math.sin(t * math.pi * 4) * (1 - t),
          child: icon,
        ),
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
        child: Transform.rotate(
          angle: 0.38 * math.sin(t * math.pi * 4) * (1 - t),
          child: icon,
        ),
      ),
      TabMotion.pop => Transform.scale(scale: 1 + 0.25 * swell, child: icon),
    };
  }
}
