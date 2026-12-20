import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../domain/payouts/payout_schedule.dart';
import '../../../domain/pricing/pricing_engine.dart';
import '../../../domain/refunds/cancellation_policy.dart';
import '../../../domain/refunds/refund_calculator.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/booking_repository.dart';
import '../mock_database.dart';
import 'booking_functions.dart';
import 'function_base.dart';
import 'refund_writer.dart';
import 'waitlist_functions.dart';

/// `change-date`, with `reschedule_options()` and `apply_reschedule()`.
/// A dearer session holds its seats until the difference is paid; the
/// booking only moves then.
class DateChangeFn extends MockFunction {
  DateChangeFn(super.backend, this.webhook);

  final PaymentWebhookFn webhook;

  @override
  String get name => 'change-date';

  /// Guests who are offered another date have this long to take it.
  static const Duration offerLasts = Duration(hours: 24);

  /// The offer ends this long before the new session, at the latest.
  static const Duration offerClosesBefore = Duration(hours: 2);

  static bool _waiting(BookingChange c) => c.appliedAt == null && c.holdExpiresAt != null && !c.byHost;

  static bool _offered(BookingChange c) => c.appliedAt == null && c.holdExpiresAt != null && c.byHost;

  /// The date a host offered instead of a session they cancelled.
  BookingChange? offerFor(String bookingId) => db.bookingChanges.firstWhere((c) => c.bookingId == bookingId && _offered(c));

  /// Holds seats on another session for a booking whose session is cancelled.
  /// Moving is free. No answer in time means a full refund.
  void offer(Booking b, String slotId, String reason) {
    final from = db.slots.require(b.slotId);
    final to = db.slots.require(slotId);
    final last = to.startsAt.subtract(offerClosesBefore);
    final until = now.add(offerLasts).isBefore(last) ? now.add(offerLasts) : last;
    db.slots.put(to.copyWith(seatsHeld: to.seatsHeld + b.guests));
    db.bookingChanges.put(
      BookingChange(
        id: Ids.uuid(),
        bookingId: b.id,
        fromSlotId: from.id,
        toSlotId: slotId,
        priceDiffPaise: 0,
        changedBy: backend.meIdOrNull,
        byHost: true,
        holdExpiresAt: until,
        createdAt: now,
      ),
    );
    notify(
      b.userId,
      NotificationType.trip,
      'Your host offered a new date',
      '${db.experiences.require(b.experienceId).title} on ${from.startsAt.dayTime} was cancelled: $reason. '
          'Move to ${to.startsAt.dayTime} for free, or take a full refund. Answer by ${until.dayTime}.',
      '/booking/${b.code}',
    );
  }

  void acceptOffer(Booking b) {
    final c = offerFor(b.id);
    final to = c == null ? null : db.slots.require(c.toSlotId);
    if (c == null || !c.holdExpiresAt!.isAfter(now) || to!.status == SlotStatus.cancelled) {
      throw const AppFailure.conflict('This offer has ended. You’ll get a full refund.', code: 'hold_expired');
    }
    _unhold(c);
    _move(b, c.copyWith(holdExpiresAt: null));
  }

  /// They said no, or didn't answer in time.
  void refundOffer(String bookingId) {
    final c = offerFor(bookingId);
    if (c == null) return;
    _unhold(c);
    db.bookingChanges.put(c.copyWith(holdExpiresAt: null));
    HostCancelSessionFn(backend, webhook).refund(db.bookings.require(bookingId), db.slots.require(c.fromSlotId).cancelReason ?? 'Session cancelled');
    WaitlistFn(backend).offer(c.toSlotId);
  }

  BookingChange? waitingFor(String bookingId) => db.bookingChanges.firstWhere((c) => c.bookingId == bookingId && _waiting(c));

