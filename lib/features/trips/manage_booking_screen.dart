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
import '../booking/booking_confirmed_screen.dart' show ShareLinksCard;
import '../common/booking_labels.dart';
import '../common/customer_providers.dart';
import '../common/payment_flow.dart';
import '../money/invoice_pdf.dart';

class ManageBookingScreen extends ConsumerWidget {
  const ManageBookingScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      topBar: TopBar(title: 'Booking $code', fallbackRoute: Routes.trips),
      body: BookingDetailPane(code: code),
    );
  }
}

/// The body of Manage booking, also used as the detail pane of My trips on
/// tablets.
class BookingDetailPane extends ConsumerWidget {
  const BookingDetailPane({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider(code));
    return AsyncView<BookingDetailVm?>(
      value: booking,
      onRetry: () => ref.invalidate(bookingProvider(code)),
      skeleton: const SkeletonList(count: 4, withAvatar: false),
      isEmpty: (b) => b == null,
      empty: EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'Booking not found',
        message: 'It may belong to another account.',
        actionLabel: 'My trips',
        onAction: () => context.go(Routes.trips),
      ),
      builder: (context, vm) => _Detail(vm: vm!),
    );
  }
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.vm});

  final BookingDetailVm vm;

  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  bool _busy = false;

  BookingDetailVm get vm => widget.vm;
  Booking get b => vm.booking;

  bool get _isOrganiser => b.userId == ref.read(sessionProvider).value?.userId;

  Future<void> _withBusy(Future<void> Function() f) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await f();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() => _withBusy(() async {
    final repo = ref.read(bookingRepositoryProvider);
    final q = await repo.refundQuote(b.id);
    if (!mounted) return;
    final quote = q.valueOrNull;
    if (quote == null) {
      Toast.show(context, q.failureOrNull!.message, kind: ToastKind.error);
      return;
    }
    final refundText = quote.eligible
        ? 'You’ll get ${Money.format(quote.totalPaise)} back'
              '${quote.creditsPaise > 0 ? ' (${Money.format(quote.cashPaise)} to your payment method, ${Money.format(quote.creditsPaise)} as credits)' : ' to your original payment method'}'
              '${vm.shares.length > 1 ? '. Friends get their own shares back' : ''}. Refunds take 5–7 working days.'
        : 'It’s less than ${vm.experience.cancellationHours} hours to the start, so this booking can’t be refunded.';
    final ok = await ConfirmDialog.show(
      context,
      title: 'Cancel this booking?',
      message: refundText,
      confirmLabel: 'Cancel booking',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final r = await repo.cancel(b.id, reason: 'Cancelled by guest');
    if (!mounted) return;
    r.fold(
      (q) => Toast.show(
        context,
        q.totalPaise > 0 ? 'Cancelled. ${Money.format(q.totalPaise)} refund is on its way.' : 'Booking cancelled.',
        kind: ToastKind.success,
      ),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  });

  Future<void> _reduceGuests() => _withBusy(() async {
    final picked = await BottomSheetX.show<int>(
      context,
      title: 'Remove guests',
      builder: (ctx) => _GuestCountPicker(current: b.guests),
    );
    if (picked == null || !mounted) return;
    final repo = ref.read(bookingRepositoryProvider);
    final q = await repo.refundQuote(b.id, newGuests: picked);
    if (!mounted) return;
    final quote = q.valueOrNull;
    if (quote == null) {
      Toast.show(context, q.failureOrNull!.message, kind: ToastKind.error);
      return;
    }
    final lost = quote.lostDiscountPaise > 0
        ? ' Your promo needs more guests, so ${Money.format(quote.lostDiscountPaise)} of discount is taken off the refund.'
        : '';
    final ok = await ConfirmDialog.show(
      context,
      title: 'Go down to $picked ${picked == 1 ? 'guest' : 'guests'}?',
      message: quote.eligible
          ? 'New total ${Money.format(quote.newTotalPaise)}. You’ll get ${Money.format(quote.totalPaise)} back.$lost'
          : 'It’s inside the cancellation window, so there’s no refund for removed guests.',
      confirmLabel: 'Remove guests',
    );
    if (!ok || !mounted) return;
    final r = await repo.reduceGuests(b.id, picked);
    if (!mounted) return;
    r.fold(
      (q) => Toast.show(context, 'Updated. ${Money.format(q.totalPaise)} refund is on its way.', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  });

  Future<void> _changeDate() => _withBusy(() async {
    final slotId = await BottomSheetX.show<String>(
      context,
      title: 'Change date',
      fullHeight: true,
      builder: (ctx) => _DatePicker(experienceId: vm.experience.id, currentSlotId: b.slotId, guests: b.guests),
    );
    if (slotId == null || !mounted) return;
    final r = await ref.read(bookingRepositoryProvider).changeDate(b.id, slotId);
    if (!mounted) return;
    r.fold((nb) => Toast.show(context, 'Moved. Same price, no fee.', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  });

  Future<void> _invoice() => _withBusy(() async {
    final r = await ref.read(bookingRepositoryProvider).invoice(b.id);
    if (!mounted) return;
    final inv = r.valueOrNull;
    if (inv == null) {
      Toast.show(context, r.failureOrNull!.message, kind: ToastKind.error);
      return;
    }
    try {
      await InvoicePdf.share(inv);
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t open the invoice on this device.', kind: ToastKind.error);
    }
  });

  Future<void> _message() => _withBusy(() async {
    final r = await ref.read(messagingRepositoryProvider).threadForBooking(b.id);
    if (!mounted) return;
    r.fold((id) => context.push(Routes.thread(id)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  });

  Future<void> _retryPayment() => _withBusy(() async {
    final r = await ref.read(bookingRepositoryProvider).retryOrder(b.id);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      Toast.show(context, f.message, kind: ToastKind.error);
      return;
    }
    await PaymentFlow.pay(context, ref, r.valueOrNull!);
  });

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
    final started = !vm.slot.startsAt.isAfter(now);
    final status = b.status;
    final organiser = _isOrganiser;
    final upcoming = status.isUpcomingLike && !started;
    final canChange = organiser && status == BookingStatus.confirmed && !started;
    final myGuest = vm.guests.where((g) => g.isOrganiser).firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppCard(
                onTap: () => context.push(Routes.experience(vm.experience.slug)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: AppRadii.mdR,
                      child: ExperienceImage(url: vm.coverImage, categoryId: vm.experience.categoryId, alt: vm.experience.title, height: 140),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    status.pill,
                    const SizedBox(height: AppSpacing.sm),
                    Text(vm.experience.title, style: AppText.h3),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(vm.slot.startsAt.dayTime, style: AppText.body),
                    Text('Hosted by ${vm.host.displayName} · ${vm.experience.meetingPointName}', style: AppText.caption),
                  ],
                ),
              ),
              if (status == BookingStatus.confirmed && !vm.slot.endsAt.isBefore(now) && myGuest != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                AppButton(label: 'Open trip day', icon: Icons.qr_code_2_rounded, onPressed: () => context.push(Routes.tripDay(b.code))),
              ],
              if (status == BookingStatus.pendingPayment && organiser) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                AppButton(label: 'Complete payment', loading: _busy, onPressed: _busy ? null : _retryPayment),
              ],
              if (status == BookingStatus.awaitingFriends) ...<Widget>[const SizedBox(height: AppSpacing.md), ShareLinksCard(vm: vm)],
              if (status == BookingStatus.completed && !vm.hasReview && organiser) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Rate it · +30 XP',
                  icon: Icons.star_rounded,
                  variant: AppButtonVariant.sun,
                  onPressed: () => context.push(Routes.writeReview(b.code)),
                ),
              ],
              if (status == BookingStatus.completed) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                AppButton.secondary(label: 'Play trip trivia', icon: Icons.quiz_rounded, onPressed: () => context.push(Routes.trivia(b.code))),
              ],
              const SizedBox(height: AppSpacing.xl),
              _Group(
                title: 'Guests',
                child: Column(
                  children: <Widget>[
                    for (final g in vm.guests)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: Row(
                          children: <Widget>[
                            Avatar(name: g.name, size: AppSizes.avatarSm + 4),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: Text(g.isOrganiser ? '${g.name} (organiser)' : g.name, style: AppText.body)),
                            Text(switch (g.status) {
                              GuestStatus.checkedIn => 'Checked in',
                              GuestStatus.noShow => 'No-show',
                              GuestStatus.cancelled => 'Removed',
                              _ => 'Going',
                            }, style: AppText.caption),
                          ],
                        ),
                      ),
                    if (canChange && b.guests > 1)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppButton.ghost(label: 'Remove guests', icon: Icons.person_remove_rounded, onPressed: _busy ? null : _reduceGuests),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _Group(
                title: 'Price details',
                child: Column(
                  children: <Widget>[
                    KeyValueRow(
                      label: '${Money.format(b.seatPricePaise)} × ${b.guests}',
                      value: Money.format(b.subtotalPaise),
                      hint: b.isDeal ? 'Deal price' : null,
                    ),
                    if (b.promoDiscountPaise > 0)
                      KeyValueRow(label: 'Promo ${vm.promoCode ?? ''}'.trim(), value: '−${Money.format(b.promoDiscountPaise)}', valueColor: AppColors.success),
                    KeyValueRow(label: 'Total', value: Money.format(b.totalPaise), emphasis: true),
                    if (b.creditsUsedPaise > 0) KeyValueRow(label: 'Paid with credits', value: Money.format(b.creditsUsedPaise)),
                    if (b.isSplit)
                      for (final s in vm.shares) KeyValueRow(label: '${s.payerName}’s share', value: '${Money.format(s.amountPaise)} · ${s.status.name}'),
                    for (final r in vm.refunds)
                      KeyValueRow(
                        label: 'Refund ${r.status == RefundStatus.processed ? 'processed' : 'pending'}',
                        value: '−${Money.format(r.amountPaise + r.creditsReturnedPaise)}',
                        valueColor: AppColors.success,
                        hint: r.reason,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              RowGroup(
                children: <Widget>[
                  if (!status.isCancelledLike) SettingsRow(title: 'Message host', icon: Icons.chat_bubble_outline_rounded, onTap: _busy ? null : _message),
                  if (canChange)
                    SettingsRow(title: 'Change date', subtitle: 'Free, same price', icon: Icons.event_repeat_rounded, onTap: _busy ? null : _changeDate),
                  if (b.status != BookingStatus.pendingPayment && b.status != BookingStatus.expired)
                    SettingsRow(title: 'Invoice (PDF)', icon: Icons.receipt_long_rounded, onTap: _busy ? null : _invoice),
                  SettingsRow(title: 'Get help with this booking', icon: Icons.support_agent_rounded, onTap: () => context.push(Routes.help)),
                  if (upcoming && organiser)
                    SettingsRow(title: 'Cancel booking', icon: Icons.cancel_outlined, destructive: true, onTap: _busy ? null : _cancel),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Free cancellation until ${vm.slot.startsAt.subtract(Duration(hours: vm.experience.cancellationHours)).dayTime}.',
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: Text(title, style: AppText.title)),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _GuestCountPicker extends StatefulWidget {
  const _GuestCountPicker({required this.current});

  final int current;

  @override
  State<_GuestCountPicker> createState() => _GuestCountPickerState();
}

class _GuestCountPickerState extends State<_GuestCountPicker> {
  late int _v = widget.current - 1;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('How many guests are still going?', style: AppText.bodyMuted),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[for (int i = 1; i < widget.current; i++) AppChip(label: '$i', selected: _v == i, onTap: () => setState(() => _v = i))],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: 'See refund', onPressed: () => Navigator.of(context).pop(_v)),
          ],
        ),
      ),
    );
  }
}

class _DatePicker extends ConsumerWidget {
  const _DatePicker({required this.experienceId, required this.currentSlotId, required this.guests});

  final String experienceId;
  final String currentSlotId;
  final int guests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(slotsProvider(experienceId));
    final now = ref.read(clockProvider).now();
    return AsyncView<List<SlotVm>>(
      value: slots,
      onRetry: () => ref.invalidate(slotsProvider(experienceId)),
      skeleton: const SkeletonList(count: 4, withAvatar: false),
      builder: (context, list) {
        final options = list
            .where((s) => s.slot.id != currentSlotId && s.slot.startsAt.isAfter(now) && s.slot.status == SlotStatus.open && s.seatsLeft >= guests)
            .toList();
        if (options.isEmpty) {
          return const EmptyState(
            icon: Icons.event_busy_rounded,
            title: 'No other dates with room',
            message: 'Try again later, or cancel for a refund if you can’t make it.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
              child: Text('You keep the price you paid. No fee.', style: AppText.smallMuted),
            ),
            for (final s in options)
              SettingsRow(
                title: s.slot.startsAt.dayTime,
                subtitle: '${s.seatsLeft} seats left',
                icon: Icons.event_available_rounded,
                onTap: () => Navigator.of(context).pop(s.slot.id),
              ),
          ],
        );
      },
    );
  }
}
