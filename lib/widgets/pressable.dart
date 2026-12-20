import 'package:flutter/material.dart';

import '../core/motion/haptics.dart';
import '../theme/theme.dart';

/// Tap behaviour shared by buttons, chips and pop cards: 0.97 press scale and
/// a haptic. Pop elements also sink 2 px (halve their shadow in [builder]).
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.builder, required this.onTap, this.pop = false, this.scale = true});

  final Widget Function(BuildContext context, bool pressed) builder;
  final VoidCallback? onTap;
  final bool pop;
  final bool scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final pressed = _down && enabled && !MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapCancel: enabled ? () => _set(false) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTap: enabled
          ? () {
              Haptics.instance.selectionClick();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: pressed && widget.scale ? 0.97 : 1,
        duration: AppDurations.tap,
        curve: AppDurations.enter,
        child: Transform.translate(offset: Offset(0, pressed && widget.pop ? 2 : 0), child: widget.builder(context, pressed)),
      ),
    );
  }
}
