import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'scenes.dart';
import 'sticker.dart';

/// Three tilted cards with a moving Welcome-style picture on the front one.
/// They fan out when they appear. With reduced motion nothing moves.
class SceneCards extends StatelessWidget {
  const SceneCards(WelcomeScene this.scene, {super.key, this.sticker, this.width = regular}) : icon = null;

  /// The picture that suits [icon], or the icon itself bobbing over hills.
  SceneCards.forIcon(IconData this.icon, {super.key, this.sticker, this.width = regular}) : scene = sceneFor(icon);

  final WelcomeScene? scene;
  final IconData? icon;
  final Sticker? sticker;
  final double width;

  static const double regular = 144;

  /// Inside a section, next to other content.
  static const double small = 76;

  static final Map<IconData, WelcomeScene> _scenes = <IconData, WelcomeScene>{
    for (final i in const <IconData>[
      Icons.notifications_none_rounded,
      Icons.mark_email_read_outlined,
      Icons.mark_chat_read_rounded,
      Icons.chat_bubble_outline_rounded,
      Icons.forum_outlined,
      Icons.forum_rounded,
      Icons.outgoing_mail,
    ])
      i: WelcomeScene.letters,
    for (final i in const <IconData>[
      Icons.receipt_long_outlined,
      Icons.receipt_long_rounded,
      Icons.payments_outlined,
      Icons.account_balance_wallet_outlined,
      Icons.savings_outlined,
      Icons.savings_rounded,
    ])
      i: WelcomeScene.receipts,
    for (final i in const <IconData>[Icons.people_outline_rounded, Icons.groups_outlined, Icons.groups_rounded]) i: WelcomeScene.squad,
    for (final i in const <IconData>[Icons.luggage_rounded, Icons.luggage_outlined]) i: WelcomeScene.taxi,
    for (final i in const <IconData>[Icons.storefront_rounded, Icons.storefront_outlined]) i: WelcomeScene.stall,
  };

  static WelcomeScene? sceneFor(IconData icon) => _scenes[icon];

  double get _height => width * 1.1;
  double get _spread => width * 0.215;
  double get _hang => sticker == null ? 4 : 12;

  Widget _card(Color color, [Widget? child]) {
    final radius = BorderRadius.circular(width < 100 ? AppRadii.md : AppRadii.card);
    return Container(
      width: width,
      height: _height,
      decoration: BoxDecoration(color: color, borderRadius: radius, boxShadow: AppShadows.popLarge),
      // Over the picture, or its corners would cover the outline.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(width: AppSizes.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _back(double side, double open, Color color) => Transform.translate(
    offset: Offset(side * _spread * open, 0),
    child: Transform.rotate(
      angle: AppTilt.radians(side * 7 * open),
      child: Transform.scale(scale: 0.88, child: _card(color)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width + _spread * 2 + 16,
      height: _height + _hang * 2,
      child: SceneClock(
        builder: (context, clock) => TweenAnimationBuilder<double>(
          // A new tab brings a new picture, so the cards fan out again.
          key: ValueKey<Object?>(scene ?? icon),
          tween: Tween<double>(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.progress,
          curve: Curves.easeOutBack,
          child: _card(
            AppColors.surface,
            scene == null
                ? ExcludeSemantics(
                    child: RepaintBoundary(
                      child: CustomPaint(size: Size.infinite, painter: IconScenePainter(icon!, clock)),
                    ),
                  )
                : ScenePicture(scene!, clock),
          ),
          builder: (context, open, front) => Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: <Widget>[
              _back(-1, open, AppColors.sky),
              _back(1, open, AppColors.coral),
              Transform.rotate(angle: AppTilt.radians(-2 * open), child: front),
              if (sticker != null)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: width),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Transform.scale(scale: open, child: sticker),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Any icon on a marigold disc, bobbing over passing hills and clouds.
/// Drawn on the same 100 × 110 board as [ScenePainter].
class IconScenePainter extends CustomPainter {
  IconScenePainter(this.icon, this.clock) : super(repaint: clock);

  final IconData icon;
  final Animation<double> clock;

  static const List<(Color, Color, Color)> _moods = <(Color, Color, Color)>[
    (AppColors.sky, AppColors.sunLight, AppColors.catTrek),
    (AppColors.lilac, AppColors.sunLight, AppColors.violet),
    (AppColors.mintLight, AppColors.sky, AppColors.royal),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    double wave(int times, [double phase = 0]) => math.sin((t * times + phase) * math.pi * 2);
    final (top, bottom, hill) = _moods[icon.codePoint % _moods.length];
    final ink = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / 100, size.height / 110);
    const board = Rect.fromLTWH(-2, -2, 104, 114);
    canvas.drawRect(
      board,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: <Color>[top, bottom]).createShader(board),
    );
    for (final (start, y, r) in const <(double, double, double)>[(0.2, 18, 0.8), (0.75, 32, 0.6)]) {
      final x = ((t + start) % 1) * 150 - 25;
      for (final (dx, dy, c) in const <(double, double, double)>[(-8, 1, 5), (0, -2, 7.5), (9, 1, 5.5)]) {
        canvas.drawCircle(Offset(x + dx * r, y + dy * r), c * r, Paint()..color = AppColors.surface);
      }
    }
    void ground(double y, double tall, int times, Color color) {
      final p = Path()..moveTo(-6, 114);
      for (double x = -6; x <= 106; x += 2) {
        p.lineTo(x, y - tall * math.sin((x / 100 + t * times) * math.pi * 2));
      }
      p
        ..lineTo(106, 114)
        ..close();
      canvas
        ..drawPath(p, Paint()..color = color)
        ..drawPath(p, ink);
    }

    ground(84, 7, 1, Color.lerp(hill, AppColors.surface, 0.55)!);
    ground(96, 4, 2, hill);

    final at = Offset(50, 52 - 3 * wave(2));
    canvas
      ..drawOval(Rect.fromCenter(center: const Offset(50, 92), width: 34 + 4 * wave(2), height: 6), Paint()..color = AppColors.ink.withValues(alpha: 0.22))
      ..drawCircle(at + const Offset(0, 3), 25, Paint()..color = AppColors.ink)
      ..drawCircle(at, 25, Paint()..color = AppColors.sun)
      ..drawCircle(at, 25, ink);
    for (final (a, p) in const <(double, double)>[(-0.6, 0), (-2.5, 0.4), (0.5, 0.7)]) {
      final s = 2.6 * math.max(0, wave(3, p));
      final c = at + Offset(math.cos(a), math.sin(a)) * 34;
      canvas.drawPath(
        Path()..addPolygon(<Offset>[c + Offset(0, -s * 1.6), c + Offset(s * 0.5, 0), c + Offset(0, s * 1.6), c + Offset(-s * 0.5, 0)], true),
        Paint()..color = AppColors.surface,
      );
    }
    final glyph = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: 29, height: 1, color: AppColors.ink),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..translate(at.dx, at.dy)
      ..rotate(0.12 * wave(2, 0.2));
    glyph.paint(canvas, Offset(-glyph.width / 2, -glyph.height / 2));
    glyph.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(IconScenePainter old) => old.icon != icon || old.clock != clock;
}
