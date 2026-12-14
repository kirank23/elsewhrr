import 'dart:async';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/result.dart';
import '../../../domain/commission/commission_resolver.dart';
import '../../../domain/credits/credit_allocator.dart';
import '../../../domain/pricing/pricing_engine.dart';
import '../../../domain/promos/promo_validator.dart';
import '../../../domain/refunds/refund_calculator.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/booking_repository.dart';
import '../../repositories/payment_gateway.dart';
import '../mock_database.dart';
import 'function_base.dart';

/// `validate-promo`
class ValidatePromoFn extends MockFunction {
  ValidatePromoFn(super.backend);

  @override
  String get name => 'validate-promo';

  PromoCheck call({required String userId, required String code, required Slot slot, required int guests, DateTime? at}) {
    final t = at ?? now;
    final e = db.experiences.require(slot.experienceId);
    final promo = db.promoCodes.firstWhere((p) => p.code.toUpperCase() == code.trim().toUpperCase());
    final deal = backend.activeDeal(slot.id, t);
    final seat = PricingEngine.seatPrice(e.pricePaise, deal, t);
    final priorBookings = db.bookings
        .where(
          (b) =>
              b.userId == userId && (b.status == BookingStatus.confirmed || b.status == BookingStatus.completed || b.status == BookingStatus.awaitingFriends),
        )
        .length;
    final redemptions = promo == null ? 0 : db.promoRedemptions.where((r) => r.promoCodeId == promo.id && r.userId == userId).length;
    return PromoValidator.validate(
      promo,
      PromoContext(
        now: t,
        subtotalPaise: seat * guests,
        guests: guests,
        cityId: e.cityId,
        categoryId: e.categoryId,
        isDeal: deal != null,
        userCompletedOrPaidBookings: priorBookings,
        userRedemptionsOfThisCode: redemptions,
      ),
    );
  }
}

/// `apply-credits`: how much of a share credits cover, oldest-expiring first.
class ApplyCreditsFn extends MockFunction {
  ApplyCreditsFn(super.backend);

  @override
  String get name => 'apply-credits';

  CreditAllocation call(String userId, int sharePaise) => CreditAllocator.allocate(backend.ledgerOf(userId), sharePaise, now);
}

/// `quote-price`: re-reads every price from the DB.
class QuotePriceFn extends MockFunction {
  QuotePriceFn(super.backend, this.validatePromo);

  final ValidatePromoFn validatePromo;

  @override
  String get name => 'quote-price';

  CheckoutQuote call(String userId, CheckoutRequest req, {DateTime? at}) {
    final t = at ?? now;
    final slot = db.slots.get(req.slotId);
    if (slot == null) throw const AppFailure.notFound('That session no longer exists.');
    final e = db.experiences.require(slot.experienceId);
    if (!slot.startsAt.isAfter(t) || slot.status == SlotStatus.cancelled) {
      throw const AppFailure.conflict('This session has already started or was cancelled.', code: 'slot_closed');
    }
    if (req.guests < 1 || req.guests > 20) throw const AppFailure.validation('Choose between 1 and 20 guests.');
    if (req.payers > req.guests) throw const AppFailure.validation('Each person paying needs a seat. Add more guests or fewer friends.');
    final vm = backend.slotVm(slot);
    final deal = backend.activeDeal(slot.id, t);
    PromoCheck? promo;
    if (req.promoCode != null && req.promoCode!.trim().isNotEmpty) {
      promo = validatePromo(userId: userId, code: req.promoCode!, slot: slot, guests: req.guests, at: t);
    }
    final host = db.hosts.require(e.hostId);
    final commission = CommissionResolver.resolve(
      rules: db.commissionRules.all,
      hostId: host.id,
      isStarHost: host.isStarHost,
      categoryId: e.categoryId,
      isDeal: deal != null,
      at: t,
    );
    if (commission == null) throw const AppFailure.server('Pricing is unavailable right now.');
    final credits = backend.creditBalance(userId);
    final quote = PricingEngine.quote(
      PricingInput(
        experiencePricePaise: e.pricePaise,
        guests: req.guests,
        at: t,
        deal: deal,
        promo: promo,
        payers: req.payers,
        organiserCreditsAvailablePaise: credits,
        useCredits: req.useCredits,
        commission: commission,
      ),
    );
    return CheckoutQuote(quote: quote, slot: vm, experience: e, creditsAvailablePaise: credits, promo: promo);
  }
}

