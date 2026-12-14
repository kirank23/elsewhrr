import 'package:flutter/material.dart';

import '../core/money.dart';
import '../theme/theme.dart';

/// Price with an optional crossed-out reference price for deals.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.paise,
    this.referencePaise,
    this.suffix,
    this.style = AppText.price,
  });

  final int paise;
  final int? referencePaise;
  final String? suffix;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final hasDeal = referencePaise != null && referencePaise! > paise;
    final label = hasDeal
        ? '${Money.format(paise)}, was ${Money.format(referencePaise!)}${suffix == null ? '' : ' $suffix'}'
        : '${Money.format(paise)}${suffix == null ? '' : ' $suffix'}';
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(text: Money.format(paise), style: style),
            if (hasDeal) ...<InlineSpan>[
              const TextSpan(text: ' '),
              TextSpan(text: Money.format(referencePaise!), style: AppText.priceStrike),
            ],
            if (suffix != null) TextSpan(text: ' $suffix', style: AppText.smallMuted),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
