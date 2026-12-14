import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Plain-English explanation of the host's commission, with notice of any
/// scheduled change and the history of rates.
class CommissionFeesScreen extends ConsumerWidget {
  const CommissionFeesScreen({super.key});

  static String scopeLabel(CommissionScope s) => switch (s) {
    CommissionScope.standard => 'Standard rate',
    CommissionScope.category => 'Category rate',
    CommissionScope.host => 'Your personal rate',
    CommissionScope.starHost => 'Star Host rate',
    CommissionScope.deal => 'Last-minute deal rate',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(hostCommissionProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Commission and fees', fallbackRoute: Routes.hostEarnings),
      body: AsyncView<HostCommissionVm>(
        value: vm,
        onRetry: () => ref.invalidate(hostCommissionProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, c) {
          final base = c.exampleBasePaise;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (c.notice != null && c.scheduled != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: AppCard(
                          color: AppColors.sunLight,
                          shadow: false,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Icon(Icons.campaign_outlined),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Your rate changes from ${Money.formatBps(c.notice!.oldRateBps)} to ${Money.formatBps(c.notice!.newRateBps)} on ${c.notice!.effectiveFrom.longDate}. Bookings made before then keep today’s rate.',
                                  style: AppText.small,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(scopeLabel(c.current.scope), style: AppText.caption),
                          Text(Money.formatBps(c.current.rateBps), style: AppText.display),
                          const Text('of each booking, after any promo Wanderture pays for.', style: AppText.bodyMuted),
                          const SizedBox(height: AppSpacing.lg),
                          Text('On a ${Money.format(base)} booking', style: AppText.title),
                          const SizedBox(height: AppSpacing.xs),
                          KeyValueRow(label: 'Wanderture keeps', value: Money.format(c.exampleCommissionPaise)),
                          KeyValueRow(label: 'You earn', value: Money.format(base - c.exampleCommissionPaise), emphasis: true),
                          if (c.exampleScheduledCommissionPaise != null)
                            KeyValueRow(
                              label: 'From ${c.scheduled!.rule.effectiveFrom.longDate}',
                              value: Money.format(base - c.exampleScheduledCommissionPaise!),
                              hint: 'at ${Money.formatBps(c.scheduled!.rateBps)}',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    RowGroup(
                      title: 'How it works',
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              for (final t in <String>[
                                'Every booking locks in the rate on the day it’s made, so a later change never affects it.',
                                'Promos Wanderture runs come out of our share, not yours.',
                                'Last-minute deals use a lower deal rate so a discounted seat still pays.',
                                'Payment gateway fees are paid by ${c.gatewayFeesPaidBy}.',
                                'We give at least 30 days’ notice before raising your rate.',
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      const Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: Icon(Icons.check_rounded, size: 18, color: AppColors.success),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(child: Text(t, style: AppText.small)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!c.isStarHost) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        color: AppColors.skyLight,
                        shadow: false,
                        onTap: () => context.push(Routes.starHost),
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.star_rounded, color: AppColors.gold),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: Text('Star Hosts pay ${Money.formatBps(c.starRateBps)}. See how close you are.', style: AppText.small)),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ],
                    if (c.history.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      RowGroup(
                        title: 'Rate history',
                        children: <Widget>[
                          for (final r in c.history)
                            SettingsRow(
                              title: '${Money.formatBps(r.rateBps)} · ${scopeLabel(r.scope)}',
                              subtitle:
                                  '${r.effectiveFrom.longDate}${r.effectiveTo == null ? ' onwards' : ' – ${r.effectiveTo!.longDate}'}${r.reason == null ? '' : ' · ${r.reason}'}',
                              icon: Icons.history_rounded,
                            ),
                        ],
                      ),
                    ],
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
