import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/iterable_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/booking_labels.dart';
import '../common/booking_widgets.dart';
import '../common/customer_providers.dart';

/// Where the money is after a booking was cancelled.
class BookingCancelledScreen extends ConsumerWidget {
  const BookingCancelledScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider(code));
    final vm = booking.value;
    final refunded = vm != null && vm.refunds.isNotEmpty;
    return AppScaffold(
      topBar: TopBar(
        title: vm == null || refunded ? 'Refund on its way' : 'Booking cancelled',
        kicker: 'Booking $code · cancelled',
        subtitle: vm == null ? null : '${vm.experience.title} · ${vm.slot.startsAt.dayMonth}',
        fallbackRoute: Routes.trips,
      ),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(code)),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        isEmpty: (b) => b == null || !b.booking.status.isCancelledLike,
        empty: EmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'Nothing cancelled here',
          message: 'This booking isn’t cancelled, or belongs to another account.',
          actionLabel: 'My trips',
          onAction: () => context.go(Routes.trips),
        ),
        builder: (context, vm) => _Body(vm: vm!),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.vm});

  final BookingDetailVm vm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = vm.booking;
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
    final me = ref.watch(sessionProvider).value?.userId;
    final refunds = vm.refunds;
    final cash = refunds.fold<int>(0, (a, r) => a + r.amountPaise);
    final credits = refunds.fold<int>(0, (a, r) => a + r.creditsReturnedPaise);
    final cashRefunds = refunds.where((r) => r.amountPaise > 0).toList();
    final sent = cashRefunds.every((r) => r.status == RefundStatus.processed);
    final sentAt = cashRefunds.map((r) => r.processedAt).nonNulls.fold<DateTime?>(null, (a, t) => a == null || t.isAfter(a) ? t : a);
    final at = b.cancelledAt ?? b.updatedAt;
    String when(DateTime t) => t.isSameIstDay(now) ? 'Today, ${t.time}' : t.dayTime;
    const gap = SizedBox(height: AppSpacing.md);

    // One line per person and method.
    final rows = <(String, int)>[
      for (final r in cashRefunds)
        () {
          final p = vm.payments.where((p) => p.id == r.paymentId).firstOrNull;
          final share = vm.shares.where((s) => s.id == p?.shareId).firstOrNull;
          final userId = share == null ? b.userId : share.payerUserId;
          final name = userId != null && userId == me ? 'You' : (share?.payerName ?? vm.guests.where((g) => g.isOrganiser).first.name).firstName;
          return (p?.method == null ? name : '$name · ${_method(p!.method!)}', r.amountPaise);
        }(),
      if (credits > 0) ('Credits returned', credits),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          maxWidth: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (rows.isEmpty)
                InfoNote(
                  b.status == BookingStatus.expired
                      ? 'The seats were released before anyone was charged.'
                      : 'It was cancelled less than ${CancellationPolicy.window(b.cancellationHours)} before the start, so there’s no refund.',
                )
              else ...<Widget>[
                AppCard(
                  pop: true,
                  color: AppColors.greenLight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(cash + credits >= b.totalPaise ? 'FULL REFUND' : 'REFUND', style: AppText.overline.copyWith(color: AppColors.greenText)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(Money.format(cash + credits), style: AppText.hero),
                      ),
                      Text(
                        rows.length > 1 ? 'Each person gets back what they paid, to the same UPI or card.' : 'It goes back to the same UPI or card.',
                        style: AppText.small,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Column(
                    children: <Widget>[
                      _Step(done: true, title: 'Cancelled', detail: '${when(at)} · seats released'),
                      _Step(
                        done: sent,
                        title: sent ? 'Refunds sent to banks' : 'Sending refunds to banks',
                        detail: sent && sentAt != null
                            ? '${when(sentAt)} · ${cashRefunds.length} ${cashRefunds.length == 1 ? 'refund' : 'refunds'}'
                            : 'This takes a few seconds',
                      ),
                      const _Step(done: false, last: true, title: 'Money back in accounts', detail: 'UPI usually instant · cards 5 to 7 working days'),
                    ],
                  ),
                ),
                gap,
                AppCard(
                  child: Column(
                    children: <Widget>[for (final (label, amount) in rows) KeyValueRow(label: label, value: Money.format(amount))],
                  ),
                ),
                if (vm.promoCode != null && b.userId == me) ...<Widget>[
                  gap,
                  SunNote(
                    icon: Icons.auto_awesome_rounded,
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text('Your ${vm.promoCode} code can be used again.', style: AppText.small),
                        AppButton.ghost(label: 'Promo codes', size: AppButtonSize.small, onPressed: () => context.push(Routes.promoCodes)),
                      ],
                    ),
                  ),
                ],
              ],
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: 'Find another plan', onPressed: () => context.go(Routes.explore)),
              gap,
              AppButton.secondary(label: rows.isEmpty ? 'Get help' : 'Refund not showing up?', onPressed: () => context.push(Routes.help)),
            ],
          ),
        ),
      ],
    );
  }

  static String _method(PaymentMethodType t) => switch (t) {
    PaymentMethodType.upiApp || PaymentMethodType.upiId => 'UPI',
    PaymentMethodType.card => 'card',
    PaymentMethodType.netbanking => 'netbanking',
    PaymentMethodType.wallet => 'wallet',
  };
}

class _Step extends StatelessWidget {
  const _Step({required this.done, required this.title, required this.detail, this.last = false});

  final bool done;
  final String title;
  final String detail;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Column(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: done ? AppColors.green : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(width: AppSizes.outline),
                ),
                child: done ? const Icon(Icons.check_rounded, size: AppSizes.iconSm, color: AppColors.onInk) : null,
              ),
              if (!last) Expanded(child: Container(width: 2, color: AppColors.line)),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppText.title),
                  Text(detail, style: AppText.caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
