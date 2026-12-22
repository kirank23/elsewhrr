import 'package:flutter/material.dart';

import '../core/result.dart';
import '../theme/theme.dart';
import 'app_button.dart';
import 'app_scaffold.dart';
import 'dashed_box.dart';
import 'scene_cards.dart';
import 'sticker.dart';
import 'app_icon.dart';

/// Moving picture, headline with one highlighted word, message and up to two
/// actions. [compact] is the quiet version used inside sections.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.explore_rounded,
    this.sticker,
    this.illustration,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.compact = false,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? sticker;

  /// Replaces the drawn cards when not [compact]; [icon] and [sticker] are then unused.
  final Widget? illustration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (compact)
          SceneCards.forIcon(icon, width: SceneCards.small)
        else
          illustration ?? SceneCards.forIcon(icon, sticker: sticker == null ? null : Sticker(sticker!)),
        SizedBox(height: compact ? AppSpacing.md : AppSpacing.xl),
        if (compact)
          Text(title, style: AppText.h3, textAlign: TextAlign.center)
        else
          HighlightText(title, style: AppText.h1.copyWith(fontSize: 28), textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.sm),
        Text(message, style: compact ? AppText.smallMuted : AppText.bodyMuted, textAlign: TextAlign.center),
        if (actionLabel != null && onAction != null) ...<Widget>[
          SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xl),
          AppButton(
            label: actionLabel!,
            onPressed: onAction,
            expand: false,
            variant: AppButtonVariant.sun,
            size: compact ? AppButtonSize.small : AppButtonSize.regular,
          ),
        ],
        if (secondaryLabel != null && onSecondary != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppButton(label: secondaryLabel!, onPressed: onSecondary, expand: false),
        ],
      ],
    );
    if (compact) {
      return DashedBox(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: SizedBox(width: double.infinity, child: column),
      );
    }
    return Center(
      child: SingleChildScrollView(
        // The last button must be able to scroll clear of the floating nav.
        padding: const EdgeInsets.all(AppSpacing.xxl).copyWith(bottom: FloatingNavBelow.of(context) ? AppSpacing.navClearance : null),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 380), child: column),
      ),
    );
  }
}

/// Friendly error with Retry. Never shows raw exceptions.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.error, this.onRetry, this.compact = false});

  final Object? error;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final failure = error is AppFailure ? error! as AppFailure : null;
    final offline = failure?.isOffline ?? false;
    return EmptyState(
      compact: compact,
      icon: offline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
      sticker: offline ? 'No signal' : 'Oops',
      title: offline ? "You're offline" : 'That didn’t load',
      message: offline
          ? 'Check your connection and try again. We’ll show saved info when we have it.'
          : (failure?.message ?? 'Something went wrong on our side. Please try again.'),
      actionLabel: onRetry == null ? null : 'Retry',
      onAction: onRetry,
    );
  }
}

/// Thin banner shown above content when offline.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        color: AppColors.ink,
        child: Row(
          children: <Widget>[
            const AppIcon(Icons.wifi_off_rounded, size: AppSizes.iconSm, color: AppColors.sun),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text("You're offline · showing saved info", style: AppText.small.copyWith(color: AppColors.onInk)),
            ),
          ],
        ),
      ),
    );
  }
}
