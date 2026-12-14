import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Rounded search input. Use [readOnly] + [onTap] for a fake field that
/// navigates to search.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.hint = 'Search experiences, places, hosts',
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.trailing,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(boxShadow: AppShadows.card, borderRadius: AppRadii.pillR),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        autofocus: autofocus,
        onTap: onTap,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: AppText.body,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.ink, semanticLabel: 'Search'),
          suffixIcon: trailing,
          border: const OutlineInputBorder(borderRadius: AppRadii.pillR, borderSide: BorderSide.none),
          enabledBorder: const OutlineInputBorder(borderRadius: AppRadii.pillR, borderSide: BorderSide.none),
          focusedBorder: const OutlineInputBorder(
            borderRadius: AppRadii.pillR,
            borderSide: BorderSide(color: AppColors.ink, width: 1.5),
          ),
        ),
      ),
    );
  }
}
