import 'package:flutter/material.dart';

import '../theme/theme.dart';

const double _notch = 9;
const double _dash = 5;
const double _gap = 5;

/// The Elsewhrr ticket: a picture (optional), the details, a tear line and a
/// stub. [loud] has the ink outline and hard shadow, for the one hero on a
/// screen; otherwise it's quiet. Grows with its content at any text size.
class TicketPanel extends StatelessWidget {
  const TicketPanel({
    super.key,
    required this.main,
    required this.stub,
    this.picture,
    this.loud = false,
    this.pressed = false,
    this.pageColor = AppColors.bg,
    this.padding = AppSpacing.lg,
  });

  final Widget? picture;
  final Widget main;
  final Widget stub;
  final bool loud;

  /// While it is held down, the shadow gives way.
  final bool pressed;

  /// Shows through the two bites at the tear.
  final Color pageColor;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final edge = BorderSide(color: loud ? AppColors.ink : AppColors.line, width: AppSizes.outline);
    final shadow = loud ? AppShadows.hard(pressed ? 2 : 4) : (pressed ? AppShadows.none : AppShadows.card);
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.groupR, border: Border.fromBorderSide(edge), boxShadow: shadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (picture case final p?)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.group - AppSizes.outline)),
              child: p,
            ),
          Padding(padding: EdgeInsets.fromLTRB(padding, AppSpacing.md, padding, AppSpacing.xs), child: main),
          SizedBox(
            height: _notch * 2,
            child: CustomPaint(painter: _TearPainter(edge, pageColor)),
          ),
          Padding(padding: EdgeInsets.fromLTRB(padding, AppSpacing.xs, padding, AppSpacing.md), child: stub),
        ],
      ),
    );
  }
}

/// A dashed line with a bite out of each side of the ticket.
class _TearPainter extends CustomPainter {
  const _TearPainter(this.edge, this.pageColor);

  final BorderSide edge;
  final Color pageColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = edge.width;
    final y = size.height / 2;
    final stroke = edge.toPaint()..style = PaintingStyle.stroke;
    canvas
      ..save()
      // The outline sits just outside this box; the bite takes it away.
      ..clipRect(Rect.fromLTRB(-w, -w, size.width + w, size.height + w));
    for (final x in <double>[-w, size.width + w]) {
      final bite = Rect.fromCircle(center: Offset(x, y), radius: _notch - w / 2);
      canvas
        ..drawOval(bite, Paint()..color = pageColor)
        ..drawOval(bite, stroke);
    }
    canvas.restore();
    for (var x = _notch + AppSpacing.xs; x < size.width - _notch - AppSpacing.xs; x += _dash + _gap) {
      canvas.drawLine(Offset(x, y), Offset(x + _dash, y), stroke);
    }
  }

  @override
  bool shouldRepaint(_TearPainter old) => old.edge != edge || old.pageColor != pageColor;
}
