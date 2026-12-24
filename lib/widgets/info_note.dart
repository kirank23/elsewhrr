import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'app_icon.dart';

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
        borderRadius: AppRadii.panelR,
        border: Border.all(color: AppColors.line, width: AppSizes.outline),
      ),
      child: Row(
        children: <Widget>[
          AppIcon(icon, size: AppSizes.iconMd, color: AppColors.inkSoft),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(text, style: AppText.caption.copyWith(color: AppColors.inkSoft)),
          ),
        ],
      ),
    );
  }
}
