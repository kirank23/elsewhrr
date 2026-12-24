import 'dart:async';

import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../core/result.dart';
import '../../../core/validators.dart';
import '../../../domain/credits/credit_allocator.dart';
import '../../../domain/promos/promo_validator.dart';
import '../../../domain/refunds/refund_calculator.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../../repositories/booking_repository.dart';
import '../../repositories/credit_repository.dart';
import '../../repositories/payment_gateway.dart';
import '../../repositories/payment_repository.dart';
import '../../repositories/promo_repository.dart';
import '../functions/mock_functions.dart';
import '../mock_database.dart';
import 'mock_repo.dart';

const Set<BookingStatus> _active = <BookingStatus>{BookingStatus.pendingPayment, BookingStatus.awaitingFriends, BookingStatus.confirmed};

// ------------------------------------------------------------------ booking

class MockBookingRepository extends MockRepo implements BookingRepository {
  MockBookingRepository(super.backend, super.fns);

  static const Set<String> _tables = <String>{
    Tables.bookings,
    Tables.bookingGuests,
    Tables.paymentShares,
    Tables.payments,
    Tables.refunds,
    Tables.slots,
    Tables.reviews,
    Tables.bookingChanges,
  };

  @override
  Future<AppResult<CheckoutQuote>> quote(CheckoutRequest request) => run(() => fns.quotePrice(me, request));

  @override
  Future<AppResult<OrderResult>> createOrder(CheckoutRequest request) => run(() => fns.createOrder(me, request));

  Booking _mine(String bookingId) {
    final b = backend.bookingByIdOrCode(bookingId);
    if (b == null) throw const AppFailure.notFound('We couldn’t find that booking.');
    if (b.userId != me) throw const AppFailure.unauthorized('Only the organiser can do that.');
    return b;
  }

  GatewayOrder _newOrder(Booking b, int amount, {String? shareId, String? description}) {
    final p = Payment(id: Ids.uuid(), bookingId: b.id, shareId: shareId, gatewayOrderId: Ids.gateway('order'), amountPaise: amount, createdAt: now);
    db.payments.put(p);
    final e = db.experiences.require(b.experienceId);
    return GatewayOrder(
      orderId: p.gatewayOrderId,
      bookingId: b.id,
      bookingCode: b.code,
      amountPaise: amount,
      description: description ?? '${e.title} · ${b.guests} guest${b.guests == 1 ? '' : 's'}',
      shareId: shareId,
      holdExpiresAt: b.holdExpiresAt,
    );
  }

  @override
  Future<AppResult<GatewayOrder>> retryOrder(String bookingId) => tx(() {
    final b = _mine(bookingId);
    if (b.status == BookingStatus.expired) throw const AppFailure.conflict('Your seat hold has expired. Please book again.', code: 'hold_expired');
    if (b.status != BookingStatus.pendingPayment) throw const AppFailure.conflict('This booking is no longer waiting for payment.');
    if (b.holdExpiresAt != null && !b.holdExpiresAt!.isAfter(now)) {
      throw const AppFailure.conflict('Your seat hold has expired. Please book again.', code: 'hold_expired');
    }
    final share = b.isSplit ? db.paymentShares.firstWhere((s) => s.bookingId == b.id && s.paymentLinkUrl == null) : null;
    final amount = share != null ? share.amountPaise - share.creditsUsedPaise : b.totalPaise - b.creditsUsedPaise;
    return _newOrder(b, amount, shareId: share?.id);
  });

  @override
  Future<AppResult<GatewayOrder>> payRemaining(String bookingId) => tx(() {
    final b = _mine(bookingId);
    if (b.status != BookingStatus.awaitingFriends || !b.holdExpiresAt!.isAfter(now)) {
      throw const AppFailure.conflict('Nothing left to pay on this booking.');
    }
    final pending = db.paymentShares.where((s) => s.bookingId == b.id && s.status == ShareStatus.pending && s.paymentLinkUrl != null);
    if (pending.isEmpty) throw const AppFailure.conflict('Everyone has already paid.');
    final amount = pending.fold<int>(0, (a, s) => a + s.amountPaise);
    return _newOrder(
      b,
      amount,
      description: 'Remaining ${pending.length} share${pending.length == 1 ? '' : 's'} · ${db.experiences.require(b.experienceId).title}',
    );
  });

