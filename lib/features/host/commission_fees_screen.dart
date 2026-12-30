import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../domain/pricing/pricing_engine.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Plain-English explanation of the host's commission, with notice of any
/// scheduled change and the history of rates.
class CommissionFeesScreen extends ConsumerStatefulWidget {
  const CommissionFeesScreen({super.key});

  static String scopeLabel(CommissionScope s) => switch (s) {
    CommissionScope.standard => 'Standard rate',
    CommissionScope.category => 'Category rate',
    CommissionScope.host => 'Your personal rate',
    CommissionScope.starHost => 'Star Host rate',
    CommissionScope.deal => 'Last-minute deal rate',
  };

  @override
  ConsumerState<CommissionFeesScreen> createState() => _CommissionFeesScreenState();
}

class _CommissionFeesScreenState extends ConsumerState<CommissionFeesScreen> {
  /// How much of the rate history shows at first.
  static const int _recent = 6;
  bool _all = false;

  static String scopeLabel(CommissionScope s) => CommissionFeesScreen.scopeLabel(s);

  @override
  Widget build(BuildContext context) {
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
                              const AppIcon(Icons.campaign_outlined),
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
                    Text(scopeLabel(c.current.scope), style: AppText.smallMuted),
                    const SizedBox(height: AppSpacing.sm),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: _RateBlock(label: 'Commission', value: Money.formatBps(c.current.rateBps), color: AppColors.ink),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _RateBlock(label: 'You keep', value: Money.formatBps(10000 - c.current.rateBps), color: AppColors.sun),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text('Of each booking, before 18% GST on our commission.', style: AppText.smallMuted),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      pop: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('On a ${Money.format(base)} booking', style: AppText.title),
                          const SizedBox(height: AppSpacing.sm),
                          const DashedLine(),
                          const SizedBox(height: AppSpacing.sm),
                          KeyValueRow(label: 'Elsewhrr fee', value: '−${Money.format(c.exampleCommissionPaise)}'),
                          KeyValueRow(label: 'GST on the fee', value: '−${Money.format(PricingEngine.gstOnFee(c.exampleCommissionPaise))}'),
                          KeyValueRow(label: 'You earn', value: Money.format(PricingEngine.hostShare(base, c.exampleCommissionPaise)), emphasis: true),
                          if (c.exampleScheduledCommissionPaise != null)
                            KeyValueRow(
                              label: 'From ${c.scheduled!.rule.effectiveFrom.longDate}',
                              value: Money.format(PricingEngine.hostShare(base, c.exampleScheduledCommissionPaise!)),
                              hint: 'at ${Money.formatBps(c.scheduled!.rateBps)}',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SettingsGroup(
                      title: 'How it works',
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              for (final t in <String>[
                                'Every booking locks in the rate on the day it’s made, so a later change never affects it.',
                                'We have to charge 18% GST on our commission. It goes to the government, not to us.',
                                'Promos Elsewhrr runs come out of our share, not yours.',
                                'Last-minute deals use a lower deal rate so a discounted seat still pays.',
                                'Payment gateway fees are paid by ${c.gatewayFeesPaidBy}.',
                                if (ref.watch(hostLinkProvider).value?.on ?? false) 'When someone new joins from your own link, their first booking has no commission. You pay only the payment fee, exactly as charged.',
                                'We give at least 30 days’ notice before raising your rate.',
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      const Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: AppIcon(Icons.check_rounded, size: 18, color: AppColors.green),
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
                            const AppIcon(Icons.star_rounded, color: AppColors.gold),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: Text('Star Hosts pay ${Money.formatBps(c.starRateBps)}. See how close you are.', style: AppText.small)),
                            const AppIcon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ],
                    if (c.history.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      SettingsGroup(
                        title: 'Rate history',
                        children: <Widget>[
                          for (final r in c.history.take(_all ? c.history.length : _recent))
                            SettingsRow(
                              title: '${Money.formatBps(r.rateBps)} · ${scopeLabel(r.scope)}',
                              subtitle:
                                  '${r.effectiveFrom.longDate}${r.effectiveTo == null ? ' onwards' : ' – ${r.effectiveTo!.longDate}'}${r.reason == null ? '' : ' · ${r.reason}'}',
                              icon: Icons.history_rounded,
                            ),
                        ],
                      ),
                      if (!_all && c.history.length > _recent) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        AppButton.secondary(label: 'Show more', onPressed: () => setState(() => _all = true)),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      const Text('Only Elsewhrr can change rates. Every change shows up here.', style: AppText.caption),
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

/// Big percentage on a solid block: what we take beside what the host keeps.
class _RateBlock extends StatelessWidget {
  const _RateBlock({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fg = AppColors.onTag(color);
    return MergeSemantics(
      child: AppCard(
        color: color,
        pop: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppText.small.copyWith(color: fg, fontWeight: FontWeight.w700),
                maxLines: 1,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: AppText.display.copyWith(color: fg), maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}
