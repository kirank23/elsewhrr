import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

/// Earnings after commission, payout schedule and history, statement PDF.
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
    PayoutStatus.paid => ('Paid', AppColors.successLight),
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
      topBar: TopBar(
        title: 'Earnings',
        showBack: false,
        actions: <Widget>[AppIconButton(icon: Icons.percent_rounded, label: 'Commission and fees', onPressed: () => context.push(Routes.hostCommission))],
      ),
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
                  AppCard(
                    color: AppColors.ink,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Next payout', style: AppText.small.copyWith(color: AppColors.onInk)),
                        CountUp(
                          value: vm.nextPayoutPaise,
                          format: Money.format,
                          style: AppText.display.copyWith(color: AppColors.onInk),
                        ),
                        Text(
                          vm.nextPayoutAt == null ? 'Nothing scheduled yet' : 'Arrives ${vm.nextPayoutAt!.dayTime}',
                          style: AppText.small.copyWith(color: AppColors.onInk),
                        ),
                        if (vm.onHoldPaise > 0) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '${Money.format(vm.onHoldPaise)} on hold until 24 h after the session',
                            style: AppText.caption.copyWith(color: AppColors.sunLight),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  RowGroup(
                    title: 'This month',
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: <Widget>[
                            KeyValueRow(label: 'Bookings', value: Money.format(vm.grossThisMonthPaise)),
                            KeyValueRow(label: 'Wanderture commission', value: '−${Money.format(vm.commissionThisMonthPaise)}'),
                            if (vm.refundsDeductedPaise > 0) KeyValueRow(label: 'Refunds', value: '−${Money.format(vm.refundsDeductedPaise)}'),
                            const Divider(color: AppColors.line),
                            KeyValueRow(label: 'Paid to you', value: Money.format(vm.paidThisMonthPaise), emphasis: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(
                    label: 'Download statement (PDF)',
                    icon: Icons.picture_as_pdf_outlined,
                    loading: _exporting,
                    onPressed: _exporting ? null : () => _statement(vm),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(
                    title: 'Payouts',
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  ),
                  if (vm.history.isEmpty)
                    const EmptyState(
                      compact: true,
                      icon: Icons.payments_outlined,
                      title: 'No payouts yet',
                      message: 'Payouts appear 24 hours after each session.',
                    )
                  else
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          for (final (i, p) in vm.history.indexed) ...<Widget>[
                            if (i > 0) const Divider(height: 1, color: AppColors.line),
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(p.experienceTitle, style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                                        Text('${p.booking.code} · ${p.payout.paidAt?.longDate ?? p.payout.releaseAt.longDate}', style: AppText.caption),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: <Widget>[
                                      Text(Money.format(p.payout.amountPaise), style: AppText.bodyStrong),
                                      StatusPill(label: status(p.payout.status).$1, color: status(p.payout.status).$2),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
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
