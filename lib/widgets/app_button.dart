import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/motion/haptics.dart';
import '../core/responsive.dart';
import '../theme/theme.dart';
import 'pressable.dart';
import 'app_icon.dart';

enum AppButtonVariant { primary, secondary, ghost, danger, sun, violet }

/// The one button, one size everywhere. Loading spinner, disabled state, 0.97 press scale, haptic.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.leading,
    this.trailing,
    this.loading = false,
    this.expand = true,
    this.semanticLabel,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.leading,
    this.trailing,
    this.loading = false,
    this.expand = true,
    this.semanticLabel,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = false,
    this.semanticLabel,
  }) : variant = AppButtonVariant.ghost,
       leading = null,
       trailing = null;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
    this.semanticLabel,
  }) : variant = AppButtonVariant.danger,
       leading = null,
       trailing = null;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;

  /// Drawn in place of [icon] and [trailingIcon], for animated ones.
  final Widget? leading;
  final Widget? trailing;
  final bool loading;
  final bool expand;
  final String? semanticLabel;

  (Color bg, Color fg, Color? border) _colors() => switch (variant) {
    AppButtonVariant.primary => (AppColors.ink, AppColors.onInk, null),
    AppButtonVariant.secondary => (
      AppColors.surface,
      AppColors.ink,
      AppColors.ink,
    ),
    AppButtonVariant.ghost => (Colors.transparent, AppColors.ink, null),
    AppButtonVariant.danger => (
      AppColors.surface,
      AppColors.danger,
      AppColors.danger,
    ),
    AppButtonVariant.sun => (AppColors.sun, AppColors.ink, AppColors.ink),
    AppButtonVariant.violet => (
      AppColors.violet,
      AppColors.onInk,
      AppColors.ink,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors();
    final enabled = onPressed != null && !loading;
    final pop =
        variant == AppButtonVariant.sun || variant == AppButtonVariant.violet;
    final textStyle = AppText.button.copyWith(color: fg);
    // The shadow under a raised button is extra, so its face matches the rest.
    final drop = pop ? AppResponsive.size(context, 3) : 0.0;
    final height = AppResponsive.size(context, AppSizes.buttonHeight) + drop;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (loading)
          SizedBox.square(
            dimension: AppSizes.iconMd,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        else ...<Widget>[
          if (leading case final w?) ...<Widget>[
            w,
            const SizedBox(width: AppSpacing.sm),
          ] else if (icon != null) ...<Widget>[
            AppIcon(
              icon,
              size: AppResponsive.size(context, AppSizes.iconMd),
              color: fg,
            ),
            SizedBox(width: AppResponsive.size(context, AppSpacing.sm)),
          ],
          Flexible(
            child: Text(
              label,
              style: textStyle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing case final w?) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            w,
          ] else if (trailingIcon != null) ...<Widget>[
            SizedBox(width: AppResponsive.size(context, AppSpacing.sm)),
            AppIcon(
              trailingIcon,
              size: AppResponsive.size(context, AppSizes.iconMd),
              color: fg,
            ),
          ],
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        pop: pop,
        builder: (context, pressed) => AnimatedOpacity(
          opacity: onPressed == null ? 0.45 : 1,
          duration: AppDurations.state,
          child: Padding(
            // Room to tap around buttons that are drawn smaller than a fingertip.
            padding: EdgeInsets.symmetric(vertical: math.max(0, (AppSizes.tapTarget - height) / 2)),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: height,
                minWidth: AppSizes.tapTarget,
              ),
              child: Container(
                margin: EdgeInsets.only(bottom: drop),
                padding: AppResponsive.padding(
                  context,
                  EdgeInsets.symmetric(
                    // Large text needs the width more than the air.
                    horizontal: MediaQuery.textScalerOf(context).scale(1) > 1.15 ? AppSpacing.md : AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppResponsive.radius(context, AppRadii.pillR),
                  border: border == null
                      ? null
                      : Border.all(
                          color: border,
                          width: AppResponsive.size(context, AppSizes.outline),
                        ),
                  boxShadow: pop ? AppShadows.hard(pressed ? 1.5 : 3) : null,
                ),
                alignment: expand ? Alignment.center : null,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon button with a required semantics label and ≥ 44 px tap target.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.outlined = false,
    this.color,
    this.badgeCount = 0,
    this.child,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  /// A ring around it, for plus and minus buttons on white cards.
  final bool outlined;
  final Color? color;
  final int badgeCount;

  /// Drawn in place of [icon], for animated ones.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final iconWidget =
        child ?? AppIcon(icon, color: color ?? AppColors.ink, size: 22);
    return Semantics(
      button: true,
      label: badgeCount > 0 ? '$label, $badgeCount new' : label,
      excludeSemantics: true,
      child: Material(
        color: filled
            ? AppColors.surface.withValues(alpha: 0.9)
            : Colors.transparent,
        shape: CircleBorder(
          side: outlined
              ? BorderSide(
                  color: onPressed == null ? AppColors.line : AppColors.ink,
                  width: AppSizes.outline,
                )
              : BorderSide.none,
        ),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed == null
              ? null
              : () {
                  Haptics.instance.selectionClick();
                  onPressed!();
                },
          child: SizedBox.square(
            dimension: AppSizes.tapTarget,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                iconWidget,
                if (badgeCount > 0)
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: const BoxDecoration(
                        color: AppColors.accentRed,
                        borderRadius: AppRadii.pillR,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: AppText.caption.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
