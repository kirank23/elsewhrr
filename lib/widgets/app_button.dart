import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

enum AppButtonVariant { primary, secondary, ghost, danger, sun }

enum AppButtonSize { regular, small }

/// The one button. Loading spinner, disabled state, 0.97 press scale, haptic.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.trailingIcon,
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
  }) : variant = AppButtonVariant.ghost;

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
  }) : variant = AppButtonVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final bool expand;
  final String? semanticLabel;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  (Color bg, Color fg, Border? border) _colors() {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return (AppColors.ink, AppColors.onInk, null);
      case AppButtonVariant.secondary:
        return (AppColors.surface, AppColors.ink, Border.all(color: AppColors.line));
      case AppButtonVariant.ghost:
        return (Colors.transparent, AppColors.ink, null);
      case AppButtonVariant.danger:
        return (AppColors.danger, AppColors.onInk, null);
      case AppButtonVariant.sun:
        return (AppColors.sun, AppColors.ink, null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final height = widget.size == AppButtonSize.regular ? AppSizes.buttonHeight : AppSizes.buttonHeightSmall;
    final textStyle = (widget.size == AppButtonSize.regular ? AppText.button : AppText.chip).copyWith(color: fg);
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.loading)
          SizedBox.square(
            dimension: AppSizes.iconMd,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        else ...<Widget>[
          if (widget.icon != null) ...<Widget>[
            Icon(widget.icon, size: AppSizes.iconMd, color: fg),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              widget.label,
              style: textStyle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.trailingIcon != null) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            Icon(widget.trailingIcon, size: AppSizes.iconMd, color: fg),
          ],
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTap: _enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: AnimatedScale(
          scale: _pressed && !reduceMotion ? 0.97 : 1,
          duration: AppDurations.tap,
          curve: AppDurations.enter,
          child: AnimatedOpacity(
            opacity: widget.onPressed == null ? 0.45 : 1,
            duration: AppDurations.state,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height, minWidth: AppSizes.tapTarget),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.size == AppButtonSize.regular ? AppSpacing.xl : AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadii.buttonR,
                  border: border,
                ),
                alignment: widget.expand ? Alignment.center : null,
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
    this.color,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final Color? color;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: color ?? AppColors.ink, size: AppSizes.iconLg);
    return Semantics(
      button: true,
      label: badgeCount > 0 ? '$label, $badgeCount new' : label,
      excludeSemantics: true,
      child: Material(
        color: filled ? AppColors.surface : Colors.transparent,
        shape: const CircleBorder(),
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
                      decoration: const BoxDecoration(color: AppColors.danger, borderRadius: AppRadii.pillR),
                      alignment: Alignment.center,
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: AppText.overline.copyWith(color: AppColors.onInk, letterSpacing: 0),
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
