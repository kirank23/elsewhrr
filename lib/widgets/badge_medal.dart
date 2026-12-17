import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/enums/enums.dart';
import '../theme/theme.dart';

enum BadgeMedalState { locked, progress, earned }

/// The Badge widget (BUILD_PROMPT §12): chunky hexagon, tier rim colour,
/// category icon in the centre, city ribbon. Locked = grey + padlock;
/// progress = colour fills from the bottom like water with a gentle wave;
/// earned = full colour + a shine sweep on first view. Crisp 40–200 px.
class BadgeMedal extends StatefulWidget {
  const BadgeMedal({
    super.key,
    required this.category,
    required this.tier,
    required this.label,
    this.city,
    this.state = BadgeMedalState.earned,
    this.size = 96,
    this.progress = 0,
    this.shine = false,
  });

  final BadgeCategory category;
  final BadgeTier tier;
  final String label;
  final String? city;
  final BadgeMedalState state;
  final double size;

  /// 0..1, used when [state] is progress.
  final double progress;

  /// Play the shine sweep once (first view of an earned badge).
  final bool shine;

  static Color tierColor(BadgeTier t) => switch (t) {
    BadgeTier.bronze => AppColors.bronze,
    BadgeTier.silver => AppColors.silver,
    BadgeTier.gold => AppColors.gold,
  };

  static Color categoryColor(BadgeCategory c) => switch (c) {
    BadgeCategory.monsoon => AppColors.catMonsoon,
    BadgeCategory.food => AppColors.catFood,
    BadgeCategory.heritage => AppColors.catHeritage,
    BadgeCategory.trek => AppColors.catTrek,
    BadgeCategory.social => AppColors.catSocial,
  };

  static IconData categoryIcon(BadgeCategory c) => AppIcons.of(c.dbValue);

  @override
  State<BadgeMedal> createState() => _BadgeMedalState();
}

