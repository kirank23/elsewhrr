import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Animated rounded progress bar.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.sun,
    this.background = AppColors.line,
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
      child: ClipRRect(
        borderRadius: AppRadii.pillR,
        child: SizedBox(
          height: height,
          child: Stack(
            children: <Widget>[
              Positioned.fill(child: ColoredBox(color: background)),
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
