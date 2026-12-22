import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A see-through label on a photo: when it's next on, as in "Fri · 10 am".
/// The photo still shows through, and the ink text stays readable on it.
class PhotoTag extends StatelessWidget {
  const PhotoTag(this.text, {super.key});

  final String text;

  /// Mostly white, so it reads as a chip, but never solid.
  static const double opacity = 0.82;

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: opacity),
          borderRadius: AppRadii.pillR,
        ),
        // On a small photo with large text it shrinks, so the time is never cut.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: AppText.caption.copyWith(
                fontSize: 12,
                height: 1.2,
                color: AppColors.ink,
                fontWeight: FontWeight.w800),
            maxLines: 1,
          ),
        ),
      );
}

/// The discount, in solid green so it stands out on a photo or a white card.
class OfferTag extends StatelessWidget {
  const OfferTag(this.percentOff, {super.key});

  final int percentOff;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$percentOff% off',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: AppSpacing.xs,
          ),
          decoration: const BoxDecoration(
            color: AppColors.green,
            borderRadius: AppRadii.pillR,
          ),
          child: Text(
            '$percentOff% off',
            style: AppText.caption.copyWith(
              fontSize: 12,
              height: 1.2,
              color: AppColors.onInk,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
}
