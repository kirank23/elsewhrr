import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';
import 'app_icon.dart';

/// Labelled text field with ink text, inline validation and sensible
/// keyboard defaults.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.prefixText,
    this.prefixIcon,
    this.suffix,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
    this.enabled = true,
    this.errorText,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.initialValue,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? prefixText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final bool autofocus;
  final bool enabled;
  final String? errorText;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final String? initialValue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label.isNotEmpty) ...<Widget>[Text(label, style: AppText.small.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: AppSpacing.xs)],
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          keyboardType: keyboardType,
          textInputAction: maxLines > 1 ? TextInputAction.newline : textInputAction,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          minLines: minLines,
          maxLength: maxLength,
          autofocus: autofocus,
          enabled: enabled,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppText.body.copyWith(color: AppColors.ink),
          cursorColor: AppColors.ink,
          scrollPadding: const EdgeInsets.only(bottom: 160),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helper,
            helperMaxLines: 8,
            errorText: errorText,
            errorMaxLines: 5,
            prefixText: prefixText,
            prefixStyle: AppText.body.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600),
            prefixIcon: prefixIcon == null ? null : AppIcon(prefixIcon, color: AppColors.muted),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}