  /// Open sessions with room for everyone. Empty when the booking can't move
  /// any more.
  List<RescheduleOption> options(Booking b) {
    final e = db.experiences.require(b.experienceId);
    final from = db.slots.require(b.slotId);
    if (offerFor(b.id) != null) return const <RescheduleOption>[];
    final used = db.bookingChanges.where((c) => c.bookingId == b.id && c.appliedAt != null && !c.byHost).length;
    if (b.status != BookingStatus.confirmed ||
        !CancellationPolicy.isOpen(allowed: b.allowDateChange, startsAt: from.startsAt, hours: b.cancellationHours, now: now) ||
        used >= backend.configInt('max_date_changes_per_booking', 2)) {
      return const <RescheduleOption>[];
    }
    final held = waitingFor(b.id);
    return <RescheduleOption>[
      for (final s in backend.upcomingSlots(b.experienceId))
        if (s.slot.id != b.slotId &&
            s.slot.status == SlotStatus.open &&
            s.slot.startsAt.isAfter(now.add(const Duration(hours: 2))) &&
            s.slot.capacity - s.slot.seatsBooked - s.slot.seatsHeld + (held?.toSlotId == s.slot.id ? b.guests : 0) >= b.guests)
          RescheduleOption(
            slot: s,
            seatPricePaise: s.deal?.dealPricePaise ?? e.pricePaise,
            priceDiffPaise: ((s.deal?.dealPricePaise ?? e.pricePaise) - b.seatPricePaise) * b.guests,
          ),
    ].take(20).toList();
  }

  DateChangeResult call(Booking b, String slotId, int expectedDiffPaise) {
    final all = options(b);
    if (all.isEmpty) throw const AppFailure.conflict('This booking can’t move any more. Message your host.', code: 'no_change_left');
    final o = all.where((o) => o.slot.slot.id == slotId).firstOrNull;
    if (o == null) throw const AppFailure.conflict('That session just filled up. Pick another one.', code: 'options_changed');
    if (o.priceDiffPaise != expectedDiffPaise) throw const AppFailure.conflict('The price just changed. Check it and try again.', code: 'options_changed');
    release(b.id);
    final change = BookingChange(
      id: Ids.uuid(),
      bookingId: b.id,
      fromSlotId: b.slotId,
      toSlotId: slotId,
      priceDiffPaise: o.priceDiffPaise,
      changedBy: b.userId,
      createdAt: now,
    );
    if (o.priceDiffPaise <= 0) {
      _move(b, change);
      return DateChangeResult(booking: db.bookings.require(b.id));
    }
    final until = now.add(Duration(minutes: backend.configInt('seat_hold_minutes', 15)));
    final to = db.slots.require(slotId);
    db.slots.put(to.copyWith(seatsHeld: to.seatsHeld + b.guests));
    return DateChangeResult(
      booking: b,
      order: orderFor(change.copyWith(holdExpiresAt: until)),
    );
  }

  /// A payment order for the difference (again, when the first one failed).
  GatewayOrder orderFor(BookingChange c) {
    if (c.appliedAt != null || c.holdExpiresAt == null || !c.holdExpiresAt!.isAfter(now)) {
      throw const AppFailure.conflict('We’re no longer holding those seats. Pick a date again.', code: 'hold_expired');
    }
    final b = db.bookings.require(c.bookingId);
    final p = Payment(id: Ids.uuid(), bookingId: b.id, gatewayOrderId: Ids.gateway('order'), amountPaise: c.priceDiffPaise, createdAt: now);
    db.payments.put(p);
    db.bookingChanges.put(c.copyWith(paymentId: p.id));
    return GatewayOrder(
      orderId: p.gatewayOrderId,
      bookingId: b.id,
      bookingCode: b.code,
      amountPaise: p.amountPaise,
      description: 'Date change · ${db.experiences.require(b.experienceId).title}',
      holdExpiresAt: c.holdExpiresAt,
    );
  }

  /// The difference was paid. False if the new session is gone.
  bool finish(BookingChange c, Payment p) {
    final to = db.slots.require(c.toSlotId);
    if (to.status != SlotStatus.open || !to.startsAt.isAfter(now)) {
      release(c.bookingId);
      return false;
    }
    _unhold(c);
    _move(db.bookings.require(c.bookingId), c.copyWith(paymentId: p.id, holdExpiresAt: null));
    return true;
  }