  List<TripVm> _trips() {
    final me = backend.meIdOrNull;
    if (me == null) return const <TripVm>[];
    final ids = <String>{
      for (final b in db.bookings.all)
        if (b.userId == me) b.id,
      for (final g in db.bookingGuests.all)
        if (g.userId == me) g.bookingId,
      for (final s in db.paymentShares.all)
        if (s.payerUserId == me) s.bookingId,
    };
    final out = <TripVm>[
      for (final id in ids)
        if (db.bookings.get(id) case final b?)
          if (b.status != BookingStatus.expired || b.userId == me) backend.bookingVm(b),
    ]..sort((a, b) => a.slot.startsAt.compareTo(b.slot.startsAt));
    return out;
  }

  @override
  Stream<List<TripVm>> watchMyTrips() => watch(_tables, _trips);

  @override
  Stream<BookingDetailVm?> watchBooking(String idOrCode) => watch(_tables, () {
    final b = backend.bookingByIdOrCode(idOrCode);
    return b == null ? null : backend.bookingVm(b);
  });

  @override
  Future<AppResult<RefundQuote>> refundQuote(String bookingId, {int? newGuests}) => run(() => fns.cancelBooking.quote(_mine(bookingId), newGuests: newGuests));

  @override
  Future<AppResult<RefundQuote>> cancel(String bookingId, {String? reason}) => run(() => fns.cancelBooking(me, _mine(bookingId).id, reason: reason));

  @override
  Future<AppResult<RefundQuote>> reduceGuests(String bookingId, int newGuests) => run(() {
    final b = _mine(bookingId);
    if (newGuests < 1 || newGuests >= b.guests) throw const AppFailure.validation('Choose fewer guests than you have now.');
    return fns.cancelBooking(me, b.id, newGuests: newGuests, reason: 'Reduced guests');
  });

  @override
  Future<AppResult<List<RescheduleOption>>> rescheduleOptions(String bookingId) => run(() => fns.changeDate.options(_mine(bookingId)));

  @override
  Future<AppResult<DateChangeResult>> changeDate(String bookingId, String newSlotId, {required int priceDiffPaise}) =>
      tx(() => fns.changeDate(_mine(bookingId), newSlotId, priceDiffPaise));

  @override
  Future<AppResult<void>> acceptOffer(String bookingId) => tx(() => fns.changeDate.acceptOffer(_mine(bookingId)));

  @override
  Future<AppResult<void>> dropSeat(String shareId) => run(() {
    final s = db.paymentShares.require(shareId);
    _mine(s.bookingId);
    return fns.dropSplitSeats(s.bookingId, <String>{s.id}, reason: DropReason.organiser);
  });

  @override
  Future<AppResult<void>> setWhatsappReminder(String bookingId, bool on) => tx(() {
    db.bookings.put(_mine(bookingId).copyWith(whatsappReminder: on, updatedAt: now));
  });

  @override
  Future<AppResult<String>> remindFriend(String shareId) => run(() {
    final s = db.paymentShares.get(shareId);
    if (s == null || s.paymentLinkUrl == null) throw const AppFailure.notFound();
    final b = _mine(s.bookingId);
    if (s.status != ShareStatus.pending) throw const AppFailure.conflict('They’ve already paid.');
    if (s.reminderSentAt != null && now.difference(s.reminderSentAt!) < const Duration(minutes: 30)) {
      throw const AppFailure.validation('You reminded them a few minutes ago. Give them a moment.');
    }
    db.paymentShares.put(s.copyWith(reminderSentAt: now));
    if (s.payerUserId != null) {
      fns.createOrder.notify(
        s.payerUserId!,
        NotificationType.payment,
        'Your share is waiting',
        '${backend.displayName(me).split(' ').first} is holding your seat. Pay ${Money.format(s.amountPaise)} before ${b.holdExpiresAt?.time ?? 'the hold ends'}.',
        Uri.parse(s.paymentLinkUrl!).path,
      );
    }
    final e = db.experiences.require(b.experienceId);
    final slot = db.slots.require(b.slotId);
    return 'Hey ${s.payerName.split(' ').first}! I’m holding your seat for ${e.title} on ${slot.startsAt.dayTime}. '
        'Your share is ${Money.format(s.amountPaise)}. Pay here before ${b.holdExpiresAt?.time ?? 'the hold ends'}: ${s.paymentLinkUrl}';
  }, latency: false);

  @override
  Future<AppResult<InvoiceVm>> invoice(String bookingId) => run(() {
    final b = backend.bookingByIdOrCode(bookingId);
    if (b == null) throw const AppFailure.notFound();
    if (b.status != BookingStatus.confirmed &&
        b.status != BookingStatus.completed &&
        b.status != BookingStatus.cancelledByUser &&
        b.status != BookingStatus.cancelledByHost) {
      throw const AppFailure.validation('The invoice is ready once the booking is paid.');
    }
    final ist = b.createdAt.ist;
    return InvoiceVm(
      detail: backend.bookingVm(b),
      customer: db.profiles.require(b.userId),
      invoiceNumber: 'EL/${ist.year}-${(ist.year + 1) % 100}/${b.code.substring(3)}',
      issuedAt: b.createdAt,
    );
  });
}

