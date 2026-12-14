import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// Label + description + switch.
class ToggleRow extends StatelessWidget {
  const ToggleRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged, this.icon});

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged!(!value);
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, color: AppColors.ink, size: AppSizes.iconMd),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: AppText.bodyStrong),
                      if (subtitle != null) Text(subtitle!, style: AppText.smallMuted),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon + label (+ value) + chevron. Navigates on tap.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.value,
    this.onTap,
    this.destructive = false,
    this.trailing,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final color = !enabled ? AppColors.muted : (destructive ? AppColors.danger : AppColors.ink);
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        enabled: enabled,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: destructive ? AppColors.dangerLight : AppColors.background,
                        borderRadius: AppRadii.smR,
                      ),
                      child: Icon(icon, color: color, size: AppSizes.iconMd),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: AppText.bodyStrong.copyWith(color: color)),
                        if (subtitle != null) Text(subtitle!, style: AppText.smallMuted),
                      ],
                    ),
                  ),
                  if (value != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(value!, style: AppText.smallMuted, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  ?trailing,
                  if (onTap != null && trailing == null && enabled)
                    const Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: AppSizes.iconLg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Label on the left, value on the right (price breakdowns).
class KeyValueRow extends StatelessWidget {
  const KeyValueRow({super.key, required this.label, required this.value, this.emphasis = false, this.valueColor, this.hint, this.labelStyle});

  final String label;
  final String value;
  final bool emphasis;
  final Color? valueColor;
  final String? hint;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final ls = labelStyle ?? (emphasis ? AppText.title : AppText.bodyMuted);
    final vs = (emphasis ? AppText.price.copyWith(fontSize: 17) : AppText.bodyStrong).copyWith(color: valueColor);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(label, style: ls),
                  if (hint != null) Text(hint!, style: AppText.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(value, style: vs, textAlign: TextAlign.end),
          ],
        ),
      ),
    );
  }
}

/// Group of rows in a white card with dividers.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children, this.title});

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.lg, AppSpacing.xs, AppSpacing.sm),
            child: Semantics(header: true, child: Text(title!.toUpperCase(), style: AppText.overline)),
          ),
        Container(
          decoration: const BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.cardR, boxShadow: AppShadows.card),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < children.length; i++) ...<Widget>[
                if (i > 0) const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
