import 'package:flutter/material.dart';

import '../core/money.dart';
import '../theme/theme.dart';

/// Shown beside prices that a guest pays.
const String inclTaxes = 'incl. taxes';

/// Price with an optional crossed-out reference price for deals. Always says
/// that taxes are included.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.paise, this.referencePaise, this.suffix, this.style = AppText.price, this.onDark = false, this.alignEnd = false});

  final int paise;
  final int? referencePaise;
  final String? suffix;
  final TextStyle style;

  /// White text, for prices on photos and ink cards.
  final bool onDark;

  /// Keeps the tax note under the right edge when it wraps.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final hasDeal = referencePaise != null && referencePaise! > paise;
    final label = hasDeal
        ? '${Money.format(paise)}, was ${Money.format(referencePaise!)}${suffix == null ? '' : ' $suffix'}'
        : '${Money.format(paise)}${suffix == null ? '' : ' $suffix'}';
    return Semantics(
      label: '$label, includes all taxes',
      excludeSemantics: true,
      child: Wrap(
        alignment: alignEnd ? WrapAlignment.end : WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs + 2,
        children: <Widget>[
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: Money.format(paise),
                  style: onDark ? style.copyWith(color: AppColors.onInk) : style,
                ),
                if (hasDeal) ...<InlineSpan>[
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: Money.format(referencePaise!),
                    style: onDark ? AppText.priceStrike.copyWith(color: AppColors.onInk, decorationColor: AppColors.onInk) : AppText.priceStrike,
                  ),
                ],
                if (suffix != null)
                  TextSpan(
                    text: ' $suffix',
                    style: onDark ? AppText.small.copyWith(color: AppColors.onInk) : AppText.smallMuted,
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(inclTaxes, style: AppText.caption.copyWith(color: onDark ? AppColors.onInk : null)),
        ],
      ),
    );
  }
}