// ------------------------------------------------------------------ payment

class MockPaymentRepository extends MockRepo implements PaymentRepository {
  MockPaymentRepository(super.backend, super.fns);

  @override
  Stream<List<PaymentMethod>> watchMethods() => watch(<String>{Tables.paymentMethods}, () {
    final id = backend.meIdOrNull;
    return db.paymentMethods.where((m) => m.userId == id)..sort((a, b) {
      if (a.isDefault != b.isDefault) return a.isDefault ? -1 : 1;
      return a.createdAt.compareTo(b.createdAt);
    });
  });

  PaymentMethod _add(PaymentMethod m) {
    final mine = db.paymentMethods.where((x) => x.userId == me);
    final pm = m.copyWith(isDefault: mine.isEmpty);
    db.paymentMethods.put(pm);
    return pm;
  }

  @override
  Future<AppResult<PaymentMethod>> addUpi(String handle) => run(() {
    final err = Validators.upiId(handle);
    if (err != null) throw AppFailure.validation(err);
    final h = handle.trim().toLowerCase();
    if (db.paymentMethods.firstWhere((m) => m.userId == me && m.upiHandle == h) != null) throw const AppFailure.conflict('This UPI ID is already saved.');
    return _add(
      PaymentMethod(id: Ids.uuid(), userId: me, type: PaymentMethodType.upiId, label: h, gatewayToken: Ids.gateway('vpa'), upiHandle: h, createdAt: now),
    );
  });

  @override
  Future<AppResult<PaymentMethod>> addCard(CardToken token) => run(
    () => _add(
      PaymentMethod(
        id: Ids.uuid(),
        userId: me,
        type: PaymentMethodType.card,
        label: '${token.brand} •••• ${token.last4}',
        gatewayToken: token.token,
        cardBrand: token.brand,
        cardLast4: token.last4,
        cardExpiry: token.expiry,
        createdAt: now,
      ),
    ),
  );

  @override
  Future<AppResult<void>> removeMethod(String id) => tx(() {
    final m = db.paymentMethods.require(id);
    db.paymentMethods.remove(id);
    if (m.isDefault) {
      final rest = db.paymentMethods.where((x) => x.userId == me)..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      if (rest.isNotEmpty) db.paymentMethods.put(rest.first.copyWith(isDefault: true));
    }
  });

  @override
  Future<AppResult<void>> setDefault(String id) => tx(() {
    for (final m in db.paymentMethods.where((x) => x.userId == me)) {
      db.paymentMethods.put(m.copyWith(isDefault: m.id == id));
    }
  });

  @override
  Stream<List<PaymentHistoryVm>> watchHistory() => watch(<String>{Tables.payments, Tables.refunds}, () {
    final id = backend.meIdOrNull;
    if (id == null) return const <PaymentHistoryVm>[];
    final out = <PaymentHistoryVm>[];
    for (final p in db.payments.all) {
      if (p.status == PaymentStatus.created) continue;
      final b = db.bookings.get(p.bookingId);
      if (b == null) continue;
      final share = p.shareId == null ? null : db.paymentShares.get(p.shareId!);
      final payer = share?.payerUserId ?? b.userId;
      if (payer != id) continue;
      out.add(
        PaymentHistoryVm(
          payment: p,
          experienceTitle: db.experiences.require(b.experienceId).title,
          bookingCode: b.code,
          bookingId: b.id,
          refunds: db.refunds.where((r) => r.paymentId == p.id),
        ),
      );
    }
    out.sort((a, b) => b.payment.createdAt.compareTo(a.payment.createdAt));
    return out;
  });

  @override
  Future<AppResult<void>> verify(GatewayOrder order, PaymentOutcome outcome) => run(() => fns.verifyPayment(order, outcome), latency: false);

  PaymentShare _shareFor(String token) {
    final s = db.paymentShares.firstWhere((s) => s.paymentLinkUrl != null && s.paymentLinkUrl!.endsWith('/pay/$token'));
    if (s == null) throw const AppFailure.notFound('This payment link isn’t valid.');
    return s;
  }

  static const Set<String> _tables = <String>{
    Tables.payments,
    Tables.paymentShares,
    Tables.bookings,
    Tables.bookingChanges,
    Tables.bookingGuests,
    Tables.slots,
  };

