import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// KPI tile: label, big value, optional caption and icon.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.caption, this.icon, this.color = AppColors.surface, this.onTap, this.captionColor});

  final String label;
  final String value;
  final String? caption;
  final IconData? icon;
  final Color color;
  final VoidCallback? onTap;
  final Color? captionColor;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Material(
        color: color,
        borderRadius: AppRadii.cardR,
        child: InkWell(
          borderRadius: AppRadii.cardR,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: const BoxDecoration(borderRadius: AppRadii.cardR, boxShadow: AppShadows.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      Icon(icon, size: AppSizes.iconSm, color: AppColors.muted),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Expanded(child: Text(label, style: AppText.caption, maxLines: 2)),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: AppText.stat)),
                if (caption != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(caption!, style: AppText.caption.copyWith(color: captionColor)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
