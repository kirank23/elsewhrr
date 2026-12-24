import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_bookings_screen.dart';
import 'admin_commission_screen.dart';
import 'admin_page.dart';

/// Full money breakdown of one booking, payments, refunds and a manual refund
/// (finance admins only).
class AdminBookingDetailScreen extends ConsumerWidget {
  const AdminBookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _refund(BuildContext context, WidgetRef ref, AdminBookingVm b) async {
    final paid = b.payments
        .where((p) => p.status == PaymentStatus.captured || p.status == PaymentStatus.partiallyRefunded)
        .fold<int>(0, (a, p) => a + p.amountPaise);
    final refunded = b.refunds.fold<int>(0, (a, r) => a + r.amountPaise);
    final left = paid - refunded;
    final res = await BottomSheetX.show<(int, String)>(
      context,
      title: 'Manual refund',
      builder: (_) => _RefundSheet(maxPaise: left),
    );
    if (res == null || !context.mounted) return;
    final ok = await adminAction(
      context,
      () => ref.read(adminRepositoryProvider).manualRefund(b.booking.id, res.$1, res.$2),
      '${Money.format(res.$1)} refunded',
    );
    if (ok) ref.invalidate(adminBookingProvider(bookingId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(adminBookingProvider(bookingId));
    final finance = ref.watch(sessionProvider).value?.isFinanceAdmin ?? false;
    return AdminPage(
      title: vm.value?.booking.code ?? 'Booking',
      subtitle: vm.value?.experienceTitle,
      backRoute: Routes.adminBookings,
      body: AsyncView<AdminBookingVm>(
        value: vm,
        onRetry: () => ref.invalidate(adminBookingProvider(bookingId)),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        builder: (context, b) {
          final bk = b.booking;
          final st = AdminBookingsScreen.status(bk.status);
          final money = AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text('Money', style: AppText.title),
                const SizedBox(height: AppSpacing.sm),
                KeyValueRow(label: '${bk.guests} × ${Money.format(bk.seatPricePaise)}${bk.isDeal ? ' (deal)' : ''}', value: Money.format(bk.subtotalPaise)),
                if (bk.promoDiscountPaise > 0)
                  KeyValueRow(label: 'Promo (${bk.promoFundedBy?.dbValue ?? 'platform'}-funded)', value: '−${Money.format(bk.promoDiscountPaise)}'),
                KeyValueRow(label: 'Customer paid', value: Money.format(bk.totalPaise), emphasis: true),
                if (bk.creditsUsedPaise > 0) KeyValueRow(label: 'Of which credits', value: Money.format(bk.creditsUsedPaise)),
                const Divider(color: AppColors.divider),
                KeyValueRow(label: 'Commission base', value: Money.format(bk.commissionBasePaise)),
                KeyValueRow(
                  label: bk.viaHostLink ? 'Payment fee (host’s link, no commission)' : 'Commission (${AdminCommissionScreen.scopeLabel(bk.commissionRule)})',
                  value: bk.viaHostLink ? Money.format(bk.commissionPaise) : '${Money.format(bk.commissionPaise)} at ${Money.formatBps(bk.commissionRateBps)}',
                ),
                KeyValueRow(
                  label: bk.viaHostLink ? 'GST on the payment fee' : 'GST on commission',
                  value: Money.format(bk.commissionBasePaise - bk.commissionPaise - bk.hostSharePaise),
                ),
                KeyValueRow(label: 'Host share', value: Money.format(bk.hostSharePaise)),
                KeyValueRow(
                  label: 'Platform net',
                  value: Money.format(b.platformNetPaise),
                  emphasis: true,
                  hint: b.platformNetPaise < 0 ? 'Loss-making booking' : null,
                ),
                Text('Rule version ${bk.commissionVersionId.substring(0, 8)}', style: AppText.caption),
              ],
            ),
          );
          final people = AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text('Booking', style: AppText.title),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: StatusPill(label: st.$1, color: st.$2),
                ),
                const SizedBox(height: AppSpacing.sm),
                KeyValueRow(label: 'Customer', value: b.customer.fullName),
                KeyValueRow(label: 'Phone', value: b.customer.phoneE164 ?? '—'),
                KeyValueRow(label: 'Host', value: b.hostName),
                KeyValueRow(label: 'Session', value: b.slotStart.dayTime),
                KeyValueRow(label: 'Booked', value: bk.createdAt.dayTime),
                if (bk.isSplit) const KeyValueRow(label: 'Split payment', value: 'Yes'),
                if (bk.cancelReason != null) KeyValueRow(label: 'Cancel reason', value: bk.cancelReason!),
                const SizedBox(height: AppSpacing.sm),
                AppButton.ghost(
                  label: 'Copy booking code',
                  icon: Icons.copy_rounded,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: bk.code));
                    Toast.show(context, 'Copied ${bk.code}');
                  },
                ),
              ],
            ),
          );
          return AdminBody(
            children: <Widget>[
              AdminGrid(minTileWidth: 380, children: <Widget>[people, money]),
              if (b.slot.cancelledAt != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                SettingsGroup(
                  title: 'Host cancellation',
                  children: <Widget>[
                    ToggleRow(
                      title: 'Excuse: official weather warning',
                      subtitle: b.slot.cancellationExcused
                          ? 'Doesn’t count against ${b.hostName}’s record.'
                          : 'Counts against ${b.hostName}’s record until excused. Cancelled ${b.slot.cancelledAt!.dayTime}.',
                      icon: Icons.thunderstorm_outlined,
                      value: b.slot.cancellationExcused,
                      onChanged: (v) async {
                        await adminAction(
                          context,
                          () => ref.read(adminRepositoryProvider).excuseCancellation(b.slot.id, v),
                          v ? 'Excused. It won’t count against the host.' : 'It counts again',
                        );
                        ref.invalidate(adminBookingProvider(bookingId));
                      },
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              SettingsGroup(
                title: 'Payments',
                children: <Widget>[
                  if (b.payments.isEmpty) const SettingsRow(title: 'No payments', icon: Icons.payments_outlined),
                  for (final p in b.payments)
                    SettingsRow(
                      title: '${Money.format(p.amountPaise)} · ${p.status.dbValue.replaceAll('_', ' ')}',
                      subtitle:
                          '${p.method?.dbValue.replaceAll('_', ' ') ?? 'method pending'} · ${p.gatewayPaymentId ?? p.gatewayOrderId} · ${p.createdAt.dayTime}${p.failureReason == null ? '' : ' · ${p.failureReason}'}',
                      icon: Icons.payments_outlined,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SettingsGroup(
                title: 'Refunds',
                children: <Widget>[
                  if (b.refunds.isEmpty) const SettingsRow(title: 'No refunds', icon: Icons.undo_rounded),
                  for (final r in b.refunds)
                    SettingsRow(
                      title: '${Money.format(r.amountPaise)}${r.creditsReturnedPaise > 0 ? ' + ${Money.format(r.creditsReturnedPaise)} credits' : ''}',
                      subtitle: '${r.reason} · ${r.status.dbValue} · ${r.createdAt.dayTime}',
                      icon: Icons.undo_rounded,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (finance)
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton.secondary(label: 'Manual refund', icon: Icons.undo_rounded, expand: false, onPressed: () => _refund(context, ref, b)),
                )
              else
                const Text('Manual refunds need the finance admin role.', style: AppText.caption),
            ],
          );
        },
      ),
    );
  }
}

class _RefundSheet extends StatefulWidget {
  const _RefundSheet({required this.maxPaise});

  final int maxPaise;

  @override
  State<_RefundSheet> createState() => _RefundSheetState();
}

class _RefundSheetState extends State<_RefundSheet> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paise = (int.tryParse(_amount.text) ?? 0) * 100;
    final valid = paise > 0 && paise <= widget.maxPaise && _reason.text.trim().length >= 3;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Up to ${Money.format(widget.maxPaise)} can be refunded to the original payment method.', style: AppText.smallMuted),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Amount (₹)',
              controller: _amount,
              prefixText: '₹ ',
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              helper: paise > widget.maxPaise ? 'More than what’s left to refund' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Reason', controller: _reason, onChanged: (_) => setState(() {})),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: valid ? 'Refund ${Money.format(paise)}' : 'Refund',
              onPressed: valid ? () => Navigator.of(context).pop((paise, _reason.text.trim())) : null,
            ),
          ],
        ),
      ),
    );
  }
}
