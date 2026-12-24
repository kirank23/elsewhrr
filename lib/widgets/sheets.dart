import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'toast_space.dart';

/// Rounded (28) bottom sheet with a drag handle.
abstract final class BottomSheetX {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget Function(BuildContext context) builder,
    String? title,
    bool fullHeight = false,
    bool dismissible = true,

    /// For long lists: covers the floating nav bar too.
    bool overNav = false,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: overNav,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      backgroundColor: AppColors.surface,
      barrierColor: AppColors.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.sheetR,
        side: BorderSide(width: AppSizes.outline),
      ),
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (ctx) {
        final body = MediaQuery.removePadding(
          context: ctx,
          removeBottom: true,
          child: Builder(builder: builder),
        );
        final content = Padding(
          // Above the keyboard, or above the phone's own navigation bar.
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom + MediaQuery.paddingOf(ctx).bottom),
          child: Column(
            mainAxisSize: fullHeight ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.sm),
              const DragHandle(),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xs),
                  child: Semantics(header: true, child: Text(title, style: AppText.h2)),
                ),
              if (fullHeight) Expanded(child: body) else Flexible(child: body),
            ],
          ),
        );
        if (fullHeight) return FractionallySizedBox(heightFactor: 0.94, child: content);
        // As tall as the content, never past where a full sheet would stop.
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.94),
          child: content,
        );
      },
    );
  }
}

class DragHandle extends StatelessWidget {
  const DragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: AppSizes.dragHandleWidth,
        height: AppSizes.dragHandleHeight,
        decoration: const BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.pillR),
      ),
    );
  }
}

/// Confirm dialog with a primary (optionally destructive) action.
abstract final class ConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Not now',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: AppText.h3),
        content: Text(message, style: AppText.bodyMuted),
        actionsPadding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        actions: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton.secondary(label: cancelLabel, onPressed: () => Navigator.of(ctx).pop(false)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: confirmLabel,
                  variant: destructive ? AppButtonVariant.danger : AppButtonVariant.primary,
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

enum ToastKind { info, success, error }

/// Floating snackbar toast.
abstract final class Toast {
  static void show(BuildContext context, String message, {ToastKind kind = ToastKind.info, String? actionLabel, VoidCallback? onAction}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    if (kind == ToastKind.error) {
      HapticFeedback.heavyImpact();
    } else if (kind == ToastKind.success) {
      HapticFeedback.mediumImpact();
    }
    final icon = switch (kind) {
      ToastKind.info => Icons.info_outline_rounded,
      ToastKind.success => Icons.check_circle_rounded,
      ToastKind.error => Icons.error_outline_rounded,
    };
    final iconColor = switch (kind) {
      ToastKind.info => AppColors.sky,
      ToastKind.success => AppColors.sun,
      ToastKind.error => AppColors.coral,
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: AppDurations.toast,
          // The scaffold already places it above its own bottom bar.
          margin: EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm + ToastSpace.needed),
          content: Semantics(
            liveRegion: true,
            child: Row(
              children: <Widget>[
                AppIcon(icon, color: iconColor, size: AppSizes.iconMd),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(message, style: AppText.small.copyWith(color: AppColors.onInk)),
                ),
              ],
            ),
          ),
          action: actionLabel == null || onAction == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction, textColor: AppColors.sun),
        ),
      );
  }
}
