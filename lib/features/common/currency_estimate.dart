import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../theme/theme.dart';
import 'account_providers.dart';
import 'customer_providers.dart';

/// "≈ US$34.52" under an INR amount when the user picked another display
/// currency. Renders nothing for INR.
class CurrencyEstimate extends ConsumerWidget {
  const CurrencyEstimate({super.key, required this.paise, this.suffix = ''});

  final int paise;
  final String suffix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(meProvider.select((m) => m.value?.profile.displayCurrency)) ?? 'INR';
    if (code == 'INR') return const SizedBox.shrink();
    final rate = ref.watch(exchangeRatesProvider).value?[code];
    if (rate == null || rate <= 0) return const SizedBox.shrink();
    return Text('${Money.estimate(paise, code, rate)}$suffix', style: AppText.caption);
  }
}
