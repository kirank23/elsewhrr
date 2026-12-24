import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// Six boxes backed by one hidden field. Filled boxes turn marigold and tilt.
/// Supports paste and SMS autofill.
class OtpField extends StatefulWidget {
  const OtpField({super.key, required this.onCompleted, this.onChanged, this.hasError = false, this.enabled = true, this.length = 6});

  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final bool hasError;
  final bool enabled;
  final int length;

  @override
  State<OtpField> createState() => OtpFieldState();
}

class OtpFieldState extends State<OtpField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  void clear() {
    _controller.clear();
    setState(() {});
    _focus.requestFocus();
  }

  /// Submits the current code if complete, else focuses the field.
  void submit() {
    if (_controller.text.length == widget.length) {
      widget.onCompleted(_controller.text);
    } else {
      _focus.requestFocus();
    }
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    return Semantics(
      label: 'Verification code, ${widget.length} digits',
      textField: true,
      child: Stack(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < widget.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: AnimatedContainer(
                    duration: AppDurations.tap,
                    transformAlignment: Alignment.center,
                    transform: Matrix4.rotationZ(i < text.length ? AppTilt.radians(i.isEven ? -3 : 3) : 0),
                    constraints: const BoxConstraints(maxWidth: AppSizes.otpBox),
                    height: AppSizes.otpBox + 8,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < text.length ? AppColors.sun : AppColors.surface,
                      borderRadius: AppRadii.mdR,
                      border: Border.all(
                        width: AppSizes.outline,
                        color: widget.hasError
                            ? AppColors.danger
                            : i < text.length || (_focus.hasFocus && i == text.length.clamp(0, widget.length - 1))
                            ? AppColors.ink
                            : AppColors.line,
                      ),
                    ),
                    child: Text(i < text.length ? text[i] : '', style: AppText.h2),
                  ),
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                key: const Key('otp_input'),
                controller: _controller,
                focusNode: _focus,
                enabled: widget.enabled,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const <String>[AutofillHints.oneTimeCode],
                maxLength: widget.length,
                showCursor: false,
                enableInteractiveSelection: true,
                style: AppText.body,
                inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(counterText: '', border: InputBorder.none, filled: false),
                onChanged: (v) {
                  setState(() {});
                  widget.onChanged?.call(v);
                  if (v.length == widget.length) widget.onCompleted(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