/// `create-split-links`
class CreateSplitLinksFn extends MockFunction {
  CreateSplitLinksFn(super.backend);

  @override
  String get name => 'create-split-links';

  List<PaymentShare> call(Booking booking, List<(String name, String? userId)> payers, List<int> shares, int organiserCredits) {
    final out = <PaymentShare>[];
    for (int i = 0; i < payers.length; i++) {
      final (name, userId) = payers[i];
      final share = PaymentShare(
        id: Ids.uuid(),
        bookingId: booking.id,
        payerUserId: userId,
        payerName: name,
        amountPaise: shares[i],
        creditsUsedPaise: i == 0 ? organiserCredits : 0,
        paymentLinkUrl: i == 0 ? null : 'https://wanderture.in/pay/${Ids.token(12)}',
      );
      db.paymentShares.put(share);
      out.add(share);
    }
    return out;
  }
}

/// `create-order`: holds seats (15 min, or 120 min for split), creates the
/// booking, guests, shares and the gateway order.
class CreateOrderFn extends MockFunction {
  CreateOrderFn(super.backend, this.quotePrice, this.applyCredits, this.splitLinks, this.webhook);

  final QuotePriceFn quotePrice;
  final ApplyCreditsFn applyCredits;
  final CreateSplitLinksFn splitLinks;
  final PaymentWebhookFn webhook;

  @override
  String get name => 'create-order';

  Future<OrderResult> call(String userId, CheckoutRequest req) async {
    final q = quotePrice(userId, req);
    if (q.promo != null && !q.promo!.isOk) throw AppFailure.validation(q.promo!.message, code: q.promo!.failure!.code);
    if (q.slot.seatsLeft < req.guests) {
      throw AppFailure.conflict(
        q.slot.seatsLeft == 0 ? 'This session just sold out.' : 'Only ${q.slot.seatsLeft} seats left for this session.',
        code: 'not_enough_seats',
      );
    }
    final quote = q.quote;
    final split = req.payers > 1;
    final holdMinutes = split ? backend.configInt('split_hold_minutes', 120) : backend.configInt('seat_hold_minutes', 15);
    final me = db.profiles.require(userId);

    return db.transaction(() async {
      final slot = db.slots.require(req.slotId);
      db.slots.put(slot.copyWith(seatsHeld: slot.seatsHeld + req.guests));
      final booking = Booking(
        id: Ids.uuid(),
        code: _uniqueCode(),
        userId: userId,
        slotId: slot.id,
        experienceId: q.experience.id,
        hostId: q.experience.hostId,
        guests: req.guests,
        seatPricePaise: quote.seatPricePaise,
        isDeal: quote.isDeal,
        subtotalPaise: quote.subtotalPaise,
        promoCodeId: q.promo?.isOk ?? false ? db.promoCodes.firstWhere((p) => p.code.toUpperCase() == req.promoCode!.trim().toUpperCase())!.id : null,
        promoDiscountPaise: quote.promoDiscountPaise,
        promoFundedBy: quote.promoFundedBy,
        totalPaise: quote.totalPaise,
        creditsUsedPaise: quote.creditsUsedPaise,
        commissionBasePaise: quote.commissionBasePaise,
        commissionRateBps: quote.commissionRateBps,
        commissionRule: quote.commissionScope,
        commissionVersionId: quote.commissionRuleId,
        commissionPaise: quote.commissionPaise,
        hostSharePaise: quote.hostSharePaise,
        isSplit: split,
        holdExpiresAt: now.add(Duration(minutes: holdMinutes)),
        createdAt: now,
        updatedAt: now,
      );
      db.bookings.put(booking);

      // Guests: organiser, then friends, then named/unnamed extra guests.
      final friendNames = <(String, String?)>[
        for (final id in req.friendUserIds) (db.profiles.get(id)?.fullName ?? 'Friend', id),
        for (final n in req.friendNames) (n, null),
      ];
      final names = <(String, String?)>[(me.fullName, userId), ...friendNames];
      for (int i = names.length; i < req.guests; i++) {
        final extra = i - friendNames.length - 1;
        names.add((extra < req.guestNames.length ? req.guestNames[extra] : 'Guest ${i + 1}', null));
      }
      for (int i = 0; i < names.length; i++) {
        db.bookingGuests.put(
          BookingGuest(
            id: Ids.uuid(),
            bookingId: booking.id,
            userId: names[i].$2,
            name: names[i].$1,
            isOrganiser: i == 0,
            note: i == 0 ? req.note : null,
            qrToken: 'qr_${Ids.token(20)}',
          ),
        );
      }

      // Credits on the organiser's own share.
      if (quote.creditsUsedPaise > 0) {
        final alloc = applyCredits(userId, quote.creditsUsedPaise);
        db.creditLedger.put(
          CreditLedger(
            id: Ids.uuid(),
            userId: userId,
            amountPaise: -alloc.totalPaise,
            reason: CreditReason.bookingUse,
            bookingId: booking.id,
            note: 'Used on ${q.experience.title}',
            createdAt: now,
          ),
        );
      }

      PaymentShare? organiserShare;
      if (split) {
        final shares = splitLinks(booking, <(String, String?)>[(me.fullName, userId), ...friendNames], quote.shares, quote.creditsUsedPaise);
        organiserShare = shares.first;
      }

      final cash = quote.organiserCashPaise;
      if (cash <= 0) {
        // ₹0 share skips the gateway.
        if (organiserShare != null) db.paymentShares.put(organiserShare.copyWith(status: ShareStatus.paid, paidAt: now));
        await webhook.settle(booking.id);
        return OrderResult(booking: db.bookings.require(booking.id));
      }
      final payment = Payment(
        id: Ids.uuid(),
        bookingId: booking.id,
        shareId: organiserShare?.id,
        gatewayOrderId: Ids.gateway('order'),
        amountPaise: cash,
        createdAt: now,
      );
      db.payments.put(payment);
      return OrderResult(
        booking: booking,
        order: GatewayOrder(
          orderId: payment.gatewayOrderId,
          bookingId: booking.id,
          bookingCode: booking.code,
          amountPaise: cash,
          description: '${q.experience.title} · ${req.guests} guest${req.guests == 1 ? '' : 's'}',
          shareId: organiserShare?.id,
          holdExpiresAt: booking.holdExpiresAt,
        ),
      );
    });
  }

