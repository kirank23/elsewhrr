import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/responsive.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../money/scratch_sheet.dart';

/// Between the rows on Explore.
const double exploreRowGap = AppSpacing.xl + AppSpacing.xs;

/// Offers on Home: last-minute deals, then the codes this person can use.
/// Nothing shows when there are none.
class OffersStrip extends ConsumerWidget {
  const OffersStrip({super.key, required this.bestDealPercent, required this.cityId});

  /// Null when there are none, or when the admin panel hides the card.
  final int? bestDealPercent;
  final String cityId;

  static const List<Color> _colors = <Color>[AppColors.skyLight, AppColors.violetLight, AppColors.greenLight];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Codes belong to an account, so a visitor sees only the deals.
    final signedIn = ref.watch(meProvider).value != null;
    final codes = signedIn
        ? (ref.watch(myPromosProvider).value ?? const <PromoVm>[])
              .where((p) => p.usable && p.onHome && (p.promo.cityId == null || p.promo.cityId == cityId))
              .toList()
        : const <PromoVm>[];
    final cards = <Widget>[
      if (bestDealPercent case final p?)
        _OfferCard(
          color: AppColors.sunLight,
          icon: Icons.bolt_rounded,
          overline: 'LAST MINUTE',
          title: 'Up to $p% off',
          line: 'In the next 3 days',
          onTap: () => context.push(Routes.deals),
        ),
      for (final (i, c) in codes.indexed)
        _OfferCard(
          color: c.toScratch ? AppColors.sun : _colors[i % _colors.length],
          icon: c.toScratch ? Icons.redeem_rounded : Icons.local_offer_rounded,
          overline: c.toScratch ? 'SCRATCH CARD' : c.promo.code,
          title: c.toScratch ? 'Scratch to reveal' : c.promo.title,
          line: 'Till ${c.promo.endsAt.longDate}',
          onTap: () => c.toScratch ? openScratchCard(context, c) : context.push(Routes.promoCodes),
        ),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(title: 'Offers for you', style: AppText.section, onAction: codes.isEmpty ? null : () => context.push(Routes.promoCodes)),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: AppSpacing.pageInsets,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final (i, c) in cards.indexed) ...<Widget>[if (i > 0) const SizedBox(width: AppSpacing.md), SizedBox(width: 172, child: c)],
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
    padding: const EdgeInsets.all(AppSpacing.md),
    onTap: onTap,
    semanticLabel: '$overline. $title. $line.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            AppIcon(icon, size: AppSizes.iconSm, color: AppColors.ink),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                overline,
                style: AppText.overline.copyWith(color: AppColors.ink),
                maxLines: AppResponsive.lines(context, 1),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(title, style: AppText.title),
        const Spacer(),
        const SizedBox(height: AppSpacing.xs),
        Text(line, style: AppText.caption),
      ],
    ),
  );
}
