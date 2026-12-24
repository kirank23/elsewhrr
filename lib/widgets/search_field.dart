import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'app_icon.dart';

/// Pop-style search input: ink outline and hard shadow. Use [readOnly] + [onTap] for a fake field that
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
      margin: const EdgeInsets.only(bottom: 3),
      decoration: const BoxDecoration(boxShadow: AppShadows.pop, borderRadius: AppRadii.pillR),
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
          prefixIcon: const AppIcon(Icons.search_rounded, color: AppColors.ink, semanticLabel: 'Search'),
          suffixIcon: trailing,
          border: const OutlineInputBorder(
            borderRadius: AppRadii.pillR,
            borderSide: BorderSide(width: AppSizes.outline),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: AppRadii.pillR,
            borderSide: BorderSide(width: AppSizes.outline),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: AppRadii.pillR,
            borderSide: BorderSide(width: AppSizes.outline),
          ),
        ),
      ),
    );
  }
}