  String _uniqueCode() {
    var code = Ids.bookingCode();
    while (db.bookings.firstWhere((b) => b.code == code) != null) {
      code = Ids.bookingCode();
    }
    return code;
  }
}

/// `verify-payment`: records the gateway result; the webhook confirms.
class VerifyPaymentFn extends MockFunction {
  VerifyPaymentFn(super.backend, this.webhook);

  final PaymentWebhookFn webhook;

  /// Delays mirror the real gateway: captured ~800 ms, pending ~5 s.
  Duration capturedDelay = const Duration(milliseconds: 800);
  Duration pendingDelay = const Duration(seconds: 5);

  @override
  String get name => 'verify-payment';

  Future<void> call(GatewayOrder order, PaymentOutcome outcome) async {
    final payment = db.payments.firstWhere((p) => p.gatewayOrderId == order.orderId);
    if (payment == null) throw const AppFailure.notFound('We couldn’t find that payment.');
    final method = outcome.method == null
        ? null
        : PaymentMethodType.values.firstWhere((m) => m.dbValue == outcome.method, orElse: () => PaymentMethodType.upiApp);
    switch (outcome.kind) {
      case PaymentOutcomeKind.success:
        final payId = outcome.paymentId ?? Ids.gateway('pay');
        db.payments.put(payment.copyWith(gatewayPaymentId: payId, method: method, failureReason: null));
        unawaited(Future<void>.delayed(capturedDelay, () => webhook.handle(eventId: 'evt_$payId', type: 'payment.captured', orderId: order.orderId)));
      case PaymentOutcomeKind.pending:
        final payId = outcome.paymentId ?? Ids.gateway('pay');
        db.payments.put(payment.copyWith(gatewayPaymentId: payId, method: method));
        unawaited(Future<void>.delayed(pendingDelay, () => webhook.handle(eventId: 'evt_$payId', type: 'payment.captured', orderId: order.orderId)));
      case PaymentOutcomeKind.failure:
        db.payments.put(payment.copyWith(status: PaymentStatus.failed, method: method, failureReason: outcome.failureReason ?? 'Payment declined by bank'));
      case PaymentOutcomeKind.cancelled:
        break;
    }
  }
}

/// `payment-webhook`: idempotent by event id (webhook_events).
class PaymentWebhookFn extends MockFunction {
  PaymentWebhookFn(super.backend);

  @override
  String get name => 'payment-webhook';

