import 'package:flutter/material.dart';

import '../core/money.dart';
import '../theme/theme.dart';

/// On cards: other dates can cost more.
const String priceFrom = 'from';

/// Price with an optional crossed-out reference price for deals. Tax is left to
/// the invoice.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.paise,
    this.referencePaise,
    this.suffix,
    this.style = AppText.price,
    this.onDark = false,
    this.alignEnd = false,
    this.note,
  });

  final int paise;
  final int? referencePaise;
  final String? suffix;
  final TextStyle style;

  /// White text, for prices on photos and ink cards.
  final bool onDark;

  /// Small text after the price.
  final String? note;

  /// Aligns the single-line price group to the right.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final hasDeal = referencePaise != null && referencePaise! > paise;
    final label = hasDeal
        ? '${note == priceFrom ? 'From ' : ''}${Money.format(paise)}, was ${Money.format(referencePaise!)}${suffix == null ? '' : ' $suffix'}'
        : '${note == priceFrom ? 'From ' : ''}${Money.format(paise)}${suffix == null ? '' : ' $suffix'}';
    return Semantics(
      label: note == null ? label : '$label $note',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            if (note == priceFrom)
              TextSpan(
                text: 'From ',
                style: onDark ? AppText.caption.copyWith(color: AppColors.onInk) : AppText.caption,
              ),
            TextSpan(
              text: Money.format(paise),
              style: onDark ? style.copyWith(color: AppColors.onInk) : style,
            ),
            if (hasDeal) ...<InlineSpan>[
              const TextSpan(text: ' '),
              TextSpan(
                text: Money.format(referencePaise!),
                style: onDark
                    ? AppText.priceStrike.copyWith(
                        color: AppColors.onInk,
                        decorationColor: AppColors.onInk)
                    : AppText.priceStrike,
              ),
            ],
            if (suffix != null)
              TextSpan(
                text: ' $suffix',
                style: onDark
                    ? AppText.small.copyWith(color: AppColors.onInk)
                    : AppText.smallMuted,
              ),
            if (note case final n? when n != priceFrom)
              TextSpan(
                text: ' $n',
                style: onDark
                    ? AppText.caption.copyWith(color: AppColors.onInk)
                    : AppText.caption,
              ),
          ],
        ),
        textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      ),
    );
  }
}
