import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// Replaces Flutter's red error box (ErrorWidget.builder): a widget that
/// failed to build shows a calm placeholder instead of an exception.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Icon(Icons.error_outline_rounded, color: AppColors.muted, semanticLabel: 'This part didn’t load'),
        ),
      ),
    );
  }
}