  Future<bool> handle({required String eventId, required String type, String? orderId, String? refundId}) async {
    if (db.webhookEvents.contains(eventId)) return false;
    await db.transaction(() async {
      db.webhookEvents.put(WebhookEvent(id: eventId, type: type, payload: <String, dynamic>{'order_id': orderId, 'refund_id': refundId}, processedAt: now));
      switch (type) {
        case 'payment.captured':
          final p = db.payments.firstWhere((x) => x.gatewayOrderId == orderId);
          if (p == null || p.status == PaymentStatus.captured) return;
          db.payments.put(p.copyWith(status: PaymentStatus.captured, capturedAt: now, gatewayPaymentId: p.gatewayPaymentId ?? Ids.gateway('pay')));
          if (p.shareId == null) {
            // Organiser paid the rest of a split ("Pay remaining").
            for (final s in db.paymentShares.where((s) => s.bookingId == p.bookingId && s.status == ShareStatus.pending)) {
              db.paymentShares.put(s.copyWith(status: ShareStatus.paid, paidAt: now));
            }
          }
          if (p.shareId != null) {
            final s = db.paymentShares.get(p.shareId!);
            if (s != null) db.paymentShares.put(s.copyWith(status: ShareStatus.paid, paidAt: now));
            final b = db.bookings.require(p.bookingId);
            if (s != null && s.payerUserId != b.userId && s.paymentLinkUrl != null) {
              notify(
                b.userId,
                NotificationType.payment,
                '${s.payerName.split(' ').first} paid their share',
                '${s.payerName} paid ${Money.format(s.amountPaise)} for ${db.experiences.require(b.experienceId).title}.',
                '/booking/${b.code}',
              );
            }
          }
          await settle(p.bookingId);
        case 'refund.processed':
          final r = db.refunds.get(refundId!);
          if (r != null && r.status != RefundStatus.processed) {
            db.refunds.put(r.copyWith(status: RefundStatus.processed, processedAt: now, gatewayRefundId: r.gatewayRefundId ?? Ids.gateway('rfnd')));
          }
      }
    });
    return true;
  }

  /// Moves a booking forward once money arrives: confirmed when everyone has
  /// paid, else awaiting friends.
  Future<void> settle(String bookingId) async {
    final b = db.bookings.require(bookingId);
    if (b.status != BookingStatus.pendingPayment && b.status != BookingStatus.awaitingFriends) return;
    final shares = db.paymentShares.where((s) => s.bookingId == b.id);
    final organiserPaid = shares.isEmpty
        ? db.payments.where((p) => p.bookingId == b.id && p.status == PaymentStatus.captured).isNotEmpty || b.totalPaise - b.creditsUsedPaise <= 0
        : shares.any((s) => s.paymentLinkUrl == null && s.status == ShareStatus.paid);
    final allPaid = shares.isEmpty ? organiserPaid : shares.every((s) => s.status == ShareStatus.paid);
    final e = db.experiences.require(b.experienceId);
    final slot = db.slots.require(b.slotId);
    if (allPaid) {
      db.slots.put(slot.copyWith(seatsHeld: (slot.seatsHeld - b.guests).clamp(0, slot.capacity), seatsBooked: slot.seatsBooked + b.guests));
      final latest = db.slots.require(slot.id);
      if (latest.seatsBooked + latest.seatsHeld >= latest.capacity) db.slots.put(latest.copyWith(status: SlotStatus.full));
      db.bookings.put(b.copyWith(status: BookingStatus.confirmed, holdExpiresAt: null, updatedAt: now));
      db.payouts.put(
        Payout(
          id: Ids.uuid(),
          hostId: b.hostId,
          bookingId: b.id,
          amountPaise: b.hostSharePaise,
          releaseAt: slot.endsAt.add(Duration(hours: backend.configInt('payout_release_hours', 24))),
        ),
      );
      if (b.promoCodeId != null && db.promoRedemptions.firstWhere((r) => r.bookingId == b.id) == null) {
        db.promoRedemptions.put(
          PromoRedemption(id: Ids.uuid(), promoCodeId: b.promoCodeId!, userId: b.userId, bookingId: b.id, discountPaise: b.promoDiscountPaise, createdAt: now),
        );
        final promo = db.promoCodes.require(b.promoCodeId!);
        db.promoCodes.put(promo.copyWith(usedCount: promo.usedCount + 1));
      }
      notify(b.userId, NotificationType.trip, 'Booking confirmed', '${e.title}, ${slot.startsAt.dayTime}. Booking code ${b.code}.', '/booking/${b.code}');
      final host = db.hosts.require(b.hostId);
      notify(
        host.userId,
        NotificationType.host,
        'New booking: ${b.guests} guest${b.guests == 1 ? '' : 's'}',
        '${backend.displayName(b.userId)} booked ${e.title} for ${slot.startsAt.dayTime}.',
        '/host',
      );
      _notifyFriends(b, e);
    } else if (organiserPaid && b.status == BookingStatus.pendingPayment) {
      db.bookings.put(b.copyWith(status: BookingStatus.awaitingFriends, updatedAt: now));
      final pending = shares.where((s) => s.status == ShareStatus.pending).length;
      notify(
        b.userId,
        NotificationType.payment,
        'Waiting on $pending friend${pending == 1 ? '' : 's'}',
        'We’re holding your seats until ${b.holdExpiresAt!.time}. Share the links so everyone can pay.',
        '/booking/${b.code}',
      );
    }
  }

