import 'package:flutter/material.dart';

import 'motion_settings.dart';
import 'motion_tokens.dart';

class RollingNumber extends StatelessWidget {
  const RollingNumber(
      {super.key,
      required this.value,
      this.style,
      this.textAlign = TextAlign.start});

  final int value;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final still = MotionSettings.instance.reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: still ? const Duration(milliseconds: 120) : MotionTokens.base,
      switchInCurve: MotionTokens.snap,
      switchOutCurve: MotionTokens.linear,
      transitionBuilder: (child, animation) => ClipRect(
        child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(animation),
            child: child),
      ),
      child: Text('$value',
          key: ValueKey(value),
          style: style?.copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()]),
          textAlign: textAlign),
    );
  }
}
