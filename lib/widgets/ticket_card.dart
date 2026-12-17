import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'dashed_box.dart';

const double _notch = 11;

/// Coupon / ticket: ink outline, dashed divider and two half-circle notches.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.main,
    required this.stub,
    this.color = AppColors.surface,
    this.axis = Axis.horizontal,
    this.stubExtent = 104,
    this.notchColor = AppColors.bg,
  });

  final Widget main;
  final Widget stub;
  final Color color;

  /// Horizontal puts the stub on the right (coupons); vertical below (tickets).
  final Axis axis;

  /// Page colour behind a vertical ticket, shown in its notches.
  final Color notchColor;

  /// Width of the stub when horizontal.
  final double stubExtent;

  @override
  Widget build(BuildContext context) {
    if (axis == Axis.vertical) return _VerticalTicket(main: main, stub: stub, color: color, notchColor: notchColor);
    return CustomPaint(
      painter: _TicketPainter(color: color, stubExtent: stubExtent),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Padding(padding: AppSpacing.cardInsets, child: main),
            ),
            SizedBox(
              width: stubExtent,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.lg),
                child: Center(child: stub),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalTicket extends StatelessWidget {
  const _VerticalTicket({required this.main, required this.stub, required this.color, required this.notchColor});

  final Widget main;
  final Widget stub;
  final Color color;
  final Color notchColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadii.cardR,
        border: Border.all(width: AppSizes.outline),
        boxShadow: AppShadows.popLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(padding: AppSpacing.cardInsets, child: main),
          SizedBox(
            height: _notch * 2,
            child: CustomPaint(
              painter: _SideNotchPainter(notchColor),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: _notch + AppSpacing.sm),
                child: Center(child: DashedLine()),
              ),
            ),
          ),
          Padding(padding: AppSpacing.cardInsets, child: stub),
        ],
      ),
    );
  }
}

class _TicketPainter extends CustomPainter {
  _TicketPainter({required this.color, required this.stubExtent});

  final Color color;
  final double stubExtent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(AppSizes.outline / 2);
    final cut = size.width - stubExtent;
    final shape = Path.combine(
      PathOperation.difference,
      Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(AppRadii.group))),
      Path()
        ..addOval(Rect.fromCircle(center: Offset(cut, rect.top), radius: _notch))
        ..addOval(Rect.fromCircle(center: Offset(cut, rect.bottom), radius: _notch)),
    );
    final stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.outline;
    canvas
      ..drawPath(shape, Paint()..color = color)
      ..drawPath(shape, stroke);
    for (double y = rect.top + _notch + 6; y < rect.bottom - _notch - 2; y += 11) {
      canvas.drawLine(Offset(cut, y), Offset(cut, (y + 6).clamp(0, rect.bottom - _notch)), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _TicketPainter old) => old.color != color || old.stubExtent != stubExtent;
}

/// Two half circles bitten out of the left and right edges.
class _SideNotchPainter extends CustomPainter {
  _SideNotchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // The card's outline sits just outside this box.
    const edge = AppSizes.outline;
    final left = Rect.fromCircle(center: Offset(-edge, size.height / 2), radius: _notch);
    final right = Rect.fromCircle(center: Offset(size.width + edge, size.height / 2), radius: _notch);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.ink
      ..strokeWidth = AppSizes.outline;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(-edge, 0, size.width + edge, size.height))
      ..drawOval(left, fill)
      ..drawOval(right, fill)
      ..drawOval(left, stroke)
      ..drawOval(right, stroke)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _SideNotchPainter old) => old.color != color;
}