  void _notifyFriends(Booking b, Experience e) {
    for (final s in db.paymentShares.where((s) => s.bookingId == b.id && s.payerUserId != null && s.payerUserId != b.userId)) {
      notify(s.payerUserId!, NotificationType.trip, 'You’re going: ${e.title}', 'Everyone has paid. See you there!', '/booking/${b.code}');
    }
  }
}

/// Refund helper shared by cancellations and expiries.
class _RefundWriter {
  _RefundWriter(this.fn);

  final MockFunction fn;
  MockDatabase get db => fn.db;

  /// Writes refunds (pending → processed after 2 s) and returns credits.
  void apply(Booking b, RefundQuote quote, PaymentWebhookFn webhook, {String reason = 'Cancellation'}) {
    final now = fn.now;
    for (final r in quote.payerRefunds) {
      if (r.cashPaise > 0) {
        final payment = db.payments.firstWhere(
          (p) => p.bookingId == b.id && p.status == PaymentStatus.captured && (r.payer.shareId == null || p.shareId == r.payer.shareId),
        );
        final refund = Refund(
          id: Ids.uuid(),
          bookingId: b.id,
          paymentId: payment?.id,
          amountPaise: r.cashPaise,
          creditsReturnedPaise: r.creditsPaise,
          reason: reason,
          createdAt: now,
        );
        db.refunds.put(refund);
        if (payment != null) {
          db.payments.put(payment.copyWith(status: r.cashPaise >= payment.amountPaise ? PaymentStatus.refunded : PaymentStatus.partiallyRefunded));
        }
        unawaited(
          Future<void>.delayed(
            const Duration(seconds: 2),
            () => webhook.handle(eventId: 'evt_rfnd_${refund.id}', type: 'refund.processed', refundId: refund.id),
          ),
        );
        if (r.payer.userId != null) {
          fn.notify(
            r.payer.userId!,
            NotificationType.payment,
            'Refund on its way',
            '${Money.format(r.cashPaise)} is being refunded to your original payment method.',
            '/account/payments',
          );
        }
      }
      if (r.creditsPaise > 0 && r.payer.userId != null) {
        // Return credits with the original expiry (or 30 days if expired).
        final used = db.creditLedger.where((c) => c.bookingId == b.id && c.userId == r.payer.userId && c.amountPaise < 0);
        DateTime? originalExpiry;
        for (final u in used) {
          final buckets = db.creditLedger.where((c) => c.userId == r.payer.userId && c.amountPaise > 0 && c.createdAt.isBefore(u.createdAt));
          for (final bk in buckets) {
            if (bk.expiresAt != null && (originalExpiry == null || bk.expiresAt!.isBefore(originalExpiry))) originalExpiry = bk.expiresAt;
          }
        }
        db.creditLedger.put(
          CreditLedger(
            id: Ids.uuid(),
            userId: r.payer.userId!,
            amountPaise: r.creditsPaise,
            reason: CreditReason.refundReturn,
            bookingId: b.id,
            note: 'Credits returned from ${b.code}',
            expiresAt: CreditAllocator.returnExpiry(originalExpiry, now) ?? now.add(const Duration(days: 365)),
            createdAt: now,
          ),
        );
      }
    }
  }

