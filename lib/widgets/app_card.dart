import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../theme/theme.dart';
import 'pressable.dart';

/// White card, radius 24. Quiet cards have a soft shadow; [pop] cards have an
/// ink outline and a hard shadow. Tappable when [onTap] is set.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.cardInsets,
    this.color = AppColors.surface,
    this.border,
    this.shadow = true,
    this.pop = false,
    this.semanticLabel,
    this.margin,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final BoxBorder? border;

  /// Soft shadow on quiet cards. Ignored when [pop] is set.
  final bool shadow;
  final bool pop;
  final String? semanticLabel;
  final EdgeInsetsGeometry? margin;

  Widget _surface(
    BuildContext context,
    Widget body, {
    required List<BoxShadow> shadows,
    required BorderSide side,
  }) {
    // The colour is painted by a Material so ListTiles and ink inside work.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppResponsive.radius(context, AppRadii.cardR),
        boxShadow: shadows,
      ),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: AppResponsive.radius(context, AppRadii.cardR),
          side: side,
        ),
        clipBehavior: Clip.antiAlias,
        child: body,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: AppResponsive.padding(context, padding),
      child: child,
    );
    final Widget body;
    if (pop) {
      const side = BorderSide(width: AppSizes.outline);
      final card = onTap == null
          ? _surface(context, content, shadows: AppShadows.popLarge, side: side)
          : Pressable(
              onTap: onTap,
              pop: true,
              builder: (context, pressed) => _surface(
                context,
                content,
                shadows: AppShadows.hard(pressed ? 2 : 4),
                side: side,
              ),
            );
      body = Padding(padding: const EdgeInsets.only(bottom: 4), child: card);
    } else {
      body = _surface(
        context,
        onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: AppResponsive.radius(context, AppRadii.cardR),
                child: content,
              ),
        shadows: shadow ? AppShadows.card : AppShadows.none,
        side: border is Border ? (border! as Border).top : BorderSide.none,
      );
    }
    final placed = margin == null
        ? body
        : Padding(padding: margin!, child: body);
    if (semanticLabel == null && !(pop && onTap != null)) return placed;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: placed,
    );
  }
}
