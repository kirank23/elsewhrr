import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// White card, radius 24, soft shadow. Tappable when [onTap] is set.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.cardInsets,
    this.color = AppColors.surface,
    this.border,
    this.shadow = true,
    this.semanticLabel,
    this.margin,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final BoxBorder? border;
  final bool shadow;
  final String? semanticLabel;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    Widget body = Padding(padding: padding, child: child);
    if (onTap != null) {
      body = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: AppRadii.cardR, child: body),
      );
    }
    body = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadii.cardR,
        boxShadow: shadow ? AppShadows.card : AppShadows.none,
        border: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
    if (semanticLabel != null) {
      body = Semantics(button: onTap != null, label: semanticLabel, child: body);
    }
    return body;
  }
}
