import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/repositories/repositories.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';
import 'earnings_statement_pdf.dart';

/// What the host is paid: next Friday, on hold, each past payout, this
/// month's sums and a statement to download.
class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  bool _exporting = false;

  static (String, Color) status(PayoutStatus s) => switch (s) {
    PayoutStatus.onHold => ('On hold', AppColors.sunLight),
    PayoutStatus.scheduled => ('Scheduled', AppColors.skyLight),
    PayoutStatus.paid => ('Paid', AppColors.greenLight),
    PayoutStatus.reversed => ('Reversed', AppColors.dangerLight),
  };

  Future<void> _statement(EarningsVm vm) async {
    final host = ref.read(myHostProvider).value;
    if (host == null) return;
    setState(() => _exporting = true);
    try {
      await EarningsStatementPdf.share(host: host, vm: vm, now: ref.read(clockProvider).now());
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t create the statement. Try again.', kind: ToastKind.error);
    }
    if (mounted) setState(() => _exporting = false);
  }

  @override
  Widget build(BuildContext context) {
    final earnings = ref.watch(hostEarningsProvider);
    return AppScaffold(
      hasFloatingNav: true,
      topBar: const TopBar(title: 'Earnings', showBack: false),
      body: AsyncView<EarningsVm>(
        value: earnings,
        onRetry: () => ref.invalidate(hostEarningsProvider),
        skeleton: const SkeletonList(count: 5),
        builder: (context, vm) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Transform.rotate(
                      angle: AppTilt.radians(-1.5),
                      child: AppCard(
                        color: AppColors.sun,
                        pop: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text('NEXT PAYOUT', style: AppText.overline),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: CountUp(value: vm.nextPayoutPaise, format: Money.format, style: AppText.display),
                            ),
                            Text(vm.nextPayoutAt == null ? 'Nothing scheduled yet' : 'Arrives ${vm.nextPayoutAt!.dayTime}', style: AppText.bodyStrong),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          child: StatTile(label: 'On hold', value: Money.format(vm.onHoldPaise), caption: 'Paid on a Friday, 24 h or more after the session.'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: StatTile(label: 'Paid', value: Money.format(vm.paidThisMonthPaise), caption: 'This month', color: AppColors.greenLight),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _PayoutStatusCard(status: vm.payoutStatus),
                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(
                    title: 'Payouts',
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  ),
                  if (vm.weeks.isEmpty)
                    const EmptyState(
                      compact: true,
                      icon: Icons.payments_outlined,
                      title: 'No payouts yet',
                      message: 'We pay every Friday, for sessions that ended at least 24 hours earlier.',
                    )
                  else
                    _Weeks(weeks: vm.weeks),
                  const SizedBox(height: AppSpacing.lg),
                  SettingsGroup(
                    title: 'This month',
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: <Widget>[
                            KeyValueRow(label: 'Bookings', value: Money.format(vm.grossThisMonthPaise)),
                            KeyValueRow(label: 'Elsewhrr fee', value: '−${Money.format(vm.commissionThisMonthPaise)}'),
                            KeyValueRow(label: 'GST on the fee', value: '−${Money.format(vm.feeGstThisMonthPaise)}'),
                            const Divider(color: AppColors.divider),
                            KeyValueRow(
                              label: 'Your share',
                              value: Money.format(vm.grossThisMonthPaise - vm.commissionThisMonthPaise - vm.feeGstThisMonthPaise),
                              emphasis: true,
                              hint: 'Includes sessions still to come',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SettingsGroup(
                    children: <Widget>[
                      SettingsRow(
                        title: 'Your commission: ${Money.formatBps(vm.rateBps)}',
                        subtitle: vm.rateBps > vm.starRateBps ? 'Star Hosts pay ${Money.formatBps(vm.starRateBps)}' : 'See how fees work',
                        icon: Icons.percent_rounded,
                        onTap: () => context.push(Routes.hostCommission),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(
                    label: 'Download statement',
                    icon: Icons.download_rounded,
                    loading: _exporting,
                    onPressed: _exporting ? null : () => _statement(vm),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PayoutStatusCard extends StatelessWidget {
  const _PayoutStatusCard({required this.status});

  final HostPayoutStatus status;

  @override
  Widget build(BuildContext context) {
    final active = status == HostPayoutStatus.active;
    return AppCard(
      color: active ? AppColors.greenLight : AppColors.sunLight,
      shadow: false,
      border: Border.all(width: AppSizes.outline),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppIcon(active ? Icons.verified_user_outlined : Icons.lock_clock_outlined, size: AppSizes.iconMd),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(switch (status) {
                  HostPayoutStatus.active => 'Bank account verified with Razorpay. Payouts go there every Friday.',
                  HostPayoutStatus.pending => 'Razorpay is checking your details. Your earnings wait safely until they’re done.',
                  HostPayoutStatus.actionNeeded => 'Razorpay needs something else from you. Your earnings wait safely until then.',
                  HostPayoutStatus.notStarted => 'Set up payouts so we can pay you. Your earnings wait safely until then.',
                }, style: AppText.small),
              ),
            ],
          ),
          if (!active) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Open payout setup', size: AppButtonSize.small, onPressed: () => context.push(Routes.hostPayout)),
          ],
        ],
      ),
    );
  }
}

/// One row per Friday.
class _Weeks extends StatefulWidget {
  const _Weeks({required this.weeks});

  final List<PayoutWeekVm> weeks;

  @override
  State<_Weeks> createState() => _WeeksState();
}

class _WeeksState extends State<_Weeks> {
  static const int _page = 6;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final weeks = widget.weeks;
    final shown = _all ? weeks : weeks.take(_page).toList();
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (i, w) in shown.indexed) ...<Widget>[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(DateFormat('EEE d MMM', 'en_US').format(w.day), style: AppText.title),
                        Text(
                          '${w.sessions} ${w.sessions == 1 ? 'session' : 'sessions'} · ${w.guests} ${w.guests == 1 ? 'guest' : 'guests'}',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(Money.format(w.amountPaise), style: AppText.title),
                      StatusPill(label: _EarningsScreenState.status(w.status).$1, color: _EarningsScreenState.status(w.status).$2),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (weeks.length > _page && !_all) AppButton.ghost(label: 'Show all ${weeks.length}', expand: true, onPressed: () => setState(() => _all = true)),
        ],
      ),
    );
  }
}
