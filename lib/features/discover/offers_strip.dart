import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';

/// Offers on Home: last-minute deals, then the codes this person can use.
/// Nothing shows when there are none.
class OffersStrip extends ConsumerWidget {
  const OffersStrip({super.key, required this.bestDealPercent});

  final int? bestDealPercent;

  static const List<Color> _colors = <Color>[AppColors.skyLight, AppColors.violetLight, AppColors.greenLight];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Codes belong to an account, so a visitor sees only the deals.
    final signedIn = ref.watch(meProvider).value != null;
    final codes = signedIn ? (ref.watch(myPromosProvider).value ?? const <PromoVm>[]).where((p) => p.usable).toList() : const <PromoVm>[];
    final cards = <Widget>[
      if (bestDealPercent case final p?)
        _OfferCard(
          color: AppColors.sunLight,
          icon: Icons.bolt_rounded,
          overline: 'LAST-MINUTE DEALS',
          title: 'Up to $p% off',
          line: 'Tonight, tomorrow and this weekend',
          onTap: () => context.push(Routes.deals),
        ),
      for (final (i, c) in codes.indexed)
        _OfferCard(
          color: _colors[i % _colors.length],
          icon: Icons.local_offer_rounded,
          overline: c.promo.code,
          title: c.promo.title,
          line: 'Till ${c.promo.endsAt.longDate}',
          onTap: () => context.push(Routes.promoCodes),
        ),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(title: 'Offers for you', onAction: codes.isEmpty ? null : () => context.push(Routes.promoCodes)),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: AppSpacing.pageInsets,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final (i, c) in cards.indexed) ...<Widget>[if (i > 0) const SizedBox(width: AppSpacing.md), SizedBox(width: 230, child: c)],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.color, required this.icon, required this.overline, required this.title, required this.line, required this.onTap});

  final Color color;
  final IconData icon;
  final String overline;
  final String title;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    color: color,
    onTap: onTap,
    semanticLabel: '$overline. $title. $line.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: AppSizes.iconSm, color: AppColors.ink),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(overline, style: AppText.overline.copyWith(color: AppColors.ink)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(title, style: AppText.h3),
        const Spacer(),
        const SizedBox(height: AppSpacing.xs),
        Text(line, style: AppText.small),
      ],
    ),
  );
}
