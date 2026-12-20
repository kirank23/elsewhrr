import 'package:flutter/material.dart';

import 'motion_settings.dart';
import 'motion_tokens.dart';

class SlapIn extends StatelessWidget {
  const SlapIn(
      {super.key,
      required this.child,
      this.restingTilt = 0,
      this.index = 0,
      this.itemId});

  final Widget child;
  final double restingTilt;
  final int index;
  final String? itemId;

  double get _tiltSign {
    if (itemId == null) return index.isEven ? 1 : -1;
    return itemId!.codeUnits.fold<int>(0, (sum, code) => sum + code).isEven
        ? 1
        : -1;
  }

  @override
  Widget build(BuildContext context) {
    final still = MotionSettings.instance.reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    if (still || index >= 6) return child;
    final delay = Duration(milliseconds: 40 * index);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MotionTokens.base + delay,
      curve: Interval(
          delay.inMilliseconds /
              (MotionTokens.base.inMilliseconds + delay.inMilliseconds),
          1,
          curve: MotionTokens.snap),
      child: child,
      builder: (context, value, child) => Opacity(
        // The snap curve overshoots 1; opacity must not.
        opacity: value.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: (restingTilt + 0.14 * _tiltSign) * (1 - value),
          child: Transform.scale(scale: 1.15 - (0.15 * value), child: child),
        ),
      ),
    );
  }
}