  List<PayerPaid> payersOf(Booking b) {
    final shares = db.paymentShares.where((s) => s.bookingId == b.id);
    if (shares.isEmpty) {
      final cash = db.payments.where((p) => p.bookingId == b.id && p.status == PaymentStatus.captured).fold<int>(0, (a, p) => a + p.amountPaise);
      return <PayerPaid>[
        PayerPaid(shareId: null, userId: b.userId, payerName: fn.backend.displayName(b.userId), cashPaise: cash, creditsPaise: b.creditsUsedPaise),
      ];
    }
    return <PayerPaid>[
      for (final s in shares)
        if (s.status == ShareStatus.paid)
          PayerPaid(
            shareId: s.id,
            userId: s.payerUserId,
            payerName: s.payerName,
            cashPaise: s.amountPaise - s.creditsUsedPaise,
            creditsPaise: s.creditsUsedPaise,
          ),
    ];
  }
}

/// `expire-holds`: runs every 30 s in mock mode.
class ExpireHoldsFn extends MockFunction {
  ExpireHoldsFn(super.backend, this.webhook);

  final PaymentWebhookFn webhook;

  @override
  String get name => 'expire-holds';

  Future<int> call() async {
    final expired = db.bookings.where(
      (b) =>
          (b.status == BookingStatus.pendingPayment || b.status == BookingStatus.awaitingFriends) && b.holdExpiresAt != null && !b.holdExpiresAt!.isAfter(now),
    );
    if (expired.isEmpty) return 0;
    await db.transaction(() async {
      for (final b in expired) {
        expire(b);
      }
    });
    return expired.length;
  }

  void expire(Booking b) {
    final writer = _RefundWriter(this);
    final slot = db.slots.require(b.slotId);
    db.slots.put(
      slot.copyWith(seatsHeld: (slot.seatsHeld - b.guests).clamp(0, slot.capacity), status: slot.status == SlotStatus.full ? SlotStatus.open : slot.status),
    );
    db.bookings.put(b.copyWith(status: BookingStatus.expired, updatedAt: now, cancelReason: 'Payment hold expired'));
    for (final s in db.paymentShares.where((s) => s.bookingId == b.id && s.status == ShareStatus.pending)) {
      db.paymentShares.put(s.copyWith(status: ShareStatus.expired));
    }
    final payers = writer.payersOf(b);
    final quote = RefundQuote(
      eligible: true,
      payerRefunds: <PayerRefund>[for (final p in payers) PayerRefund(payer: p, cashPaise: p.cashPaise, creditsPaise: p.creditsPaise)],
      goodwillCreditPaise: 0,
      lostDiscountPaise: 0,
      newTotalPaise: 0,
      reason: 'Hold expired',
    );
    writer.apply(b, quote, webhook, reason: 'Split payment hold expired');
    for (final s in db.paymentShares.where((s) => s.bookingId == b.id && s.status == ShareStatus.paid)) {
      db.paymentShares.put(s.copyWith(status: ShareStatus.refunded));
    }
    final e = db.experiences.require(b.experienceId);
    notify(
      b.userId,
      NotificationType.payment,
      'Hold expired: ${e.title}',
      'Not everyone paid in time, so we released the seats. Anyone who paid gets a full refund.',
      '/booking/${b.code}',
    );
    _notifyWaitlist(slot.id, b.guests);
  }

  void _notifyWaitlist(String slotId, int seats) {
    final slot = db.slots.require(slotId);
    final e = db.experiences.require(slot.experienceId);
    for (final w in db.waitlist.where((w) => w.slotId == slotId && w.notifiedAt == null).take(seats)) {
      db.waitlist.put(w.copyWith(notifiedAt: now));
      notify(
        w.userId,
        NotificationType.trip,
        'Seats opened up',
        '${e.title}, ${slot.startsAt.dayTime} has seats again. Book before they go.',
        'wanderture://experience/${e.slug}',
      );
    }
  }
}

/// `cancel-booking`: refund via refund_calculator.
class CancelBookingFn extends MockFunction {
  CancelBookingFn(super.backend, this.webhook, this.validatePromo);

  final PaymentWebhookFn webhook;
  final ValidatePromoFn validatePromo;

  @override
  String get name => 'cancel-booking';

