import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Small panel for privacy, payment-safety and policy notes.
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key, this.icon = Icons.info_outline_rounded});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        border: Border.all(color: AppColors.line, width: AppSizes.outline),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: AppSizes.iconMd, color: AppColors.inkSoft),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(text, style: AppText.caption.copyWith(color: AppColors.inkSoft)),
          ),
        ],
      ),
    );
  }
}
