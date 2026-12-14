import 'package:flutter/material.dart';

import '../core/result.dart';
import '../theme/theme.dart';
import 'app_button.dart';
import 'empty_illustration.dart';

/// Illustration + message + one action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.explore_rounded,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (!compact) EmptyIllustration(icon: icon),
              if (compact) Icon(icon, size: AppSizes.iconXl, color: AppColors.muted),
              const SizedBox(height: AppSpacing.lg),
              Text(title, style: AppText.h3, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(message, style: AppText.bodyMuted, textAlign: TextAlign.center),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                AppButton(label: actionLabel!, onPressed: onAction, expand: false),
              ],
            ],
          ),
        ),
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
            const Icon(Icons.wifi_off_rounded, size: AppSizes.iconSm, color: AppColors.sun),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                "You're offline · showing saved info",
                style: AppText.small.copyWith(color: AppColors.onInk),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