  RefundQuote quote(Booking b, {int? newGuests}) {
    final slot = db.slots.require(b.slotId);
    final e = db.experiences.require(b.experienceId);
    final writer = _RefundWriter(this);
    if (newGuests == null || newGuests >= b.guests) {
      return RefundCalculator.full(payers: writer.payersOf(b), now: now, startsAt: slot.startsAt, cancellationHours: e.cancellationHours);
    }
    if (b.isSplit) throw const AppFailure.validation('Split bookings can only be cancelled in full.');
    var qualifies = true;
    var newDiscount = 0;
    if (b.promoCodeId != null) {
      final promo = db.promoCodes.require(b.promoCodeId!);
      final sub = b.seatPricePaise * newGuests;
      newDiscount = PromoValidator.discountFor(promo, sub);
      qualifies = newGuests >= promo.minGuests && sub >= promo.minOrderPaise;
    }
    return RefundCalculator.partial(
      organiser: writer.payersOf(b).first,
      seatPricePaise: b.seatPricePaise,
      oldGuests: b.guests,
      newGuests: newGuests,
      oldDiscountPaise: b.promoDiscountPaise,
      newDiscountPaise: newDiscount,
      promoStillQualifies: qualifies,
      now: now,
      startsAt: slot.startsAt,
      cancellationHours: e.cancellationHours,
    );
  }

  Future<RefundQuote> call(String userId, String bookingId, {int? newGuests, String? reason}) async {
    final b = db.bookings.require(bookingId);
    if (b.userId != userId) throw const AppFailure.unauthorized('Only the organiser can change this booking.');
    if (b.status != BookingStatus.confirmed && b.status != BookingStatus.awaitingFriends && b.status != BookingStatus.pendingPayment) {
      throw const AppFailure.conflict('This booking can’t be changed any more.');
    }
    final q = quote(b, newGuests: newGuests);
    await db.transaction(() async {
      final writer = _RefundWriter(this);
      final slot = db.slots.require(b.slotId);
      final held = b.status != BookingStatus.confirmed;
      if (newGuests == null || newGuests >= b.guests) {
        db.slots.put(
          slot.copyWith(
            seatsBooked: held ? slot.seatsBooked : (slot.seatsBooked - b.guests).clamp(0, slot.capacity),
            seatsHeld: held ? (slot.seatsHeld - b.guests).clamp(0, slot.capacity) : slot.seatsHeld,
            status: slot.status == SlotStatus.full ? SlotStatus.open : slot.status,
          ),
        );
        db.bookings.put(b.copyWith(status: BookingStatus.cancelledByUser, cancelledAt: now, cancelReason: reason ?? 'Cancelled by guest', updatedAt: now));
        for (final g in db.bookingGuests.where((g) => g.bookingId == b.id)) {
          db.bookingGuests.put(g.copyWith(status: GuestStatus.cancelled));
        }
        for (final s in db.paymentShares.where((s) => s.bookingId == b.id)) {
          db.paymentShares.put(s.copyWith(status: s.status == ShareStatus.paid && q.eligible ? ShareStatus.refunded : ShareStatus.expired));
        }
        final payout = db.payouts.firstWhere((p) => p.bookingId == b.id);
        if (payout != null) {
          if (q.eligible) {
            db.payouts.put(payout.copyWith(status: PayoutStatus.reversed));
          }
        }
        if (q.eligible) writer.apply(b, q, webhook, reason: reason ?? 'Cancelled by guest');
        final e = db.experiences.require(b.experienceId);
        notify(
          db.hosts.require(b.hostId).userId,
          NotificationType.host,
          'Booking cancelled',
          '${backend.displayName(b.userId)} cancelled ${b.guests} seat${b.guests == 1 ? '' : 's'} on ${e.title}, ${slot.startsAt.dayTime}.',
          '/host',
        );
        ExpireHoldsFn(backend, webhook)._notifyWaitlist(slot.id, b.guests);
      } else {
        final removed = b.guests - newGuests;
        db.slots.put(
          slot.copyWith(
            seatsBooked: (slot.seatsBooked - removed).clamp(0, slot.capacity),
            status: slot.status == SlotStatus.full ? SlotStatus.open : slot.status,
          ),
        );
        final newSubtotal = b.seatPricePaise * newGuests;
        final keptDiscount = newSubtotal - q.newTotalPaise;
        final base = PricingEngine.commissionBase(subtotal: newSubtotal, total: q.newTotalPaise, promoFundedBy: keptDiscount > 0 ? b.promoFundedBy : null);
        final commission = PricingEngine.commission(base, b.commissionRateBps);
        db.bookings.put(
          b.copyWith(
            guests: newGuests,
            subtotalPaise: newSubtotal,
            promoDiscountPaise: keptDiscount,
            promoCodeId: keptDiscount > 0 ? b.promoCodeId : null,
            promoFundedBy: keptDiscount > 0 ? b.promoFundedBy : null,
            totalPaise: q.newTotalPaise,
            commissionBasePaise: base,
            commissionPaise: commission,
            hostSharePaise: base - commission,
            updatedAt: now,
          ),
        );
        final guests = db.bookingGuests.where((g) => g.bookingId == b.id && !g.isOrganiser).toList().reversed.take(removed);
        for (final g in guests) {
          db.bookingGuests.put(g.copyWith(status: GuestStatus.cancelled));
        }
        final payout = db.payouts.firstWhere((p) => p.bookingId == b.id);
        if (payout != null) db.payouts.put(payout.copyWith(amountPaise: base - commission));
        if (q.eligible && q.totalPaise > 0) writer.apply(b, q, webhook, reason: 'Removed $removed guest${removed == 1 ? '' : 's'}');
      }
    });
    return q;
  }
}

