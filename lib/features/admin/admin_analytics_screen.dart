import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/money.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// Unit economics: loss-making bookings, deal share, top experiences and
/// listings leaning too hard on deals.
class AdminAnalyticsScreen extends ConsumerWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(analyticsProvider);
    return AdminPage(
      title: 'Analytics',
      actions: <Widget>[AppIconButton(icon: Icons.refresh_rounded, label: 'Refresh', onPressed: () => ref.invalidate(analyticsProvider))],
      body: AsyncView<AnalyticsVm>(
        value: vm,
        onRetry: () => ref.invalidate(analyticsProvider),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        builder: (context, a) {
          final maxGmv = a.topExperiences.fold<int>(1, (m, e) => e.$3 > m ? e.$3 : m);
          final lossTotal = a.lossMaking.fold<int>(0, (s, b) => s + b.platformNetPaise);
          return AdminBody(
            children: <Widget>[
              AdminGrid(
                children: <Widget>[
                  StatTile(label: 'Deal bookings', value: '${a.dealBookings}', caption: '${a.dealSharePct}% of all bookings', icon: Icons.local_offer_outlined),
                  StatTile(
                    label: 'Loss-making bookings',
                    value: '${a.lossMaking.length}',
                    caption: a.lossMaking.isEmpty ? 'None' : '${Money.format(lossTotal.abs())} net loss',
                    icon: Icons.trending_down_rounded,
                  ),
                  StatTile(label: 'Leaning on deals', value: '${a.overusingDeals.length}', caption: 'listings', icon: Icons.warning_amber_rounded),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'Top experiences by GMV',
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
              ),
              AppCard(
                child: Column(
                  children: <Widget>[
                    for (final (e, n, gmv) in a.topExperiences)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: Semantics(
                          label: '${e.title}: ${Money.format(gmv)} from $n bookings',
                          excludeSemantics: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(e.title, style: AppText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ),
                                  Text('${Money.compact(gmv)} · $n', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ProgressBar(value: gmv / maxGmv, color: AppColors.royal),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'Loss-making bookings',
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
              ),
              const Text('Where promo and credits cost more than the commission earned.', style: AppText.caption),
              const SizedBox(height: AppSpacing.sm),
              if (a.lossMaking.isEmpty)
                const Text('None. Every booking made money.', style: AppText.bodyMuted)
              else
                for (final b in a.lossMaking)
                  AdminRow(
                    title: '${b.booking.code} · ${b.experienceTitle}',
                    subtitle:
                        'Commission ${Money.format(b.booking.commissionPaise)} · promo ${Money.format(b.booking.promoDiscountPaise)} · credits ${Money.format(b.booking.creditsUsedPaise)}',
                    pills: <Widget>[StatusPill(label: 'Net ${Money.format(b.platformNetPaise)}', color: AppColors.dangerLight)],
                    onTap: () => context.push(Routes.adminBooking(b.booking.id)),
                  ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'Listings leaning on deals',
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
              ),
              const Text('More than half their recent bookings came from last-minute deals.', style: AppText.caption),
              const SizedBox(height: AppSpacing.sm),
              if (a.overusingDeals.isEmpty)
                const Text('None right now.', style: AppText.bodyMuted)
              else
                for (final e in a.overusingDeals)
                  AdminRow(title: e.title, subtitle: '${Money.format(e.pricePaise)} list price', onTap: () => context.push(Routes.experience(e.id))),
            ],
          );
        },
      ),
    );
  }
}
