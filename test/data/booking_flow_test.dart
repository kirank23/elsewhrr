import 'package:experiences/core/result.dart';
import 'package:experiences/data/enums/enums.dart';
import 'package:experiences/data/mock/functions/mock_functions.dart';
import 'package:experiences/data/mock/mock_backend.dart';
import 'package:experiences/data/mock/mock_database.dart';
import 'package:experiences/data/mock/seed/seed_builder.dart';
import 'package:experiences/data/models/models.dart';
import 'package:experiences/data/repositories/booking_repository.dart';
import 'package:experiences/data/repositories/payment_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

void main() {
  late MockBackend b;
  late MockFunctions fns;
  late MockDatabase db;

  setUp(() async {
    final (backend, f, _) = await testBackend();
    b = backend;
    fns = f..verifyPayment.capturedDelay = Duration.zero;
    db = b.db;
    await signIn(b, SeedIds.rohan);
  });

  Experience koli() => db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;

  /// A future Koli session with no deal and ≥ 4 seats.
  Slot plainKoliSlot() => (b.upcomingSlots(koli().id).where((s) => !s.hasDeal && s.seatsLeft >= 4).toList()).first.slot;

  CheckoutRequest goldenRequest() => CheckoutRequest(
        slotId: plainKoliSlot().id,
        guests: 4,
        promoCode: 'MONSOON20',
        friendUserIds: <String>[SeedIds.user('aditi'), SeedIds.user('sahil'), SeedIds.user('neha')],
      );

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('golden quote: ₹3,596 − ₹719 = ₹2,877; 719×3 + 720; commission ₹647; host ₹2,949', () {
    final q = fns.quotePrice(SeedIds.rohan, goldenRequest()).quote;
    expect(q.subtotalPaise, 359600);
    expect(q.promoDiscountPaise, 71900);
    expect(q.totalPaise, 287700);
    expect(q.shares, <int>[72000, 71900, 71900, 71900]);
    expect(q.commissionRateBps, 1800);
    expect(q.commissionPaise, 64700);
    expect(q.hostSharePaise, 294900);
    expect(q.platformNetPaise, -7200);
  });

  test('split booking: organiser pays → awaiting friends → all pay → confirmed', () async {
    final slotBefore = plainKoliSlot();
    final res = await fns.createOrder(SeedIds.rohan, goldenRequest());
    final order = res.order!;
    expect(order.amountPaise, 72000);
    expect(res.booking.holdExpiresAt!.difference(b.now), const Duration(minutes: 120));
    expect(db.slots.require(slotBefore.id).seatsHeld, slotBefore.seatsHeld + 4);

    await fns.verifyPayment(order, const PaymentOutcome(PaymentOutcomeKind.success));
    await settle();
    var booking = db.bookings.require(res.booking.id);
    expect(booking.status, BookingStatus.awaitingFriends);

    for (final s in db.paymentShares.where((s) => s.bookingId == booking.id && s.status == ShareStatus.pending)) {
      final p = Payment(id: 'p-${s.id}', bookingId: booking.id, shareId: s.id, gatewayOrderId: 'order-${s.id}', amountPaise: s.amountPaise, createdAt: b.now);
      db.payments.put(p);
      await fns.paymentWebhook.handle(eventId: 'evt-${s.id}', type: 'payment.captured', orderId: p.gatewayOrderId);
    }
    booking = db.bookings.require(res.booking.id);
    expect(booking.status, BookingStatus.confirmed);
    final slot = db.slots.require(slotBefore.id);
    expect(slot.seatsHeld, slotBefore.seatsHeld);
    expect(slot.seatsBooked, slotBefore.seatsBooked + 4);
    expect(db.payouts.firstWhere((p) => p.bookingId == booking.id)!.amountPaise, 294900);
    expect(db.promoRedemptions.where((r) => r.bookingId == booking.id).length, 1);

    // Webhooks are idempotent.
    final again = await fns.paymentWebhook.handle(eventId: 'evt-${db.paymentShares.where((s) => s.bookingId == booking.id).last.id}', type: 'payment.captured');
    expect(again, isFalse);
  });

  test('check-in moves Monsoon Trail to 3/4 and awards XP', () async {
    final res = await fns.createOrder(SeedIds.rohan, CheckoutRequest(slotId: plainKoliSlot().id, guests: 1));
    await fns.verifyPayment(res.order!, const PaymentOutcome(PaymentOutcomeKind.success));
    await settle();
    expect(db.bookings.require(res.booking.id).status, BookingStatus.confirmed);
    final xpBefore = db.profiles.require(SeedIds.rohan).xp;
    final guest = db.bookingGuests.firstWhere((g) => g.bookingId == res.booking.id)!;
    final r = await fns.checkInGuest(qrToken: guest.qrToken, allowEarly: true);
    expect(r.questName, 'Mumbai Monsoon Trail');
    expect(r.questProgress, '3/4');
    expect(db.profiles.require(SeedIds.rohan).xp, xpBefore + 100);
    final again = await fns.checkInGuest(qrToken: guest.qrToken, allowEarly: true);
    expect(again.alreadyCheckedIn, isTrue);
  });

  test('expired split hold releases seats and refunds paid shares', () async {
    final slotBefore = plainKoliSlot();
    final res = await fns.createOrder(SeedIds.rohan, goldenRequest());
    await fns.verifyPayment(res.order!, const PaymentOutcome(PaymentOutcomeKind.success));
    await settle();
    final (_, _, clock) = (b, fns, b.clock as dynamic);
    clock.advance(const Duration(minutes: 121));
    final n = await fns.expireHolds();
    expect(n, greaterThanOrEqualTo(1));
    expect(db.bookings.require(res.booking.id).status, BookingStatus.expired);
    expect(db.slots.require(slotBefore.id).seatsHeld, slotBefore.seatsHeld);
    expect(db.refunds.where((r) => r.bookingId == res.booking.id).fold<int>(0, (a, r) => a + r.amountPaise), 72000);
  });

  test('host cancellation refunds in full and adds ₹200 goodwill credit', () async {
    final res = await fns.createOrder(SeedIds.rohan, CheckoutRequest(slotId: plainKoliSlot().id, guests: 2));
    await fns.verifyPayment(res.order!, const PaymentOutcome(PaymentOutcomeKind.success));
    await settle();
    final before = b.creditBalance(SeedIds.rohan);
    await fns.hostCancelSession(res.booking.slotId, 'Storm warning');
    expect(db.bookings.require(res.booking.id).status, BookingStatus.cancelledByHost);
    expect(db.refunds.where((r) => r.bookingId == res.booking.id).single.amountPaise, 179800);
    expect(b.creditBalance(SeedIds.rohan), before + 20000);
  });

  test('cannot oversell a session', () async {
    final s = plainKoliSlot();
    final left = b.slotVm(s).seatsLeft;
    expect(
      () => fns.createOrder(SeedIds.rohan, CheckoutRequest(slotId: s.id, guests: left + 1)),
      throwsA(isA<AppFailure>().having((f) => f.code, 'code', 'not_enough_seats')),
    );
  });
}
