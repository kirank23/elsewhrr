import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// Payment exceptions only. Bookings are confirmed by Razorpay webhooks, so
/// there is nothing to match by hand.
class AdminPaymentIssuesScreen extends ConsumerWidget {
  const AdminPaymentIssuesScreen({super.key});

  static String kindLabel(PaymentIssueKind k) => switch (k) {
    PaymentIssueKind.refundFailed => 'Refund failed',
    PaymentIssueKind.dispute => 'Dispute',
    PaymentIssueKind.latePayment => 'Late payment',
    PaymentIssueKind.ledgerMismatch => 'Ledger mismatch',
  };

  static Color _kindColor(PaymentIssueKind k) => switch (k) {
    PaymentIssueKind.refundFailed || PaymentIssueKind.dispute => AppColors.dangerLight,
    _ => AppColors.sunLight,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(paymentIssuesProvider);
    final finance = ref.watch(sessionProvider).value?.isFinanceAdmin ?? false;
    final now = ref.watch(clockProvider).now();
    return AdminPage(
      title: 'Payment issues',
      subtitle: 'Razorpay · live',
      body: AsyncView<PaymentIssuesVm>(
        value: vm,
        onRetry: () => ref.invalidate(paymentIssuesProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, v) {
          final oldest = v.oldest;
          final due = v.nextRespondBy;
          return AdminBody(
            children: <Widget>[
              AdminGrid(
                children: <Widget>[
                  StatTile(
                    label: 'Need action',
                    value: '${v.needAction}',
                    caption: oldest == null ? 'All clear' : 'oldest ${_age(oldest, now)}',
                    color: v.needAction > 0 ? AppColors.sunLight : AppColors.surface,
                  ),
                  StatTile(
                    label: 'Disputes open',
                    value: '${v.disputes.length}',
                    caption: due == null ? 'None' : 'respond by ${due.dayMonth}',
                    color: v.disputes.isNotEmpty ? AppColors.dangerLight : AppColors.surface,
                  ),
                  StatTile(
                    label: 'Captured today',
                    value: Money.format(v.capturedTodayPaise),
                    caption: '${Money.groupIndian(v.capturedToday)} ${v.capturedToday == 1 ? 'payment' : 'payments'}',
                  ),
                ],
              ),
              const AdminSection(title: 'Needs action', note: 'Bookings are confirmed by Razorpay webhooks. There is nothing to match by hand.'),
              if (!finance)
                const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text('Read-only: acting on payment issues needs the finance admin role.', style: AppText.caption),
                ),
              if (v.issues.isEmpty)
                const EmptyState(icon: Icons.verified_outlined, title: 'Nothing needs you', message: 'Every payment settled by itself.')
              else
                AdminTable(
                  columns: const <AdminColumn>[
                    AdminColumn('Type', flex: 3),
                    AdminColumn('Booking', flex: 3),
                    AdminColumn('Amount', flex: 2),
                    AdminColumn('What happened', flex: 5),
                    AdminColumn('', flex: 3),
                  ],
                  rows: <List<Widget>>[for (final i in v.issues) _row(context, ref, i, finance)],
                ),
              if (v.resolved.isNotEmpty) ...<Widget>[
                const AdminSection(title: 'Recently closed'),
                AdminTable(
                  columns: const <AdminColumn>[AdminColumn('Type'), AdminColumn('Booking', flex: 3), AdminColumn('Outcome', flex: 5)],
                  rows: <List<Widget>>[
                    for (final i in v.resolved)
                      <Widget>[
                        AdminCell(kindLabel(i.issue.kind)),
                        AdminCell(i.issue.title, sub: i.experienceTitle),
                        AdminCell(i.issue.resolution ?? '', sub: i.issue.resolvedAt?.dayTime),
                      ],
                  ],
                ),
              ],
              const AdminSection(title: 'Latest webhook events', note: 'Each event is checked for its signature and handled once.'),
              AdminTable(
                columns: const <AdminColumn>[
                  AdminColumn('Event', flex: 3),
                  AdminColumn('Razorpay id', flex: 3),
                  AdminColumn('Received', flex: 2),
                  AdminColumn('Result', flex: 4),
                ],
                rows: <List<Widget>>[
                  for (final e in v.events)
                    <Widget>[
                      AdminCell(e.event.type),
                      AdminCell(e.gatewayId.length > 12 ? '${e.gatewayId.substring(0, 12)}…' : e.gatewayId),
                      AdminCell(e.event.processedAt.dayTime),
                      AdminCell(e.result),
                    ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  static String _age(DateTime since, DateTime now) {
    final d = now.difference(since);
    return d.inDays >= 1 ? '${d.inDays} ${d.inDays == 1 ? 'day' : 'days'}' : 'today';
  }

  List<Widget> _row(BuildContext context, WidgetRef ref, PaymentIssueVm i, bool finance) {
    final issue = i.issue;
    final booking = issue.bookingId;
    return <Widget>[
      Align(
        alignment: Alignment.topLeft,
        child: StatusPill(label: kindLabel(issue.kind), color: _kindColor(issue.kind)),
      ),
      InkWell(
        onTap: booking == null ? null : () => context.go(Routes.adminBooking(booking)),
        child: AdminCell(
          issue.title,
          strong: true,
          sub: <String>[
            ?i.paymentLabel,
            if (i.guestName != null && i.experienceTitle != null) '${i.guestName} · ${i.experienceTitle}',
          ].join(' · ').ifEmpty('Daily reconciliation'),
        ),
      ),
      AdminCell(Money.format(issue.amountPaise)),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(issue.detail, style: AppText.body),
          if (issue.respondBy != null && issue.status == PaymentIssueStatus.open)
            Text('Respond by ${issue.respondBy!.dayMonth}.', style: AppText.bodyStrong.copyWith(color: AppColors.danger)),
          if (issue.status == PaymentIssueStatus.waiting) Text(issue.resolution ?? 'Waiting for the bank', style: AppText.caption),
        ],
      ),
      if (!finance)
        const SizedBox.shrink()
      else
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final (n, a) in i.actions.indexed)
              (n == 0 ? AppButton.new : AppButton.secondary)(
                label: _label(a, issue),
                expand: false,
                size: AppButtonSize.small,
                onPressed: () => _act(context, ref, i, a),
              ),
          ],
        ),
    ];
  }

  String _label(PaymentIssueAction a, PaymentIssue i) => a == PaymentIssueAction.giveCredits ? 'Give ${Money.format(i.amountPaise)} credits' : a.label;

  Future<void> _act(BuildContext context, WidgetRef ref, PaymentIssueVm i, PaymentIssueAction a) async {
    if (a == PaymentIssueAction.acceptAndRefund) {
      final ok = await ConfirmDialog.show(
        context,
        title: 'Accept the chargeback?',
        message: 'The guest gets ${Money.format(i.issue.amountPaise)} back and the host’s payout for ${i.issue.title} is reversed.',
        confirmLabel: 'Accept and refund',
      );
      if (!ok || !context.mounted) return;
    }
    await adminAction(context, () => ref.read(adminRepositoryProvider).resolvePaymentIssue(i.issue.id, a), switch (a) {
      PaymentIssueAction.sendProof => 'Proof sent to the bank',
      PaymentIssueAction.giveCredits => 'Credits added',
      PaymentIssueAction.offerAnotherDate => 'Guest told about other dates',
      _ => 'Done',
    });
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
