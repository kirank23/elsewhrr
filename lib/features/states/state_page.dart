import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Full-screen state used by maintenance, force update, not found and the
/// global error boundary: header gradient, big icon, title, message, actions.
class StatePage extends StatelessWidget {
  const StatePage({super.key, required this.icon, required this.title, required this.message, this.actions = const <Widget>[], this.footer});

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: ContentWidth(
              maxWidth: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: const BoxDecoration(color: AppColors.sunLight, shape: BoxShape.circle),
                      child: Icon(icon, size: 56, color: AppColors.ink, semanticLabel: title),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(title, style: AppText.h1, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.sm),
                  Text(message, style: AppText.bodyMuted, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.xxl),
                  for (final (i, a) in actions.indexed) ...<Widget>[if (i > 0) const SizedBox(height: AppSpacing.sm), a],
                  if (footer != null) ...<Widget>[const SizedBox(height: AppSpacing.lg), footer!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
