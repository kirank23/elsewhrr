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
    if (onTap != null) body = InkWell(onTap: onTap, borderRadius: AppRadii.cardR, child: body);
    // The colour is painted by a Material so ListTiles and ink inside work.
    body = Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardR,
        side: border is Border ? (border! as Border).top : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
    body = Container(
      margin: margin,
      decoration: BoxDecoration(borderRadius: AppRadii.cardR, boxShadow: shadow ? AppShadows.card : AppShadows.none),
      child: body,
    );
    if (semanticLabel != null) {
      body = Semantics(button: onTap != null, label: semanticLabel, child: body);
    }
    return body;
  }
}
