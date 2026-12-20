import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';
import 'pressable.dart';

enum AppButtonVariant { primary, secondary, ghost, danger, dangerSolid, sun, violet }

enum AppButtonSize { regular, small }

/// The one button. Loading spinner, disabled state, 0.97 press scale, haptic.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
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
    this.size = AppButtonSize.regular,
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
    this.size = AppButtonSize.regular,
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
    this.size = AppButtonSize.regular,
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
  final AppButtonSize size;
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
    AppButtonVariant.secondary => (AppColors.surface, AppColors.ink, AppColors.ink),
    AppButtonVariant.ghost => (Colors.transparent, AppColors.ink, null),
    AppButtonVariant.danger => (AppColors.surface, AppColors.danger, AppColors.danger),
    AppButtonVariant.dangerSolid => (AppColors.danger, AppColors.onInk, null),
    AppButtonVariant.sun => (AppColors.sun, AppColors.ink, AppColors.ink),
    AppButtonVariant.violet => (AppColors.violet, AppColors.onInk, AppColors.ink),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors();
    final enabled = onPressed != null && !loading;
    final pop = variant == AppButtonVariant.sun || variant == AppButtonVariant.violet;
    final regular = size == AppButtonSize.regular;
    final textStyle = (regular ? AppText.button : AppText.chip.copyWith(fontWeight: FontWeight.w700)).copyWith(color: fg);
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
          if (leading case final w?) ...<Widget>[w, const SizedBox(width: AppSpacing.sm)] else if (icon != null) ...<Widget>[
            Icon(icon, size: AppSizes.iconMd, color: fg),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(label, style: textStyle, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          if (trailing case final w?) ...<Widget>[const SizedBox(width: AppSpacing.sm), w] else if (trailingIcon != null) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            Icon(trailingIcon, size: AppSizes.iconMd, color: fg),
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
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: regular ? AppSizes.buttonHeight : AppSizes.buttonHeightSmall, minWidth: AppSizes.tapTarget),
            child: Container(
              margin: pop ? const EdgeInsets.only(bottom: 3) : null,
              padding: EdgeInsets.symmetric(
                horizontal: regular ? AppSpacing.xl : (MediaQuery.textScalerOf(context).scale(1) > 1.15 ? AppSpacing.md : AppSpacing.lg),
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: AppRadii.pillR,
                border: border == null ? null : Border.all(color: border, width: AppSizes.outline),
                boxShadow: pop ? AppShadows.hard(pressed ? 1.5 : 3) : null,
              ),
              alignment: expand ? Alignment.center : null,
              child: content,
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
    final iconWidget = child ?? Icon(icon, color: color ?? AppColors.ink, size: 22);
    return Semantics(
      button: true,
      label: badgeCount > 0 ? '$label, $badgeCount new' : label,
      excludeSemantics: true,
      child: Material(
        color: filled ? AppColors.surface.withValues(alpha: 0.9) : Colors.transparent,
        shape: CircleBorder(
          side: outlined ? BorderSide(color: onPressed == null ? AppColors.line : AppColors.ink, width: AppSizes.outline) : BorderSide.none,
        ),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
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
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: const BoxDecoration(color: AppColors.coral, borderRadius: AppRadii.pillR),
                      alignment: Alignment.center,
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 11),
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
