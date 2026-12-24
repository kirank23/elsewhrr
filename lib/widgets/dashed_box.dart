import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'app_icon.dart';

/// Rounded box with a dashed ink outline, for "add" actions and empty slots.
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.child,
    this.radius = AppRadii.group,
    this.color,
    this.padding = AppSpacing.cardInsets,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final double radius;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: CustomPaint(
        foregroundPainter: _DashedPainter(radius),
        child: Material(
          color: color ?? AppColors.surface.withValues(alpha: 0.6),
          borderRadius: r,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashed "add something" row.
class DashedAddButton extends StatelessWidget {
  const DashedAddButton({super.key, required this.label, required this.onTap, this.icon = Icons.add_rounded});

  final String label;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DashedBox(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          AppIcon(icon, size: AppSizes.iconMd),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(label, style: AppText.button, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

/// Horizontal or vertical dashed ink line.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, this.axis = Axis.horizontal});

  final Axis axis;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: axis == Axis.horizontal ? const Size(double.infinity, AppSizes.outline) : const Size(AppSizes.outline, double.infinity),
      painter: _DashedLinePainter(axis),
    );
  }
}

const double _dash = 6;
const double _gap = 5;

Paint _stroke() => Paint()
  ..color = AppColors.ink
  ..style = PaintingStyle.stroke
  ..strokeWidth = AppSizes.outline;

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(AppSizes.outline / 2);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += _dash + _gap) {
        canvas.drawPath(m.extractPath(d, (d + _dash).clamp(0, m.length)), _stroke());
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter old) => old.radius != radius;
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter(this.axis);

  final Axis axis;

  @override
  void paint(Canvas canvas, Size size) {
    final horizontal = axis == Axis.horizontal;
    final length = horizontal ? size.width : size.height;
    final cross = (horizontal ? size.height : size.width) / 2;
    for (double d = 0; d < length; d += _dash + _gap) {
      final end = (d + _dash).clamp(0, length).toDouble();
      canvas.drawLine(horizontal ? Offset(d, cross) : Offset(cross, d), horizontal ? Offset(end, cross) : Offset(cross, end), _stroke());
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter old) => old.axis != axis;
}