/// `host-cancel-session`: full refunds + ₹200 goodwill credit per booking.
class HostCancelSessionFn extends MockFunction {
  HostCancelSessionFn(super.backend, this.webhook);

  final PaymentWebhookFn webhook;

  @override
  String get name => 'host-cancel-session';

  Future<int> call(String slotId, String reason) async {
    final slot = db.slots.require(slotId);
    final e = db.experiences.require(slot.experienceId);
    final bookings = db.bookings.where(
      (b) =>
          b.slotId == slotId && (b.status == BookingStatus.confirmed || b.status == BookingStatus.awaitingFriends || b.status == BookingStatus.pendingPayment),
    );
    await db.transaction(() async {
      final writer = _RefundWriter(this);
      db.slots.put(slot.copyWith(status: SlotStatus.cancelled, seatsBooked: 0, seatsHeld: 0));
      for (final d in db.slotDiscounts.where((d) => d.slotId == slotId)) {
        db.slotDiscounts.put(d.copyWith(isActive: false));
      }
      for (final b in bookings) {
        final q = RefundCalculator.full(payers: writer.payersOf(b), now: now, startsAt: slot.startsAt, cancellationHours: e.cancellationHours, byHost: true);
        db.bookings.put(b.copyWith(status: BookingStatus.cancelledByHost, cancelledAt: now, cancelReason: reason, updatedAt: now));
        for (final g in db.bookingGuests.where((g) => g.bookingId == b.id)) {
          db.bookingGuests.put(g.copyWith(status: GuestStatus.cancelled));
        }
        for (final s in db.paymentShares.where((s) => s.bookingId == b.id)) {
          db.paymentShares.put(s.copyWith(status: s.status == ShareStatus.paid ? ShareStatus.refunded : ShareStatus.expired));
        }
        final payout = db.payouts.firstWhere((p) => p.bookingId == b.id);
        if (payout != null) db.payouts.put(payout.copyWith(status: PayoutStatus.reversed));
        writer.apply(b, q, webhook, reason: 'Host cancelled: $reason');
        db.creditLedger.put(
          CreditLedger(
            id: Ids.uuid(),
            userId: b.userId,
            amountPaise: q.goodwillCreditPaise,
            reason: CreditReason.hostCancellation,
            bookingId: b.id,
            note: 'Sorry! ${e.title} was cancelled by the host',
            expiresAt: now.add(const Duration(days: 180)),
            createdAt: now,
          ),
        );
        notify(
          b.userId,
          NotificationType.trip,
          'Session cancelled by host',
          '${e.title} on ${slot.startsAt.dayTime} was cancelled: $reason. You’ll get a full refund plus ${Money.format(q.goodwillCreditPaise)} credit.',
          '/booking/${b.code}',
        );
      }
      final host = db.hosts.require(e.hostId);
      final hosted = db.slots.where(
        (s) => db.experiences.get(s.experienceId)?.hostId == host.id && s.startsAt.isAfter(now.subtract(const Duration(days: 365))),
      );
      final cancelled = hosted.where((s) => s.status == SlotStatus.cancelled).length;
      final rate = hosted.isEmpty ? 0 : (cancelled * 10000 ~/ hosted.length);
      db.hosts.put(host.copyWith(cancellationRateBps: rate));
    });
    return bookings.length;
  }
}
