import 'package:flutter/material.dart';

import 'haptics.dart';
import 'motion_settings.dart';
import 'motion_tokens.dart';

/// Reveals a completed paper ticket with a small separation and settle.
class TicketTear extends StatefulWidget {
  const TicketTear(
      {super.key,
      required this.child,
      this.onComplete,
      this.autoPlay = true,
      this.reverse = false});

  final Widget child;
  final VoidCallback? onComplete;
  final bool autoPlay;

  /// Plays the halves joining back together, used after a stub swap.
  final bool reverse;

  @override
  State<TicketTear> createState() => _TicketTearState();
}

class _TicketTearState extends State<TicketTear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: MotionTokens.slow);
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
    final done = widget.reverse
        ? status == AnimationStatus.dismissed
        : status == AnimationStatus.completed;
    if (done && !_completed) {
      _completed = true;
      Haptics.instance.mediumImpact();
      widget.onComplete?.call();
    }
  }

  void _play() {
    if (!mounted) return;
    if (MotionSettings.instance.reduceMotion) {
      _controller.value = widget.reverse ? 0 : 1;
    } else {
      if (widget.reverse) {
        _controller.value = 1;
        _controller.reverse();
      } else {
        _controller.forward();
      }
    }
  }

  void _skip() {
    if (widget.reverse ? _controller.value > 0 : _controller.value < 1) {
      _controller.value = widget.reverse ? 0 : 1;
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
      // Only skips the animation, so screen readers have nothing to press.
      excludeFromSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final raw =
              CurvedAnimation(parent: _controller, curve: MotionTokens.settle)
                  .value;
          final t = widget.reverse ? 1 - raw : raw;
          if (still) {
            return AnimatedOpacity(
                opacity: t, duration: MotionTokens.reduced, child: child);
          }
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 6 * (1 - t)),
              child: Transform.rotate(angle: -0.035 * (1 - t), child: child),
            ),
          );
        },
      ),
    );
  }
}
