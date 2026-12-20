import 'package:flutter/material.dart';

import 'haptics.dart';
import 'motion_settings.dart';
import 'motion_tokens.dart';

enum StampKind { bronze, silver, gold }

/// Drops a stamp into place. Tapping skips to the settled state.
class StampDrop extends StatefulWidget {
  const StampDrop(
      {super.key,
      required this.child,
      this.kind = StampKind.bronze,
      this.onComplete,
      this.autoPlay = true});

  final Widget child;
  final StampKind kind;
  final VoidCallback? onComplete;
  final bool autoPlay;

  @override
  State<StampDrop> createState() => _StampDropState();
}

class _StampDropState extends State<StampDrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: MotionTokens.base);
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_status);
    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  void _status(AnimationStatus status) {
    if (status != AnimationStatus.completed || _completed) return;
    _completed = true;
    switch (widget.kind) {
      case StampKind.bronze:
      case StampKind.silver:
        Haptics.instance.mediumImpact();
      case StampKind.gold:
        Haptics.instance.goldStamp();
    }

    widget.onComplete?.call();
  }

  void _play() {
    if (!mounted) return;
    if (MotionSettings.instance.reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  void _skip() {
    if (_controller.value < 1) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_status)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MotionSettings.instance.reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skip,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final t =
              CurvedAnimation(parent: _controller, curve: MotionTokens.snap)
                  .value;
          // The snap curve overshoots 1; opacity must not.
          final opacity = t.clamp(0.0, 1.0);
          if (still) {
            return AnimatedOpacity(
                opacity: opacity, duration: MotionTokens.reduced, child: child);
          }
          return Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: -0.35 * (1 - t),
              child: Transform.scale(scale: 1.6 - 0.6 * t, child: child),
            ),
          );
        },
      ),
    );
  }
}
