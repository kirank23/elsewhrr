import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// The Friday batch, one row per host. Money moves only after two
/// different finance admins approve it.
class AdminPayoutsScreen extends ConsumerStatefulWidget {
  const AdminPayoutsScreen({super.key});

  @override
  ConsumerState<AdminPayoutsScreen> createState() => _AdminPayoutsScreenState();
}

class _AdminPayoutsScreenState extends ConsumerState<AdminPayoutsScreen> {
  bool _busy = false;

  Future<void> _approve(PayoutBatchVm b) async {
    final second = b.approvers.isNotEmpty;
    final n = b.ready.fold<int>(0, (a, r) => a + r.payoutIds.length);
    final ok = await ConfirmDialog.show(
      context,
      title: second ? 'Approve and send ${Money.format(b.readyPaise)}?' : 'Approve ${Money.format(b.readyPaise)}?',
      message: second
          ? '$n payouts to ${b.ready.length} hosts. They go out ${b.friday.isAfter(ref.read(clockProvider).now()) ? 'on ${b.friday.dayTime}' : 'now'}.'
          : '$n payouts to ${b.ready.length} hosts. A second finance admin then needs to approve before any money moves.',
      confirmLabel: 'Approve',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(adminRepositoryProvider).approvePayoutBatch();
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (sent) => Toast.show(
        context,
        sent > 0 ? '$sent payouts sent' : (second ? 'Approved. They go out ${b.friday.dayTime}' : 'Approved. Waiting for a second finance admin'),
        kind: ToastKind.success,
      ),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finance = ref.watch(sessionProvider).value?.isFinanceAdmin ?? false;
    final batch = ref.watch(payoutBatchProvider);
    final paid = ref.watch(adminPayoutsProvider(PayoutStatus.paid)).value ?? const <AdminPayoutVm>[];
    final b = batch.value;
    return AdminPage(
      title: 'Payouts',
      subtitle: b == null ? null : 'Batch for ${b.friday.dayMonth} · sessions that ended by ${b.cutoff.dayTime}',
      body: AsyncView<PayoutBatchVm>(
        value: batch,
        onRetry: () => ref.invalidate(payoutBatchProvider),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        builder: (context, b) {
          final gross = b.rows.fold<int>(0, (a, r) => a + r.grossPaise);
          final fee = b.rows.fold<int>(0, (a, r) => a + r.feePaise);
          final gst = b.rows.fold<int>(0, (a, r) => a + r.gstPaise);
          final held = b.rows.fold<int>(0, (a, r) => a + r.heldPaise);
          final canApprove = finance && b.ready.isNotEmpty && !b.approvedByMe && !_busy;
          return AdminBody(
            children: <Widget>[
              AdminGrid(
                children: <Widget>[
                  StatTile(label: 'Gross bookings', value: Money.format(gross)),
                  StatTile(label: 'Elsewhrr fee', value: Money.format(fee), caption: 'plus ${Money.format(gst)} GST'),
                  StatTile(
                    label: 'To hosts',
                    value: Money.format(b.totalPaise),
                    caption: '${b.ready.length} ready · ${b.waiting} waiting',
                    color: AppColors.greenLight,
                  ),
                  StatTile(label: 'Held', value: Money.format(held), caption: held == 0 ? 'No disputes' : 'until the dispute is settled'),
                ],
              ),
              AdminSection(title: 'This Friday', note: 'Paid through Razorpay Route at ${b.friday.time}. Held payouts move to the next Friday by themselves.'),
              if (b.rows.isEmpty)
                const EmptyState(icon: Icons.payments_outlined, title: 'Nothing due', message: 'No sessions have finished for this Friday yet.')
              else
                AdminTable(
                  columns: const <AdminColumn>[
                    AdminColumn('Host', flex: 3),
                    AdminColumn('Gross', numeric: true),
                    AdminColumn('Fee', numeric: true),
                    AdminColumn('GST on fee', numeric: true),
                    AdminColumn('Payout', numeric: true),
                    AdminColumn('Status', flex: 4),
                  ],
                  rows: <List<Widget>>[
                    for (final r in b.rows)
                      <Widget>[
                        AdminCell(r.hostName, strong: true, sub: '${r.sessions} ${r.sessions == 1 ? 'session' : 'sessions'}'),
                        AdminCell(Money.format(r.grossPaise)),
                        AdminCell('−${Money.format(r.feePaise)}'),
                        AdminCell('−${Money.format(r.gstPaise)}'),
                        AdminCell(Money.format(r.payoutPaise), strong: true),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            if (!r.verified)
                              const StatusPill(label: 'Waiting · KYC', color: AppColors.sunLight)
                            else if (r.payoutIds.isNotEmpty)
                              StatusPill(label: _approval(b), color: AppColors.greenLight),
                            if (r.heldFor != null) StatusPill(label: '${Money.format(r.heldPaise)} held · ${r.heldFor}', color: AppColors.dangerLight),
                          ],
                        ),
                      ],
                  ],
                  footer: <Widget>[
                    Text('Total · ${b.rows.length} ${b.rows.length == 1 ? 'host' : 'hosts'}', style: AppText.bodyStrong),
                    Text(Money.format(gross), style: AppText.bodyStrong),
                    Text('−${Money.format(fee)}', style: AppText.bodyStrong),
                    Text('−${Money.format(gst)}', style: AppText.bodyStrong),
                    Text(Money.format(b.totalPaise), style: AppText.bodyStrong),
                    const SizedBox.shrink(),
                  ],
                ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  if (finance)
                    AppButton(
                      label: b.approvers.isEmpty
                          ? 'Approve ${b.ready.length} ${b.ready.length == 1 ? 'payout' : 'payouts'}'
                          : 'Approve and send ${b.ready.length} ${b.ready.length == 1 ? 'payout' : 'payouts'}',
                      expand: false,
                      loading: _busy,
                      onPressed: canApprove ? () => _approve(b) : null,
                    ),
                  Text(_note(b, finance), style: AppText.caption),
                ],
              ),
              if (paid.isNotEmpty) ...<Widget>[
                const AdminSection(title: 'Paid recently'),
                AdminTable(
                  columns: const <AdminColumn>[
                    AdminColumn('Host', flex: 3),
                    AdminColumn('Booking', flex: 3),
                    AdminColumn('Paid'),
                    AdminColumn('Amount', numeric: true),
                  ],
                  rows: <List<Widget>>[
                    for (final p in (paid.toList()..sort((a, b) => b.payout.paidAt!.compareTo(a.payout.paidAt!))).take(8))
                      <Widget>[
                        AdminCell(p.hostName),
                        AdminCell(p.bookingCode, sub: p.experienceTitle),
                        AdminCell(p.payout.paidAt!.dayMonth),
                        AdminCell(Money.format(p.payout.amountPaise)),
                      ],
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  static String _approval(PayoutBatchVm b) => switch (b.approvers.length) {
    0 => 'Ready',
    1 => 'Approved 1 of 2',
    _ => 'Approved',
  };

  static String _note(PayoutBatchVm b, bool finance) {
    if (!finance) return 'Read-only: approving payouts needs the finance admin role.';
    if (b.approvers.length >= 2) return 'Approved by ${b.approvers.join(' and ')}. Every change is written to the audit log.';
    if (b.approvedByMe) return 'You approved this batch. A second finance admin needs to approve it before money moves.';
    if (b.approvers.isNotEmpty) return 'Approved by ${b.approvers.first}. Your approval sends it.';
    return 'Approving needs a second finance admin. Every change is written to the audit log.';
  }
}
