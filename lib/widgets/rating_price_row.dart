import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'price_text.dart';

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
  });

  final double rating;
  final int ratingCount;
  final int paise;
  final int? referencePaise;

  /// "4.9 (128)", where there is room.
  final bool showCount;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final strong = AppText.small.copyWith(color: onDark ? AppColors.onInk : AppColors.ink, fontWeight: FontWeight.w700);
    return Row(
      children: <Widget>[
        if (ratingCount > 0) ...<Widget>[
          const Icon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.sun),
          const SizedBox(width: AppSpacing.xxs),
          Text(rating.toStringAsFixed(1), style: strong),
          if (showCount) Text(' ($ratingCount)', style: AppText.smallMuted),
        ] else
          Text('New', style: strong),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: PriceText(paise: paise, referencePaise: referencePaise, onDark: onDark, alignEnd: true, note: onwards),
          ),
        ),
      ],
    );
  }
}
