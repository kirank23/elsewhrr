import 'package:flutter/material.dart';

import '../core/motion/haptics.dart';
import '../core/responsive.dart';
import '../theme/theme.dart';
import 'app_icon.dart';
import 'app_switch.dart';
import 'icon_tile.dart';

/// Label + description + switch.
class ToggleRow extends StatelessWidget {
  const ToggleRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged, this.icon, this.leading});

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null
            ? null
            : () {
                Haptics.instance.selectionClick();
                onChanged!(!value);
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              children: <Widget>[
                if (leading != null || icon != null) ...<Widget>[leading ?? IconTile(icon!), const SizedBox(width: AppSpacing.md)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: AppText.title),
                      if (subtitle != null) Text(subtitle!, style: AppText.caption),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppSwitch(value: value, onChanged: onChanged),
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
    this.selected,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;
  final Widget? trailing;
  final bool enabled;

  /// Set on single-select rows: the chosen one is marigold with an ink tick.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final color = !enabled ? AppColors.muted : (destructive ? AppColors.danger : AppColors.ink);
    // Large text puts the value under the title, so neither breaks mid-word.
    final under = AppResponsive.stacks(context);
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        enabled: enabled,
        selected: selected,
        child: Ink(
          color: (selected ?? false) ? AppColors.sun : null,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                child: Row(
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      IconTile(icon!, color: destructive ? AppColors.dangerLight : null, iconColor: color),
                      const SizedBox(width: AppSpacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          WholeText(title, style: AppText.title.copyWith(color: color)),
                          if (subtitle != null) Text(subtitle!, style: AppText.caption),
                          if (value != null && under) Text(value!, style: AppText.smallMuted.copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    if (value != null && !under) ...<Widget>[
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          value!,
                          style: AppText.smallMuted.copyWith(fontWeight: FontWeight.w700),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    ?trailing,
                    if (selected ?? false)
                      const AppIcon(Icons.check_rounded, color: AppColors.ink)
                    else if (selected == null && onTap != null && trailing == null && enabled)
                      const AppIcon(Icons.chevron_right_rounded, color: AppColors.muted, size: AppSizes.iconLg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text that wraps between words. An amount, phone number or UPI ID has no
/// space to break at, so it shrinks to fit instead of splitting in two.
class WholeText extends StatelessWidget {
  const WholeText(this.text, {super.key, required this.style, this.end = false});

  final String text;
  final TextStyle style;
  final bool end;

  @override
  Widget build(BuildContext context) => text.contains(' ')
      ? Text(text, style: style, textAlign: end ? TextAlign.end : null)
      : Align(
          alignment: end ? Alignment.centerRight : Alignment.centerLeft,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, style: style, maxLines: 1),
          ),
        );
}

/// Label on the left, value on the right (price breakdowns).
class KeyValueRow extends StatelessWidget {
  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasis = false,
    this.valueColor,
    this.hint,
    this.labelStyle,
    this.total = false,
  });

  final String label;
  final String value;
  final bool emphasis;
  final Color? valueColor;
  final String? hint;
  final TextStyle? labelStyle;

  /// The amount someone is about to pay: the largest number in the list.
  final bool total;

  @override
  Widget build(BuildContext context) {
    final ls = labelStyle ?? (emphasis ? AppText.title : AppText.bodyMuted);
    final vs =
        (total
                ? AppText.priceTotal
                : emphasis
                ? AppText.price.copyWith(fontSize: 16)
                : AppText.bodyStrong)
            .copyWith(color: valueColor);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(label, style: ls),
                  if (hint != null) Text(hint!, style: AppText.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(flex: 2, child: WholeText(value, style: vs, end: true)),
          ],
        ),
      ),
    );
  }
}

/// Section title and a white card of rows with dividers.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children, this.title});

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
            child: Semantics(header: true, child: Text(title!, style: AppText.h3)),
          ),
        Container(
          decoration: const BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.groupR, boxShadow: AppShadows.card),
          clipBehavior: Clip.antiAlias,
          // A Material so ink ripples show on the white card.
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < children.length; i++) ...<Widget>[if (i > 0) const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg), children[i]],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