  @override
  Stream<ShareLinkVm> watchShare(String token) => watch(_tables, () {
    final s = _shareFor(token);
    final b = db.bookings.require(s.bookingId);
    return ShareLinkVm(share: s, detail: backend.bookingVm(b), organiserName: backend.displayName(b.userId), isOrganiser: backend.meIdOrNull == b.userId);
  });

  @override
  Future<AppResult<void>> declineShare(String token) => run(() {
    final s = _shareFor(token);
    final b = db.bookings.require(s.bookingId);
    if (b.status == BookingStatus.pendingPayment) {
      throw AppFailure.conflict('${backend.displayName(b.userId).split(' ').first} is still paying. Try again in a minute.');
    }
    return fns.dropSplitSeats(b.id, <String>{s.id}, reason: DropReason.friend);
  });

  PaymentPurpose _purposeOf(Payment p, Booking b) {
    if (p.shareId != null) return db.paymentShares.require(p.shareId!).paymentLinkUrl == null ? PaymentPurpose.booking : PaymentPurpose.friendShare;
    if (db.bookingChanges.firstWhere((c) => c.paymentId == p.id) != null) return PaymentPurpose.dateChange;
    return b.isSplit ? PaymentPurpose.friendsShares : PaymentPurpose.booking;
  }

  /// A friend's payment opens from its link; anything else is the organiser's.
  Payment _payment(String orderId) {
    final p = db.payments.firstWhere((p) => p.gatewayOrderId == orderId);
    final b = p == null ? null : db.bookings.get(p.bookingId);
    if (p == null || b == null || (_purposeOf(p, b) != PaymentPurpose.friendShare && b.userId != backend.meIdOrNull)) {
      throw const AppFailure.notFound('We couldn’t find that payment.');
    }
    return p;
  }

  @override
  Stream<PaymentStatusVm> watchPayment(String orderId) => watch(_tables, () {
    final p = _payment(orderId);
    final b = db.bookings.require(p.bookingId);
    final purpose = _purposeOf(p, b);
    final share = p.shareId == null ? null : db.paymentShares.get(p.shareId!);
    final change = purpose == PaymentPurpose.dateChange ? db.bookingChanges.firstWhere((c) => c.paymentId == p.id) : null;
    final holdUntil = change != null ? change.holdExpiresAt : b.holdExpiresAt;
    final live = change != null
        ? change.holdExpiresAt != null
        : (b.status == BookingStatus.pendingPayment || b.status == BookingStatus.awaitingFriends) && (share == null || share.status == ShareStatus.pending);
    return PaymentStatusVm(
      payment: p,
      purpose: purpose,
      stage: switch (p.status) {
        PaymentStatus.captured || PaymentStatus.partiallyRefunded => PaymentStage.done,
        PaymentStatus.refunded => PaymentStage.refunded,
        _ when !live => PaymentStage.ended,
        PaymentStatus.failed => holdUntil != null && holdUntil.isAfter(now) ? PaymentStage.failed : PaymentStage.ended,
        PaymentStatus.created => PaymentStage.processing,
      },
      booking: b,
      experience: db.experiences.require(b.experienceId),
      slot: db.slots.require(change?.toSlotId ?? b.slotId),
      holdExpiresAt: holdUntil,
      shareToken: share?.paymentLinkUrl == null ? null : Uri.parse(share!.paymentLinkUrl!).pathSegments.last,
    );
  });

  @override
  Future<AppResult<GatewayOrder>> retryPayment(String orderId) async {
    final Payment p;
    try {
      p = _payment(orderId);
    } on AppFailure catch (f) {
      return AppResult<GatewayOrder>.err(f);
    }
    final bookings = MockBookingRepository(backend, fns);
    return switch (_purposeOf(p, db.bookings.require(p.bookingId))) {
      PaymentPurpose.booking => bookings.retryOrder(p.bookingId),
      PaymentPurpose.friendsShares => bookings.payRemaining(p.bookingId),
      PaymentPurpose.friendShare => orderForShare(Uri.parse(db.paymentShares.require(p.shareId!).paymentLinkUrl!).pathSegments.last),
      PaymentPurpose.dateChange => tx(() => fns.changeDate.orderFor(db.bookingChanges.firstWhere((c) => c.paymentId == p.id)!)),
    };
  }

