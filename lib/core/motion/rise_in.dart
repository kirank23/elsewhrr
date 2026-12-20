import 'package:flutter/material.dart';

import 'motion_settings.dart';
import 'motion_tokens.dart';

class RiseIn extends StatelessWidget {
  const RiseIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    final still = MotionSettings.instance.reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    if (still || index >= 6) return child;
    final delay = Duration(milliseconds: 30 * index);
    final total = MotionTokens.quick + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(delay.inMilliseconds / total.inMilliseconds, 1,
          curve: MotionTokens.settle),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)), child: child),
      ),
    );
  }
}
