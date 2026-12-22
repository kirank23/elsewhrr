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
import '../../domain/refunds/refund_calculator.dart';
import '../../domain/trip_reminder.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/booking_labels.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import '../common/payment_flow.dart';
import '../common/trip.dart';
import '../money/invoice_pdf.dart';

class ManageBookingScreen extends ConsumerWidget {
  const ManageBookingScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(bookingProvider(code)).value;
    return AppScaffold(
      topBar: TopBar(
        title: 'Manage your plan',
        highlight: 'plan',
        kicker: 'Booking $code',
        subtitle: vm == null
            ? null
            : '${vm.experience.title} · ${vm.slot.startsAt.dayTime}',
        fallbackRoute: Routes.trips,
      ),
      body: BookingDetailPane(code: code, showTitle: false),
    );
  }
}

/// The body of Manage booking, also used as the detail pane of My trips on
/// tablets.
class BookingDetailPane extends ConsumerWidget {
  const BookingDetailPane({
    super.key,
    required this.code,
    this.showTitle = true,
  });

  final String code;

  /// Off when the page header already names the experience.
  final bool showTitle;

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
      builder: (context, vm) => _Detail(vm: vm!, showTitle: showTitle),
    );
  }
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.vm, required this.showTitle});

  final BookingDetailVm vm;
  final bool showTitle;

  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  bool _busy = false;
  String? _reason;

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

  Future<void> _cancel(RefundQuote quote) => _withBusy(() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Cancel this booking?',
      message: quote.totalPaise > 0
          ? 'Your seats go back on sale and ${Money.format(quote.totalPaise)} is refunded. You can’t undo this.'
          : 'Your seats go back on sale. You can’t undo this.',
      confirmLabel: 'Cancel',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!ok || !mounted) return;
    await _cancelNow(_reason ?? 'Cancelled by guest');
  });

  Future<void> _cancelNow(String reason) async {
    final r = await ref
        .read(bookingRepositoryProvider)
        .cancel(b.id, reason: reason);
    if (!mounted) return;
    r.fold(
      (_) => context.go(Routes.bookingCancelled(b.code)),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  Future<void> _move(HostOfferVm offer) => _withBusy(() async {
    final r = await ref.read(bookingRepositoryProvider).acceptOffer(b.id);
    if (!mounted) return;
    r.fold(
      (_) => Toast.show(
        context,
        'You’re moved to ${offer.slot.startsAt.dayTime}.',
        kind: ToastKind.success,
      ),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  });

  Future<void> _takeRefund() => _withBusy(() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Take the refund?',
      message: 'You get everything back, plus a ₹200 credit. Your booking ends here.',
      confirmLabel: 'Take the refund',
      cancelLabel: 'Not yet',
    );
    if (ok && mounted) await _cancelNow('Host cancelled');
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
      message:
          'New total ${Money.format(quote.newTotalPaise)}. You’ll get ${Money.format(quote.totalPaise)} back.$lost',
      confirmLabel: 'Remove guests',
    );
    if (!ok || !mounted) return;
    final r = await repo.reduceGuests(b.id, picked);
    if (!mounted) return;
    r.fold(
      (q) => Toast.show(
        context,
        'Updated. ${Money.format(q.totalPaise)} refund is on its way.',
        kind: ToastKind.success,
      ),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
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
      if (mounted)
        Toast.show(
          context,
          'Couldn’t open the invoice on this device.',
          kind: ToastKind.error,
        );
    }
  });

  Future<void> _message() => _withBusy(() async {
    final r = await ref
        .read(messagingRepositoryProvider)
        .threadForBooking(b.id);
    if (!mounted) return;
    r.fold(
      (id) => context.push(Routes.thread(id)),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  });

  Future<void> _whatsapp(bool on) => _withBusy(() async {
    final r = await ref
        .read(bookingRepositoryProvider)
        .setWhatsappReminder(b.id, on);
    if (mounted && !r.isOk)
      Toast.show(context, r.failureOrNull!.message, kind: ToastKind.error);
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
    final offer = vm.offer;
    final canChange =
        organiser &&
        status == BookingStatus.confirmed &&
        !started &&
        offer == null;
    final canMove = canChange && vm.canMove(now);
    final canCancel = vm.canCancel(now);
    final mine = vm.guests.any(
      (g) =>
          g.userId != null &&
          g.userId == ref.read(sessionProvider).value?.userId,
    );
    final replies = vm.host.responseMinutesAvg;
    final remindAt = TripReminder.at(vm.slot.startsAt, bookedAt: b.createdAt);
    const gap = SizedBox(height: AppSpacing.md);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.huge,
      ),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.showTitle) ...<Widget>[
                Text(vm.experience.title, style: AppText.h2),
                Text(
                  '${b.code} · ${vm.slot.startsAt.dayTime}',
                  style: AppText.bodyMuted,
                ),
                gap,
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: offer == null ? status.pill : offerPill,
              ),
              gap,
              if (offer != null) ...<Widget>[
                _OfferCard(
                  offer: offer,
                  organiser: organiser,
                  busy: _busy,
                  onMove: () => _move(offer),
                  onRefund: _takeRefund,
                ),
                gap,
              ],
              if (status == BookingStatus.confirmed &&
                  offer == null &&
                  !vm.slot.endsAt.isBefore(now) &&
                  mine) ...<Widget>[
                AppButton(
                  label: 'Open trip day',
                  icon: Icons.qr_code_2_rounded,
                  onPressed: () => context.push(Routes.tripDay(b.code)),
                ),
                gap,
              ],
              if (status == BookingStatus.pendingPayment &&
                  organiser) ...<Widget>[
                AppButton(
                  label: 'Complete payment',
                  loading: _busy,
                  onPressed: _busy ? null : _retryPayment,
                ),
                gap,
              ],
              if (status == BookingStatus.awaitingFriends) ...<Widget>[
                AppButton(
                  label: 'See who’s paid',
                  icon: Icons.groups_rounded,
                  variant: AppButtonVariant.sun,
                  onPressed: () => context.push(Routes.splitWaiting(b.code)),
                ),
                gap,
              ],
              if (status.isCancelledLike) ...<Widget>[
                AppButton(
                  label: vm.refunds.isEmpty
                      ? 'See what happened'
                      : 'Track the refund',
                  icon: Icons.currency_rupee_rounded,
                  onPressed: () =>
                      context.push(Routes.bookingCancelled(b.code)),
                ),
                gap,
              ],
              if (status == BookingStatus.completed &&
                  !vm.hasReview &&
                  organiser) ...<Widget>[
                AppButton(
                  label: 'Rate it${xpNote(ref, 30)}',
                  icon: Icons.star_rounded,
                  variant: AppButtonVariant.sun,
                  onPressed: () => context.push(Routes.writeReview(b.code)),
                ),
                gap,
              ],
              if (status == BookingStatus.completed &&
                  gameOn(ref, LaterGame.trivia)) ...<Widget>[
                AppButton.secondary(
                  label: 'Play trip trivia',
                  icon: Icons.quiz_rounded,
                  onPressed: () => context.push(Routes.trivia(b.code)),
                ),
                gap,
              ],
              _price(status),
              gap,
              if (remindAt != null &&
                  canChange &&
                  remindAt.isAfter(now)) ...<Widget>[
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ToggleRow(
                    title: 'Remind me on WhatsApp',
                    subtitle: remindAt.shortTime(now),
                    value: b.whatsappReminder,
                    onChanged: _busy ? null : _whatsapp,
                  ),
                ),
                gap,
              ],
              _Tiles(
                children: <Widget>[
                  if (canMove)
                    _Tile(
                      icon: Icons.event_rounded,
                      title: 'Change date',
                      detail: 'Free until ${vm.freeUntil.deadline(now)}',
                      onTap: () => context.push(Routes.changeDate(b.code)),
                    ),
                  if (upcoming &&
                      status == BookingStatus.confirmed &&
                      offer == null)
                    _Tile(
                      icon: Icons.event_available_rounded,
                      title: 'Add to calendar',
                      detail: vm.slot.startsAt.dayMonth,
                      onTap: () => addToCalendar(context, vm),
                    ),
                  if (organiser &&
                      !b.status.isOnHold &&
                      status != BookingStatus.expired)
                    _Tile(
                      icon: Icons.receipt_long_rounded,
                      title: 'Invoice',
                      detail: 'Download PDF',
                      onTap: _busy ? null : _invoice,
                    ),
                  if (!status.isCancelledLike)
                    _Tile(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Message ${vm.host.displayName.firstName}',
                      detail: replies == null
                          ? 'Ask your host'
                          : 'Usually replies in ${replies < 60 ? '$replies min' : '${(replies / 60).round()} h'}',
                      onTap: _busy ? null : _message,
                    ),
                  _Tile(
                    icon: Icons.help_outline_rounded,
                    title: 'Get help',
                    detail: 'Chat with support',
                    onTap: () => context.push(Routes.help),
                  ),
                  _Tile(
                    icon: Icons.explore_outlined,
                    title: 'The experience',
                    detail: vm.experience.meetingPointName,
                    onTap: () =>
                        context.push(Routes.experience(vm.experience.slug)),
                  ),
                ],
              ),
              gap,
              _Group(
                title: 'Guests',
                child: Column(
                  children: <Widget>[
                    for (final g in vm.guests)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          children: <Widget>[
                            Avatar(name: g.name, size: AppSizes.avatarSm + 4),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                g.isOrganiser
                                    ? '${g.name} (organiser)'
                                    : g.name,
                                style: AppText.body,
                              ),
                            ),
                            Text(switch (g.status) {
                              GuestStatus.checkedIn => 'Checked in',
                              GuestStatus.noShow => 'No-show',
                              GuestStatus.cancelled => 'Removed',
                              _ when status.isCancelledLike => 'Cancelled',
                              _ when status == BookingStatus.completed =>
                                'Went',
                              _
                                  when status ==
                                          BookingStatus.awaitingFriends &&
                                      vm.unpaidShares.any(
                                        (s) => s.payerName == g.name,
                                      ) =>
                                'Not paid yet',
                              _ => 'Going',
                            }, style: AppText.caption),
                          ],
                        ),
                      ),
                    if (canChange && canCancel && b.guests > 1)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppButton.ghost(
                          label: 'Remove guests',
                          icon: Icons.person_remove_rounded,
                          onPressed: _busy ? null : _reduceGuests,
                        ),
                      ),
                  ],
                ),
              ),
              if (upcoming && organiser && offer == null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                if (canCancel) _cancelCard(now) else _cancelClosed(now),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _price(BookingStatus status) {
    final me = ref.read(sessionProvider).value?.userId;
    final paidShares = vm.shares
        .where((s) => s.status == ShareStatus.paid)
        .toList();
    final myShare = paidShares
        .where((s) => s.payerUserId != null && s.payerUserId == me)
        .firstOrNull;
    final friendsPaid = paidShares.where((s) => s != myShare).length;
    final method = vm.payments
        .where(
          (p) =>
              p.shareId != null &&
              p.shareId == myShare?.id &&
              p.status != PaymentStatus.created,
        )
        .firstOrNull
        ?.method;
    final how = switch (method) {
      PaymentMethodType.upiApp || PaymentMethodType.upiId => ' by UPI',
      PaymentMethodType.card => ' by card',
      _ => '',
    };
    final settled =
        status == BookingStatus.confirmed || status == BookingStatus.completed;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KeyValueRow(
            label:
                '${Money.format(b.seatPricePaise)} × ${b.guests} ${b.guests == 1 ? 'guest' : 'guests'}',
            value: Money.format(b.subtotalPaise),
            hint: b.isDeal ? 'Deal price' : null,
          ),
          if (b.promoDiscountPaise > 0)
            KeyValueRow(
              label: 'Promo ${vm.promoCode ?? ''}'.trim(),
              value: '−${Money.format(b.promoDiscountPaise)}',
              valueColor: AppColors.green,
            ),
          KeyValueRow(
            label: settled ? 'Paid' : 'Total',
            value: Money.format(b.totalPaise),
            emphasis: true,
          ),
          if (b.creditsUsedPaise > 0)
            KeyValueRow(
              label: 'Paid with credits',
              value: Money.format(b.creditsUsedPaise),
            ),
          for (final r in vm.refunds)
            KeyValueRow(
              label: r.status == RefundStatus.processed
                  ? 'Refunded'
                  : 'Refund on its way',
              value: '−${Money.format(r.amountPaise + r.creditsReturnedPaise)}',
              valueColor: AppColors.green,
              hint: r.reason,
            ),
          if (b.isSplit && paidShares.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: <Widget>[
                AvatarStack(names: paidShares.map((s) => s.payerName).toList()),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    <String>[
                      if (myShare != null)
                        'You paid ${Money.format(myShare.amountPaise)}$how',
                      if (friendsPaid > 0)
                        '$friendsPaid ${friendsPaid == 1 ? 'friend' : 'friends'} paid',
                    ].join(' · '),
                    style: AppText.caption,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _cancelClosed(DateTime now) => InfoNote(
    '${b.allowCancellation ? 'The time to cancel ended ${vm.freeUntil.deadline(now)}.' : 'This host doesn’t allow cancellation.'} '
    'If something’s wrong, message ${vm.host.displayName.firstName} or get help above.',
  );

  Widget _cancelCard(DateTime now) {
    final quote = ref.watch(refundQuoteProvider(b));
    return AppCard(
      pop: true,
      child: AsyncView<RefundQuote>(
        value: quote,
        onRetry: () => ref.invalidate(refundQuoteProvider(b)),
        skeleton: const SizedBox(height: 120),
        builder: (context, q) {
          final back = q.totalPaise;
          final waiting =
              b.status == BookingStatus.awaitingFriends ||
              b.status == BookingStatus.pendingPayment;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: const Text('Cancel', style: AppText.h3),
              ),
              if (!waiting)
                Text(
                  CancellationPolicy.freeUntil(vm.freeUntil, now),
                  style: AppText.small.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              if (back > 0)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: <Widget>[
                    Text(Money.format(back), style: AppText.display),
                    Text(
                      q.payerRefunds.length > 1
                          ? 'back to everyone'
                          : 'back to you',
                      style: AppText.bodyMuted,
                    ),
                  ],
                ),
              Text(
                back > 0
                    ? '${q.payerRefunds.length > 1 ? 'Each person gets refunded to the UPI or card they paid with' : 'It goes back to the UPI or card you paid with'}'
                          '${q.creditsPaise > 0 ? ', and ${Money.format(q.creditsPaise)} comes back as credits' : ''}. Banks usually take a few working days.'
                    : waiting
                    ? 'You haven’t paid yet, so there’s nothing to refund.'
                    : 'Nothing was charged, so there’s nothing to refund.',
                style: AppText.smallMuted,
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text('Why? (optional)', style: AppText.title),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final r in const <String>[
                    'Plans changed',
                    'Weather',
                    'Booked by mistake',
                    'Other',
                  ])
                    AppChip(
                      label: r,
                      selected: _reason == r,
                      onTap: () =>
                          setState(() => _reason = _reason == r ? null : r),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: back > 0
                    ? 'Cancel and refund ${Money.format(back)}'
                    : 'Cancel',
                variant: AppButtonVariant.danger,
                loading: _busy,
                onPressed: _busy ? null : () => _cancel(q),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The host cancelled and offers another date: move for free or take it all
/// back.
class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.organiser,
    required this.busy,
    required this.onMove,
    required this.onRefund,
  });

  final HostOfferVm offer;
  final bool organiser;
  final bool busy;
  final VoidCallback onMove;
  final VoidCallback onRefund;

  @override
  Widget build(BuildContext context) => AppCard(
    pop: true,
    color: AppColors.sunLight,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('Your host cancelled this date', style: AppText.h3),
        Text('Reason: ${offer.reason}', style: AppText.small),
        const SizedBox(height: AppSpacing.md),
        Text(
          'They’ve kept your seats on ${offer.slot.startsAt.dayTime}. Move for free, or get everything back plus a ₹200 credit.',
          style: AppText.body,
        ),
        const SizedBox(height: AppSpacing.md),
        if (organiser) ...<Widget>[
          AppButton(
            label: 'Move for free',
            loading: busy,
            onPressed: busy ? null : onMove,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(
            label: 'Take the refund',
            onPressed: busy ? null : onRefund,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          '${organiser ? 'Choose' : 'The organiser chooses'} by ${offer.until.weekdayTime}. After that we refund everyone automatically.',
          style: AppText.caption,
        ),
      ],
    ),
  );
}

/// Two tiles per row, one on narrow screens with large text.
class _Tiles extends StatelessWidget {
  const _Tiles({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final per = c.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 250
            ? 1
            : 2;
        return Column(
          spacing: AppSpacing.md,
          children: <Widget>[
            for (var i = 0; i < children.length; i += per)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: <Widget>[
                    for (final t in children.skip(i).take(per))
                      Expanded(child: t),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      semanticLabel: '$title. $detail',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppIcon(icon, size: AppSizes.iconMd),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            style: AppText.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            detail,
            style: AppText.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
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
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.md,
          AppSpacing.xxl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'How many guests are still going?',
              style: AppText.bodyMuted,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (int i = 1; i < widget.current; i++)
                  AppChip(
                    label: '$i',
                    selected: _v == i,
                    onTap: () => setState(() => _v = i),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'See refund',
              onPressed: () => Navigator.of(context).pop(_v),
            ),
          ],
        ),
      ),
    );
  }
}