  @override
  Future<AppResult<GatewayOrder>> orderForShare(String token) => tx(() {
    final s = _shareFor(token);
    final b = db.bookings.require(s.bookingId);
    if (s.status == ShareStatus.paid) throw const AppFailure.conflict('This share is already paid.');
    if (s.status != ShareStatus.pending || !_active.contains(b.status) || (b.holdExpiresAt != null && !b.holdExpiresAt!.isAfter(now))) {
      throw const AppFailure.conflict('This link has expired. Ask your friend to book again.', code: 'hold_expired');
    }
    final id = backend.meIdOrNull;
    if (id != null && s.payerUserId == null) db.paymentShares.put(s.copyWith(payerUserId: id));
    final p = Payment(id: Ids.uuid(), bookingId: b.id, shareId: s.id, gatewayOrderId: Ids.gateway('order'), amountPaise: s.amountPaise, createdAt: now);
    db.payments.put(p);
    return GatewayOrder(
      orderId: p.gatewayOrderId,
      bookingId: b.id,
      bookingCode: b.code,
      amountPaise: s.amountPaise,
      description: 'Your share · ${db.experiences.require(b.experienceId).title}',
      shareId: s.id,
      holdExpiresAt: b.holdExpiresAt,
    );
  });
}

// -------------------------------------------------------------------- promo

class MockPromoRepository extends MockRepo implements PromoRepository {
  MockPromoRepository(super.backend, super.fns);

  String get _scratchedKey => 'scratched_promos:$me';
  List<String> get _scratched => ((db.meta[_scratchedKey] as List?) ?? const <dynamic>[]).cast<String>();

  @override
  Future<AppResult<void>> markScratched(String promoId) => run(() {
    if (_scratched.contains(promoId)) return;
    db.meta[_scratchedKey] = <String>[..._scratched, promoId];
    db.markMetaChanged();
  });

  @override
  Future<AppResult<List<PromoVm>>> myCodes() => run(() {
    final completedOrPaid = db.bookings.where((b) => b.userId == me && (b.status == BookingStatus.confirmed || b.status == BookingStatus.completed)).length;
    final out = <PromoVm>[];
    for (final p in db.promoCodes.all) {
      if (!p.isActive || p.endsAt.isBefore(now) || p.startsAt.isAfter(now)) continue;
      // Gold rewards are personal.
      if (!backend.canUsePromo(p, me)) continue;
      final used = db.promoRedemptions.where((r) => r.promoCodeId == p.id && r.userId == me).length;
      String? reason;
      if ((p.totalLimit != null && p.usedCount >= p.totalLimit!) || PromoValidator.isSpent(p, backend.promoGiven(p.id))) {
        reason = PromoFailure.limitReached.message;
      } else if (used >= p.perUserLimit) {
        reason = 'You’ve used this code ${p.perUserLimit == 1 ? 'already' : '${p.perUserLimit} times'}.';
      } else if (p.firstBookingOnly && completedOrPaid > 0) {
        reason = PromoFailure.firstBookingOnly.message;
      }
      final toScratch = reason == null && used == 0 && !p.requiresEntitlement && !backend.isCardOffer(p.id) && !_scratched.contains(p.id);
      // Switched off in the admin panel.
      if (toScratch && !backend.scratchCardsOn) continue;
      out.add(
        PromoVm(
          promo: p,
          usable: reason == null,
          reason: reason,
          usedByMe: used,
          onHome: backend.promoOnHome(p.id),
          toScratch: toScratch,
        ),
      );
    }
    out.sort((a, b) {
      if (a.usable != b.usable) return a.usable ? -1 : 1;
      return a.promo.endsAt.compareTo(b.promo.endsAt);
    });
    return out;
  });

  @override
  Future<AppResult<PromoCheck>> validate(String code, {required String slotId, required int guests}) => run(() {
    final slot = db.slots.get(slotId);
    if (slot == null) throw const AppFailure.notFound();
    return fns.validatePromo(userId: me, code: code, slot: slot, guests: guests);
  });
}

// ------------------------------------------------------------------ credits

class MockCreditRepository extends MockRepo implements CreditRepository {
  MockCreditRepository(super.backend, super.fns);

  @override
  Stream<CreditSummary> watchSummary() => watch(<String>{Tables.creditLedger}, () {
    final id = backend.meIdOrNull;
    if (id == null) return const CreditSummary(balancePaise: 0, expiringSoonPaise: 0, ledger: <CreditLedger>[]);
    final ledger = backend.ledgerOf(id)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return CreditSummary(
      balancePaise: CreditAllocator.balance(ledger, now),
      expiringSoonPaise: CreditAllocator.expiringSoon(ledger, now, const Duration(days: 14)),
      nextExpiry: CreditAllocator.nextExpiry(ledger, now),
      ledger: ledger,
    );
  });
}
