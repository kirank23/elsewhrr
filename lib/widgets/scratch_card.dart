import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// A foil cover that rubs off with a finger. Once enough is gone the rest
/// fades, and [onRevealed] is called once. Screen readers get one button.
class ScratchCard extends StatefulWidget {
  const ScratchCard({super.key, required this.child, required this.revealed, required this.onRevealed});

  final Widget child;

  /// Turning this on lifts the foil, for a "Show it" button.
  final bool revealed;
  final VoidCallback onRevealed;

  /// Rubbing the middle is enough.
  static const double enough = 0.4;

  @override
  State<ScratchCard> createState() => _ScratchCardState();
}

class _ScratchCardState extends State<ScratchCard> {
  static const int _columns = 14;
  static const int _rows = 8;

  final List<List<Offset>> _lines = <List<Offset>>[];
  final Set<int> _cells = <int>{};
  final ValueNotifier<int> _changes = ValueNotifier<int>(0);

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  void _rub(Offset at, Size size, {bool start = false}) {
    if (widget.revealed) return;
    if (start || _lines.isEmpty) {
      _lines.add(<Offset>[at]);
    } else {
      _lines.last.add(at);
    }
    final from = _lines.last.length < 2 ? at : _lines.last[_lines.last.length - 2];
    final w = size.width / _columns, h = size.height / _rows;
    // A quick swipe sends few points, so fill in between them.
    final steps = ((at - from).distance / 8).ceil().clamp(1, 60);
    for (var i = 0; i <= steps; i++) {
      final p = Offset.lerp(from, at, i / steps)!;
      for (var c = 0; c < _columns; c++) {
        for (var r = 0; r < _rows; r++) {
          if ((Offset((c + 0.5) * w, (r + 0.5) * h) - p).distance <= _FoilPainter.width / 2) _cells.add(r * _columns + c);
        }
      }
    }
    _changes.value++;
    if (_cells.length >= _columns * _rows * ScratchCard.enough) {
      HapticFeedback.mediumImpact();
      widget.onRevealed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: AppRadii.cardR,
      child: Stack(
        children: <Widget>[
          ExcludeSemantics(excluding: !widget.revealed, child: widget.child),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: widget.revealed,
              child: AnimatedOpacity(
                opacity: widget.revealed ? 0 : 1,
                duration: still ? Duration.zero : AppDurations.page,
                child: ExcludeSemantics(
                  excluding: widget.revealed,
                  child: Semantics(
                    button: true,
                    label: 'Scratch card. Tap to see your coupon.',
                    onTap: widget.onRevealed,
                    child: LayoutBuilder(
                      builder: (context, box) => RawGestureDetector(
                        // Takes the finger at once, or the sheet would follow it down.
                        gestures: <Type, GestureRecognizerFactory>{
                          EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(EagerGestureRecognizer.new, (_) {}),
                        },
                        child: Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: (e) => _rub(e.localPosition, box.biggest, start: true),
                          onPointerMove: (e) => _rub(e.localPosition, box.biggest),
                          child: CustomPaint(painter: _FoilPainter(_lines, _changes, MediaQuery.textScalerOf(context)), size: Size.infinite),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoilPainter extends CustomPainter {
  _FoilPainter(this.lines, ValueListenable<int> changes, this.textScaler) : super(repaint: changes);

  final List<List<Offset>> lines;
  final TextScaler textScaler;

  /// About a fingertip.
  static const double width = 44;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas
      ..saveLayer(all, Paint())
      ..drawRect(all, Paint()..color = AppColors.sun);
    final stripe = Paint()
      ..color = AppColors.sunGlow
      ..strokeWidth = 12;
    for (var x = -size.height; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), stripe);
    }
    final text = TextPainter(
      text: const TextSpan(text: 'Scratch here', style: AppText.h2),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: size.width - 64);
    final plate = Rect.fromCenter(center: all.center, width: text.width + 36, height: text.height + 18);
    final shape = RRect.fromRectAndRadius(plate, const Radius.circular(14));
    canvas
      ..drawRRect(shape, Paint()..color = AppColors.surface)
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.outline
          ..color = AppColors.ink,
      );
    text.paint(canvas, all.center - Offset(text.width / 2, text.height / 2));
    final rub = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final l in lines) {
      final path = Path()..moveTo(l.first.dx, l.first.dy);
      if (l.length == 1) path.lineTo(l.first.dx + 0.1, l.first.dy);
      for (final p in l.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, rub);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FoilPainter old) => old.lines != lines || old.textScaler != textScaler;
}
