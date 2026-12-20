import 'package:flutter/material.dart';

import 'haptics.dart';
import 'motion_settings.dart';
import 'motion_tokens.dart';

class PressableSticker extends StatefulWidget {
  const PressableSticker({
    super.key,
    required this.child,
    this.onPressed,
    this.shadowOffset = 4,
    this.enabled = true,
    this.semanticsLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final double shadowOffset;
  final bool enabled;
  final String? semanticsLabel;

  @override
  State<PressableSticker> createState() => _PressableStickerState();
}

class _PressableStickerState extends State<PressableSticker> {
  bool _pressed = false;

  bool get _enabled => widget.enabled && widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final still = MotionSettings.instance.reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    final down = _pressed && _enabled && !still;
    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTap: _enabled
            ? () {
                Haptics.instance.selectionClick();
                widget.onPressed!();
              }
            : null,
        child: AnimatedContainer(
          duration: still ? Duration.zero : MotionTokens.press,
          curve: MotionTokens.linear,
          transform: Matrix4.translationValues(down ? widget.shadowOffset : 0,
              down ? widget.shadowOffset : 0, 0),
          decoration: BoxDecoration(boxShadow: <BoxShadow>[
            BoxShadow(
                color: Colors.black.withValues(alpha: _enabled ? 1 : 0.5),
                offset: Offset(0, down ? 0 : widget.shadowOffset)),
          ]),
          child: widget.child,
        ),
      ),
    );
  }
}
