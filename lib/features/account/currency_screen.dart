import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';

/// Display-only currency. Charges are always in INR.
class CurrencyScreen extends ConsumerWidget {
  const CurrencyScreen({super.key});

  static const Map<String, String> _names = <String, String>{
    'INR': 'Indian rupee',
    'USD': 'US dollar',
    'EUR': 'Euro',
    'GBP': 'British pound',
    'AED': 'UAE dirham',
    'SGD': 'Singapore dollar',
    'AUD': 'Australian dollar',
  };

  static String example(String code, double inrPerUnit) => code == 'INR' ? Money.format(287700) : Money.estimate(287700, code, inrPerUnit);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rates = ref.watch(exchangeRatesProvider);
    final current = ref.watch(meProvider).value?.profile.displayCurrency ?? 'INR';
    return AppScaffold(
      topBar: const TopBar(title: 'Currency', fallbackRoute: Routes.accountSettings),
      body: AsyncView<Map<String, double>>(
        value: rates,
        onRetry: () => ref.invalidate(exchangeRatesProvider),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        builder: (context, map) {
          final codes = map.keys.toList()..sort((a, b) => a == 'INR' ? -1 : (b == 'INR' ? 1 : a.compareTo(b)));
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AppCard(
                      color: AppColors.skyLight,
                      shadow: false,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.info_outline_rounded),
                          SizedBox(width: AppSpacing.md),
                          Expanded(child: Text('You’ll be charged in INR. Other currencies are shown as estimates.', style: AppText.small)),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    RowGroup(
                      children: <Widget>[
                        for (final code in codes)
                          SettingsRow(
                            title: '$code · ${_names[code] ?? code}',
                            subtitle: '₹2,877 shows as ${example(code, map[code]!)}',
                            trailing: Icon(
                              code == current ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                              color: code == current ? AppColors.ink : AppColors.muted,
                            ),
                            onTap: () async {
                              final r = await ref.read(profileRepositoryProvider).update(displayCurrency: code);
                              if (!context.mounted) return;
                              r.fold(
                                (_) => Toast.show(context, 'Prices will show in $code', kind: ToastKind.success),
                                (f) => Toast.show(context, f.message, kind: ToastKind.error),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
