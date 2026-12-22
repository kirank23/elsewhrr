import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'price_text.dart';
import 'app_icon.dart';

/// The last line of every experience card: stars on the left, price on the
/// right.
class RatingPriceRow extends StatelessWidget {
  const RatingPriceRow({
    super.key,
    required this.rating,
    required this.ratingCount,
    required this.paise,
    this.referencePaise,
    this.showCount = false,
    this.onDark = false,
    this.compact = false,
  });

  final double rating;
  final int ratingCount;
  final int paise;
  final int? referencePaise;

  /// "4.9 (128)", where there is room.
  final bool showCount;
  final bool onDark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final strong = (compact ? AppText.caption : AppText.small).copyWith(
      color: onDark ? AppColors.onInk : AppColors.ink,
      fontWeight: FontWeight.w700,
    );
    final ratingWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (ratingCount > 0) ...<Widget>[
          const AppIcon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.sun),
          const SizedBox(width: AppSpacing.xxs),
          Text(rating.toStringAsFixed(1), style: strong),
          if (showCount) Text(' ($ratingCount)', style: compact ? AppText.caption : AppText.smallMuted),
        ] else
          Text('New', style: strong),
      ],
    );
    final priceWidget = PriceText(
      paise: paise,
      referencePaise: referencePaise,
      onDark: onDark,
      alignEnd: true,
      note: priceFrom,
      style: (compact ? AppText.small : AppText.price).copyWith(
        fontWeight: FontWeight.w800,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 240) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ratingWidget,
              const SizedBox(height: AppSpacing.xxs),
              Align(alignment: Alignment.centerRight, child: priceWidget),
            ],
          );
        }
        return Row(
          children: <Widget>[
            ratingWidget,
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Align(alignment: Alignment.centerRight, child: priceWidget)),
          ],
        );
      },
    );
  }
}