  void _unhold(BookingChange c) {
    final to = db.slots.require(c.toSlotId);
    final guests = db.bookings.require(c.bookingId).guests;
    db.slots.put(to.copyWith(seatsHeld: (to.seatsHeld - guests).clamp(0, to.capacity)));
  }

  /// Lets go of seats held for a change that was never paid for.
  void release(String bookingId) {
    final c = waitingFor(bookingId);
    if (c == null) return;
    _unhold(c);
    db.bookingChanges.put(c.copyWith(holdExpiresAt: null));
    WaitlistFn(backend).offer(c.toSlotId);
  }

  bool _over(BookingChange c) => _waiting(c) && !c.holdExpiresAt!.isAfter(now);

  bool _offerOver(BookingChange c) => _offered(c) && !c.holdExpiresAt!.isAfter(now);

  bool get hasExpired => db.bookingChanges.firstWhere((c) => _over(c) || _offerOver(c)) != null;

  void expire() {
    for (final c in db.bookingChanges.where(_over)) {
      release(c.bookingId);
    }
    for (final c in db.bookingChanges.where(_offerOver)) {
      refundOffer(c.bookingId);
    }
  }

  void _move(Booking b, BookingChange c) {
    final e = db.experiences.require(b.experienceId);
    final from = db.slots.require(c.fromSlotId);
    db.slots.put(
      from.copyWith(seatsBooked: (from.seatsBooked - b.guests).clamp(0, from.capacity), status: from.status == SlotStatus.full ? SlotStatus.open : from.status),
    );
    final to = db.slots.require(c.toSlotId);
    final booked = to.seatsBooked + b.guests;
    db.slots.put(to.copyWith(seatsBooked: booked, status: booked + to.seatsHeld >= to.capacity ? SlotStatus.full : to.status));
    final diff = c.priceDiffPaise;
    if (diff < 0) {
      final writer = RefundWriter(this);
      writer.apply(
        b,
        RefundCalculator.shareOut(payers: writer.payersOf(b), amountPaise: -diff, reason: 'Moved to a cheaper session'),
        webhook,
        reason: 'Moved to a cheaper session',
      );
    }
    // The discount and the commission rate stay as booked.
    final seat = b.seatPricePaise + diff ~/ b.guests;
    final subtotal = seat * b.guests;
    final total = b.totalPaise + diff;
    final base = PricingEngine.commissionBase(subtotal: subtotal, total: total, promoFundedBy: b.promoFundedBy);
    final commission = PricingEngine.commission(base, b.commissionRateBps);
    db.bookings.put(
      b.copyWith(
        slotId: to.id,
        seatPricePaise: seat,
        isDeal: backend.activeDeal(to.id) != null,
        subtotalPaise: subtotal,
        totalPaise: total,
        commissionBasePaise: base,
        commissionPaise: commission,
        hostSharePaise: PricingEngine.hostShare(base, commission),
        updatedAt: now,
      ),
    );
    db.bookingChanges.put(c.copyWith(appliedAt: now));
    final payout = db.payouts.firstWhere((p) => p.bookingId == b.id);
    if (payout != null) {
      db.payouts.put(
        payout.copyWith(
          amountPaise: PricingEngine.hostShare(base, commission),
          releaseAt: PayoutSchedule.releaseAt(to.endsAt, waitHours: backend.configInt('payout_release_hours', 24)),
        ),
      );
    }
    for (final g in db.bookingGuests.where((g) => g.bookingId == b.id && g.status == GuestStatus.booked && g.userId != null)) {
      notify(g.userId!, NotificationType.trip, 'Date changed', '${e.title} is now ${to.startsAt.dayTime}.', '/booking/${b.code}');
    }
    notify(
      db.hosts.require(b.hostId).userId,
      NotificationType.host,
      'Booking moved',
      '${backend.displayName(b.userId)} moved ${b.guests} seat${b.guests == 1 ? '' : 's'} on ${e.title} to ${to.startsAt.dayTime}.',
      '/host',
    );
    WaitlistFn(backend).offer(from.id);
  }
}
