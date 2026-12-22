import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'pressable.dart';
import 'app_icon.dart';

/// Pill chip. Selected: marigold with an ink outline and hard shadow.
/// Otherwise white with a quiet outline.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.trailing,
    this.dense = false,
  });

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
      child: Pressable(
        onTap: onTap,
        pop: selected,
        builder: (context, pressed) => ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: dense && onTap == null ? 32 : AppSizes.tapTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: AppDurations.tap,
              constraints: BoxConstraints(
                minHeight: dense ? 32 : AppSizes.chipHeight,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: dense ? 10 : 14,
                vertical: dense ? AppSpacing.xs : AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: selected ? AppColors.sun : AppColors.surface,
                borderRadius: AppRadii.pillR,
                border: Border.all(
                  color: selected ? AppColors.ink : AppColors.line,
                  width: AppSizes.outline,
                ),
                boxShadow: selected
                    ? AppShadows.hard(pressed ? 1.5 : 3)
                    : AppShadows.none,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    AppIcon(icon, size: AppSizes.iconSm, color: AppColors.ink),
                    const SizedBox(width: AppSpacing.xs + 2),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: AppText.chip.copyWith(
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (trailing != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.xs),
                    trailing!,
                  ],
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
  const StatusPill({
    super.key,
    required this.label,
    this.color = AppColors.sunLight,
    this.textColor,
    this.icon,
    this.compact = false,
  });

  final String label;
  final Color color;

  /// Defaults to the readable colour for [color].
  final Color? textColor;
  final IconData? icon;
  final bool compact;

  StatusPill copyWith({bool? compact}) => StatusPill(
    label: label,
    color: color,
    textColor: textColor,
    icon: icon,
    compact: compact ?? this.compact,
  );

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? AppColors.onTag(color);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.sm + 2,
        vertical: compact ? 2 : AppSpacing.xs,
      ),
      decoration: BoxDecoration(color: color, borderRadius: AppRadii.pillR),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            AppIcon(icon, size: compact ? 12 : 14, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: AppText.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 11 : null,
              ),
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
  const ChipRow({
    super.key,
    required this.children,
    this.padding = AppSpacing.pageInsets,
    this.controller,
  });

  final List<Widget> children;
  final ScrollController? controller;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: SingleChildScrollView(
        controller: controller,
        scrollDirection: Axis.horizontal,
        padding: padding.add(const EdgeInsets.only(bottom: AppSpacing.xs)),
        clipBehavior: Clip.none,
        child: Row(
          children: <Widget>[
            for (int i = 0; i < children.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// A row of filters with the selected ones first. Turning one on brings the row
/// back to the start, so it can be seen and taken off again.
class FilterChipRow extends StatefulWidget {
  const FilterChipRow({super.key, required this.chips});

  /// In their usual order, which each group keeps.
  final List<AppChip> chips;

  @override
  State<FilterChipRow> createState() => _FilterChipRowState();
}

class _FilterChipRowState extends State<FilterChipRow> {
  final ScrollController _scroll = ScrollController();

  @override
  void didUpdateWidget(FilterChipRow old) {
    super.didUpdateWidget(old);
    final before = <Key?>{
      for (final c in old.chips)
        if (c.selected) c.key,
    };
    if (widget.chips.every((c) => !c.selected || before.contains(c.key)))
      return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) return _scroll.jumpTo(0);
      unawaited(
        _scroll.animateTo(
          0,
          duration: AppDurations.page,
          curve: AppDurations.enter,
        ),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ChipRow(
    controller: _scroll,
    children: <Widget>[
      ...widget.chips.where((c) => c.selected),
      ...widget.chips.where((c) => !c.selected),
    ],
  );
}

/// Small coral count bubble (unread messages, requests).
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
        decoration: const BoxDecoration(
          color: AppColors.coral,
          borderRadius: AppRadii.pillR,
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: AppText.caption.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