class _BadgeMedalState extends State<BadgeMedal> with TickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  late final AnimationController _shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (widget.state == BadgeMedalState.progress && !reduce) {
      if (!_wave.isAnimating) _wave.repeat();
    } else {
      _wave.stop();
    }
    if (widget.shine && widget.state == BadgeMedalState.earned && !reduce && _shine.status == AnimationStatus.dismissed) {
      _shine.forward();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    _shine.dispose();
    super.dispose();
  }

  String get _semantic {
    final tier = widget.tier.dbValue;
    final city = widget.city == null ? '' : ', ${widget.city}';
    final state = switch (widget.state) {
      BadgeMedalState.locked => 'locked',
      BadgeMedalState.progress => '${(widget.progress * 100).round()} percent complete',
      BadgeMedalState.earned => 'earned',
    };
    return '${widget.label}, $tier ${widget.category.dbValue} badge$city, $state';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return Semantics(
      label: _semantic,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: s,
        height: s * 1.1,
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_wave, _shine]),
          builder: (context, _) => CustomPaint(
            painter: _BadgePainter(
              rim: widget.state == BadgeMedalState.locked ? AppColors.locked : BadgeMedal.tierColor(widget.tier),
              fill: BadgeMedal.categoryColor(widget.category),
              state: widget.state,
              progress: widget.progress.clamp(0, 1),
              wavePhase: _wave.value * math.pi * 2,
              shine: _shine.isAnimating ? _shine.value : -1,
            ),
            foregroundPainter: widget.city == null || s < 56
                ? null
                : _RibbonPainter(text: widget.city!.toUpperCase(), color: widget.state == BadgeMedalState.locked ? AppColors.muted : AppColors.ink, size: s),
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: s,
                  child: Center(
                    child: Icon(
                      widget.state == BadgeMedalState.locked ? Icons.lock_rounded : BadgeMedal.categoryIcon(widget.category),
                      size: s * 0.34,
                      color: widget.state == BadgeMedalState.locked ? AppColors.muted : AppColors.onInk,
                    ),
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

Path _hexagon(Size size, double inset) {
  final cx = size.width / 2;
  final cy = size.width / 2;
  final r = size.width / 2 - inset;
  final path = Path();
  const corner = 0.18; // rounding factor
  final points = <Offset>[
    for (int i = 0; i < 6; i++) Offset(cx + r * math.cos(math.pi / 3 * i - math.pi / 2), cy + r * math.sin(math.pi / 3 * i - math.pi / 2)),
  ];
  for (int i = 0; i < 6; i++) {
    final p = points[i];
    final prev = points[(i + 5) % 6];
    final next = points[(i + 1) % 6];
    final a = Offset.lerp(p, prev, corner)!;
    final b = Offset.lerp(p, next, corner)!;
    if (i == 0) {
      path.moveTo(a.dx, a.dy);
    } else {
      path.lineTo(a.dx, a.dy);
    }
    path.quadraticBezierTo(p.dx, p.dy, b.dx, b.dy);
  }
  path.close();
  return path;
}

class _BadgePainter extends CustomPainter {
  _BadgePainter({required this.rim, required this.fill, required this.state, required this.progress, required this.wavePhase, required this.shine});

  final Color rim;
  final Color fill;
  final BadgeMedalState state;
  final double progress;
  final double wavePhase;
  final double shine;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final outline = math.max(1.5, s * 0.022).clamp(1.5, 3).toDouble();
    final outer = _hexagon(size, outline);
    final inner = _hexagon(size, s * 0.11);

    // Hard ink shadow and outline.
    final ink = Paint()..color = AppColors.ink;
    canvas.drawPath(outer.shift(Offset(0, math.min(3, s * 0.05))), ink);
    canvas.drawPath(
      outer,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = outline * 2,
    );
    // Rim with a subtle vertical gradient.
    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color.lerp(rim, Colors.white, 0.35)!, rim, Color.lerp(rim, AppColors.ink, 0.2)!],
        ).createShader(Offset.zero & Size(s, s)),
    );

    // Inner base.
    final innerBounds = inner.getBounds();
    final base = state == BadgeMedalState.earned ? fill : AppColors.locked.withValues(alpha: 0.55);
    canvas.drawPath(inner, Paint()..color = state == BadgeMedalState.locked ? AppColors.line : base);

    if (state == BadgeMedalState.progress && progress > 0) {
      canvas.save();
      canvas.clipPath(inner);
      final level = innerBounds.bottom - innerBounds.height * progress;
      final amp = s * 0.025;
      final water = Path()..moveTo(innerBounds.left, level);
      for (double x = innerBounds.left; x <= innerBounds.right + 1; x += s / 40) {
        water.lineTo(x, level + math.sin((x / s) * math.pi * 4 + wavePhase) * amp);
      }
      water
        ..lineTo(innerBounds.right, innerBounds.bottom)
        ..lineTo(innerBounds.left, innerBounds.bottom)
        ..close();
      canvas.drawPath(water, Paint()..color = fill);
      canvas.restore();
    }

    if (state == BadgeMedalState.earned) {
      // Soft top highlight.
      canvas.save();
      canvas.clipPath(inner);
      canvas.drawRect(
        Rect.fromLTWH(innerBounds.left, innerBounds.top, innerBounds.width, innerBounds.height * 0.45),
        Paint()..color = Colors.white.withValues(alpha: 0.12),
      );
      if (shine >= 0) {
        final x = innerBounds.left - s * 0.4 + (innerBounds.width + s * 0.8) * shine;
        final band = Path()
          ..moveTo(x, innerBounds.top)
          ..lineTo(x + s * 0.18, innerBounds.top)
          ..lineTo(x - s * 0.1, innerBounds.bottom)
          ..lineTo(x - s * 0.28, innerBounds.bottom)
          ..close();
        canvas.drawPath(band, Paint()..color = Colors.white.withValues(alpha: 0.45));
      }
      canvas.restore();
    }
    // Inner edge line.
    canvas.drawPath(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, s * 0.012)
        ..color = Colors.white.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _BadgePainter old) =>
      old.progress != progress || old.wavePhase != wavePhase || old.shine != shine || old.state != state || old.rim != rim || old.fill != fill;
}

class _RibbonPainter extends CustomPainter {
  _RibbonPainter({required this.text, required this.color, required this.size});

  final String text;
  final Color color;
  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final w = size * 0.78;
    final h = size * 0.2;
    final top = size * 0.84;
    final left = (size - w) / 2;
    final notch = h * 0.35;
    final path = Path()
      ..moveTo(left - notch, top)
      ..lineTo(left + w + notch, top)
      ..lineTo(left + w, top + h / 2)
      ..lineTo(left + w + notch, top + h)
      ..lineTo(left - notch, top + h)
      ..lineTo(left, top + h / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.overline.copyWith(color: AppColors.onInk, fontSize: h * 0.5, height: 1, letterSpacing: h * 0.04),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: w);
    tp.paint(canvas, Offset(left + (w - tp.width) / 2, top + (h - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter old) => old.text != text || old.color != color || old.size != size;
}
