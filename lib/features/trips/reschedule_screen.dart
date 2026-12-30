import 'dart:async';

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
import '../common/booking_widgets.dart';
import '../common/customer_providers.dart';
import '../common/payment_flow.dart';

/// Moves a booking to another session, with the price difference up front.
class RescheduleScreen extends ConsumerStatefulWidget {
  const RescheduleScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends ConsumerState<RescheduleScreen> {
  /// Nothing is picked for them: the first date is often too close to cancel.
  String? _slotId;
  bool _busy = false;

  Future<void> _move(BookingDetailVm vm, RescheduleOption o) async {
    setState(() => _busy = true);
    final r = await ref.read(bookingRepositoryProvider).changeDate(vm.booking.id, o.slot.slot.id, priceDiffPaise: o.priceDiffPaise);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      Toast.show(context, f.message, kind: ToastKind.error);
      ref.invalidate(rescheduleOptionsProvider(vm.booking));
    } else if (r.valueOrNull!.order case final order?) {
      await PaymentFlow.pay(context, ref, order);
    } else {
      Toast.show(
        context,
        'Moved to ${o.slot.slot.startsAt.dayTime}${o.priceDiffPaise < 0 ? '. ${Money.format(-o.priceDiffPaise)} is on its way back' : ''}',
        kind: ToastKind.success,
      );
      context.canPop() ? context.pop() : context.go(Routes.booking(widget.code));
      return;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _message(BookingDetailVm vm) async {
    final r = await ref.read(messagingRepositoryProvider).threadForBooking(vm.booking.id);
    if (!mounted) return;
    r.fold((id) => unawaited(context.push(Routes.thread(id))), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider(widget.code));
    final vm = booking.value;
    return AppScaffold(
      topBar: TopBar(
        title: 'Change date',
        kicker: 'Booking ${widget.code}',
        subtitle: vm == null ? null : 'Until ${vm.freeUntil.dayTime}. Same ${vm.booking.guests} ${vm.booking.guests == 1 ? 'guest' : 'guests'}.',
        fallbackRoute: Routes.booking(widget.code),
      ),
      body: AsyncView<BookingDetailVm?>(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(widget.code)),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        isEmpty: (b) => b == null,
        empty: const EmptyState(icon: Icons.receipt_long_rounded, title: 'Booking not found', message: 'It may belong to another account.'),
        builder: (context, vm) => AsyncView<List<RescheduleOption>>(
          value: ref.watch(rescheduleOptionsProvider(vm!.booking)),
          onRetry: () => ref.invalidate(rescheduleOptionsProvider(vm.booking)),
          skeleton: const SkeletonList(count: 4, withAvatar: false),
          isEmpty: (l) => l.isEmpty,
          empty: EmptyState(
            icon: Icons.event_busy_rounded,
            title: 'This booking can’t move',
            message: 'There’s no other session with room, it’s too close to the start, or the date has already changed twice. Your host may be able to help.',
            actionLabel: 'Message ${vm.host.displayName.firstName}',
            onAction: () => _message(vm),
          ),
          builder: (context, options) => _body(vm, options),
        ),
      ),
    );
  }

  Widget _body(BookingDetailVm vm, List<RescheduleOption> options) {
    final o = options.where((o) => o.slot.slot.id == _slotId).firstOrNull;
    final diff = o?.priceDiffPaise ?? 0;
    final friends = vm.guests.where((g) => !g.isOrganiser && g.userId != null && g.status == GuestStatus.booked).map((g) => g.name.firstName).toList();
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.xxl),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DashedBox(
                      color: AppColors.surface,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text('NOW', style: AppText.overline),
                              Text(
                                vm.slot.startsAt.dayTime,
                                style: AppText.title.copyWith(color: AppColors.muted, decoration: TextDecoration.lineThrough),
                              ),
                            ],
                          ),
                          const Sticker('No change fee', color: AppColors.greenLight, angle: AppTilt.stickerAlt),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const Text('MOVE TO', style: AppText.overline),
                    const SizedBox(height: AppSpacing.sm),
                    for (final x in options)
                      SessionOption(
                        title: x.slot.slot.startsAt.dayTime,
                        subtitle: '${x.slot.seatsLeft} seats left${x.slot.hasDeal ? ' · deal' : ''}',
                        selected: x.slot.slot.id == o?.slot.slot.id,
                        onTap: () => setState(() => _slotId = x.slot.slot.id),
                        trailing: Text(
                          x.priceDiffPaise == 0
                              ? 'SAME PRICE'
                              : x.priceDiffPaise < 0
                              ? '${Money.format(-x.priceDiffPaise)} BACK'
                              : '+${Money.format(x.priceDiffPaise)}',
                          style: AppText.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: x.priceDiffPaise == 0 ? AppColors.muted : (x.priceDiffPaise < 0 ? AppColors.green : AppColors.danger),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    if (o != null) ...<Widget>[
                      AppCard(
                        child: KeyValueRow(
                          label: diff == 0 ? 'No extra cost' : (diff < 0 ? 'Refunded to how you paid' : 'You pay the difference'),
                          value: diff == 0 ? Money.format(0) : (diff < 0 ? Money.format(-diff) : '+${Money.format(diff)}'),
                          valueColor: diff < 0 ? AppColors.green : null,
                          emphasis: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        CancellationPolicy.forSession(
                          o.slot.slot.startsAt,
                          vm.booking.cancellationHours,
                          ref.read(clockProvider).now(),
                          canCancel: vm.booking.allowCancellation,
                          canMove: vm.booking.allowDateChange,
                        ),
                        style: AppText.body,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    InfoNote(
                      '${friends.isEmpty ? '' : '${joinNames(friends)} ${friends.length == 1 ? 'gets' : 'get'} a notification with the new date. '}'
                      'Your discount and tickets move with the booking. You can change the date twice.',
                      icon: Icons.chat_bubble_outline_rounded,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        StickyBar(
          child: ContentWidth(
            child: AppButton(
              label: o == null
                  ? 'Pick a date'
                  : diff > 0
                  ? 'Pay ${Money.format(diff)} and move'
                  : 'Move my booking',
              variant: AppButtonVariant.sun,
              tall: true,
              loading: _busy,
              onPressed: _busy || o == null ? null : () => _move(vm, o),
            ),
          ),
        ),
      ],
    );
  }
}
