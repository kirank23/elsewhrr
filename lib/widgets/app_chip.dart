import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// Pill chip. Sun yellow when selected, white with border otherwise.
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, this.selected = false, this.onTap, this.icon, this.trailing, this.dense = false});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Widget? trailing;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: dense ? 32 : AppSizes.tapTarget),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: AppDurations.state,
              curve: AppDurations.enter,
              padding: EdgeInsets.symmetric(horizontal: dense ? AppSpacing.md : AppSpacing.lg, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: selected ? AppColors.sun : AppColors.surface,
                borderRadius: AppRadii.pillR,
                border: Border.all(color: selected ? AppColors.sun : AppColors.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[Icon(icon, size: AppSizes.iconSm, color: AppColors.ink), const SizedBox(width: AppSpacing.xs + 2)],
                  Flexible(
                    child: Text(label, style: AppText.chip, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (trailing != null) ...<Widget>[const SizedBox(width: AppSpacing.xs), trailing!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small non-interactive status pill (e.g. "In review", "30% off").
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.color = AppColors.sunLight, this.textColor = AppColors.ink, this.icon});

  final String label;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: color, borderRadius: AppRadii.pillR),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[Icon(icon, size: 14, color: textColor), const SizedBox(width: AppSpacing.xs)],
          Flexible(
            child: Text(
              label,
              style: AppText.caption.copyWith(color: textColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal scrolling chip row.
class ChipRow extends StatelessWidget {
  const ChipRow({super.key, required this.children, this.padding = AppSpacing.pageInsets});

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[if (i > 0) const SizedBox(width: AppSpacing.sm), children[i]],
        ],
      ),
    );
  }
}

/// Small sun-coloured count bubble (unread messages, requests).
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count new',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 22),
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2),
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: AppColors.sun, borderRadius: AppRadii.pillR),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 11),
        ),
      ),
    );
  }
}
