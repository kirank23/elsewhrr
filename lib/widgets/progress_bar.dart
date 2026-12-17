import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Animated rounded progress bar with an ink outline.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.sun,
    this.background = AppColors.surface,
    this.height = AppSizes.progressHeight,
    this.semanticLabel,
  });

  /// 0..1
  final double value;
  final Color color;
  final Color background;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: background, borderRadius: AppRadii.pillR),
        foregroundDecoration: BoxDecoration(
          borderRadius: AppRadii.pillR,
          border: Border.all(width: AppSizes.outline),
        ),
        child: SizedBox.expand(
          child: Stack(
            children: <Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: reduce ? v : 0, end: v),
                duration: reduce ? Duration.zero : AppDurations.progress,
                curve: AppDurations.enter,
                builder: (context, t, _) => FractionallySizedBox(
                  widthFactor: t,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: color, borderRadius: AppRadii.pillR),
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

/// Equal segments for step-by-step flows: done = marigold, to do = white.
class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $done of $total',
      child: Row(
        children: <Widget>[
          for (int i = 0; i < total; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: AnimatedContainer(
                duration: AppDurations.state,
                height: 10,
                decoration: BoxDecoration(
                  color: i < done ? AppColors.sun : AppColors.surface,
                  borderRadius: AppRadii.pillR,
                  border: Border.all(width: AppSizes.outline),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Animated integer counter (XP, amounts).
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, this.from = 0, this.style = AppText.stat, this.format, this.duration = const Duration(milliseconds: 900)});

  final int value;
  final int from;
  final TextStyle style;
  final String Function(int v)? format;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduce ? value.toDouble() : from.toDouble(), end: value.toDouble()),
      duration: reduce ? Duration.zero : duration,
      curve: AppDurations.enter,
      builder: (context, t, _) {
        final v = t.round();
        return Text(format?.call(v) ?? '$v', style: style);
      },
    );
  }
}
