import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Full-screen state used by maintenance, force update, not found and the
/// global error boundary: header gradient, big icon, title, message, actions.
class StatePage extends StatelessWidget {
  const StatePage({super.key, required this.icon, required this.title, required this.message, this.actions = const <Widget>[], this.footer, this.sticker});

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;
  final Widget? footer;
  final String? sticker;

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
                    child: EmptyIllustration(icon: icon, sticker: sticker),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  HighlightText(title, textAlign: TextAlign.center),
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
