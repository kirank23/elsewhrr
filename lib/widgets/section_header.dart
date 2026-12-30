import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Section title with optional "See all".
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel = 'See all',
    this.onAction,
    this.padding = AppSpacing.pageInsets,
    this.style = AppText.h3,
  });

  final String title;
  final String? subtitle;
  final String actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: subtitle == null ? CrossAxisAlignment.center : CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(header: true, child: Text(title, style: style)),
                if (subtitle != null) ...<Widget>[const SizedBox(height: AppSpacing.xxs), Text(subtitle!, style: AppText.smallMuted)],
              ],
            ),
          ),
          if (onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel, style: AppText.link),
            ),
        ],
      ),
    );
  }
}
