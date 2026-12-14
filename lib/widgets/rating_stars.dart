import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// Read-only stars (supports halves) or an input when [onChanged] is set.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = AppSizes.iconSm, this.onChanged, this.count});

  final double rating;
  final double size;
  final ValueChanged<int>? onChanged;

  /// Optional review count shown after the stars.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final interactive = onChanged != null;
    final stars = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 1; i <= 5; i++)
          _star(i, interactive),
        if (count != null) ...<Widget>[
          const SizedBox(width: AppSpacing.xs),
          Text('${rating.toStringAsFixed(1)} ($count)', style: AppText.caption.copyWith(color: AppColors.ink)),
        ],
      ],
    );
    if (interactive) return stars;
    return Semantics(
      label: 'Rated ${rating.toStringAsFixed(1)} out of 5${count == null ? '' : ' from $count reviews'}',
      excludeSemantics: true,
      child: stars,
    );
  }

  Widget _star(int i, bool interactive) {
    final IconData icon;
    if (rating >= i) {
      icon = Icons.star_rounded;
    } else if (rating >= i - 0.5) {
      icon = Icons.star_half_rounded;
    } else {
      icon = Icons.star_outline_rounded;
    }
    final color = rating >= i - 0.5 ? AppColors.gold : AppColors.locked;
    final iconWidget = Icon(icon, size: size, color: color);
    if (!interactive) return iconWidget;
    return Semantics(
      button: true,
      selected: rating.round() == i,
      label: '$i star${i == 1 ? '' : 's'}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged!(i);
        },
        radius: size,
        child: Padding(padding: const EdgeInsets.all(AppSpacing.xs), child: iconWidget),
      ),
    );
  }
}
