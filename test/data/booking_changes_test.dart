import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_booking_repositories.dart';
import 'package:elsewhrr/data/mock/repositories/mock_customer_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

/// Split deadlines, date changes, the waitlist and stray payments.
void main() {
  late MockBackend b;
  late MockFunctions fns;
  late MockDatabase db;
  late FixedClock clock;
  late MockBookingRepository bookings;
  late MockPaymentRepository payments;
  late MockSlotRepository slots;

  setUp(() async {
    final (backend, f, c) = await testBackend();
    b = backend;
    clock = c;
    fns = f..verifyPayment.capturedDelay = Duration.zero;
    db = b.db;
    bookings = MockBookingRepository(b, fns);
    payments = MockPaymentRepository(b, fns);
    slots = MockSlotRepository(b, fns);
    await signIn(b, SeedIds.rohan);
  });

  Future<T> ok<T>(Future<AppResult<T>> f) async => (await f).fold((v) => v, (e) => fail(e.message));
  Future<AppFailure> err<T>(Future<AppResult<T>> f) async => (await f).fold((v) => fail('expected a failure'), (e) => e);
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));
  Future<void> capture(GatewayOrder o) async {
    await fns.verifyPayment(o, const PaymentOutcome(PaymentOutcomeKind.success, method: 'upi_app'));
    await settle();
  }

  String koli() => SeedIds.experience('koli-village-sunrise-walk');
  List<SlotVm> plain() => b.upcomingSlots(koli()).where((s) => !s.hasDeal && s.seatsLeft >= 4).toList();
  Booking get(String id) => db.bookings.require(id);
  int cashRefunded(String bookingId) => db.refunds.where((r) => r.bookingId == bookingId).fold(0, (a, r) => a + r.amountPaise);

  Future<Booking> split() async {
    final r = await ok(
      bookings.createOrder(
        CheckoutRequest(slotId: plain().first.slot.id, guests: 4, friendUserIds: <String>[SeedIds.user('aditi'), SeedIds.user('sahil'), SeedIds.user('neha')]),
      ),
    );
    await capture(r.order!);
    return get(r.booking.id);
  }

  Future<Booking> book({String? slotId, int guests = 2}) async {
    final r = await ok(bookings.createOrder(CheckoutRequest(slotId: slotId ?? plain().first.slot.id, guests: guests)));
    await capture(r.order!);
    return get(r.booking.id);
  }

  PaymentShare shareOf(Booking x, String user) => db.paymentShares.firstWhere((s) => s.bookingId == x.id && s.payerUserId == SeedIds.user(user))!;
  String token(PaymentShare s) => Uri.parse(s.paymentLinkUrl!).pathSegments.last;

  group('split', () {
    test('at the deadline unpaid seats are dropped and payers are confirmed', () async {
      final x = await split();
      expect(x.status, BookingStatus.awaitingFriends);
      await capture(await ok(payments.orderForShare(token(shareOf(x, 'aditi')))));
      final held = db.slots.require(x.slotId).seatsHeld;
      final booked = db.slots.require(x.slotId).seatsBooked;
      clock.advance(x.holdExpiresAt!.difference(clock.now()) + const Duration(seconds: 1));
      await fns.expireHolds();
      final after = get(x.id);
      expect(after.status, BookingStatus.confirmed);
      expect(after.guests, 2);
      expect(after.totalPaise, shareOf(x, 'aditi').amountPaise * 2);
      expect(shareOf(x, 'sahil').status, ShareStatus.expired);
      expect(cashRefunded(x.id), 0);
      expect(db.slots.require(x.slotId).seatsHeld, held - 4);
      expect(db.slots.require(x.slotId).seatsBooked, booked + 2);
    });

    test('dropping the last unpaid friends confirms the booking', () async {
      final x = await split();
      await ok(bookings.dropSeat(shareOf(x, 'aditi').id));
      await ok(bookings.dropSeat(shareOf(x, 'sahil').id));
      expect(get(x.id).status, BookingStatus.awaitingFriends);
      await ok(bookings.dropSeat(shareOf(x, 'neha').id));
      expect(get(x.id).status, BookingStatus.confirmed);
      expect(get(x.id).guests, 1);
    });

    test('a friend can give up their seat, and can no longer pay', () async {
      final x = await split();
      final t = token(shareOf(x, 'neha'));
      await ok(payments.declineShare(t));
      expect(get(x.id).guests, 3);
      await err(payments.orderForShare(t));
    });

    test('the organiser pays for everyone left', () async {
      final x = await split();
      await capture(await ok(payments.orderForShare(token(shareOf(x, 'aditi')))));
      final o = await ok(bookings.payRemaining(x.id));
      expect(o.amountPaise, shareOf(x, 'sahil').amountPaise * 2);
      await capture(o);
      expect(get(x.id).status, BookingStatus.confirmed);
      // Cancelling returns what each person paid, to the person who paid it.
      final total = get(x.id).totalPaise;
      final q = await ok(bookings.cancel(x.id));
      expect(q.totalPaise, total);
      expect(cashRefunded(x.id), total);
    });

    test('a friend who pays after the deadline gets it all back', () async {
      final x = await split();
      final o = await ok(payments.orderForShare(token(shareOf(x, 'sahil'))));
      clock.advance(x.holdExpiresAt!.difference(clock.now()) + const Duration(seconds: 1));
      await fns.expireHolds();
      await capture(o);
      expect(cashRefunded(x.id), o.amountPaise);
      expect(get(x.id).guests, 1);
    });
  });

  group('payment status', () {
    test('failed, retried, then done; a second capture is returned', () async {
      final r = await ok(bookings.createOrder(CheckoutRequest(slotId: plain().first.slot.id, guests: 2)));
      final first = r.order!;
      await fns.verifyPayment(first, const PaymentOutcome(PaymentOutcomeKind.failure));
      expect((await payments.watchPayment(first.orderId).first).stage, PaymentStage.failed);
      expect(get(r.booking.id).status, BookingStatus.pendingPayment);
      final second = await ok(payments.retryPayment(first.orderId));
      expect((await payments.watchPayment(second.orderId).first).stage, PaymentStage.processing);
      await capture(second);
      expect((await payments.watchPayment(second.orderId).first).stage, PaymentStage.done);
      expect(get(r.booking.id).status, BookingStatus.confirmed);
      await capture(first);
      expect((await payments.watchPayment(first.orderId).first).stage, PaymentStage.refunded);
      expect(cashRefunded(r.booking.id), first.amountPaise);
      expect(get(r.booking.id).status, BookingStatus.confirmed);
    });

    test('other people can’t open the organiser’s payment', () async {
      final r = await ok(bookings.createOrder(CheckoutRequest(slotId: plain().first.slot.id, guests: 1)));
      await signIn(b, SeedIds.user('aditi'));
      await expectLater(payments.watchPayment(r.order!.orderId).first, throwsA(isA<AppFailure>()));
    });

    test('at most 12 guests', () async {
      expect((await err(bookings.quote(CheckoutRequest(slotId: plain().first.slot.id, guests: 13)))).message, contains('12'));
    });
  });

  group('date change', () {
    /// Makes [s] cost [paise] a seat.
    void price(SlotVm s, int paise) => db.slotDiscounts.put(
      SlotDiscount(
        id: 'test-${s.slot.id}',
        slotId: s.slot.id,
        referencePricePaise: 89900,
        dealPricePaise: paise,
        percentOff: 10,
        startsAt: clock.now().subtract(const Duration(minutes: 1)),
        endsAt: s.slot.startsAt,
        createdBy: SeedIds.ravi,
      ),
    );

    test('same price moves at once, twice at most', () async {
      final days = plain();
      var x = await book();
      for (final to in days.skip(1).take(2)) {
        final r = await ok(bookings.changeDate(x.id, to.slot.id, priceDiffPaise: 0));
        expect(r.order, isNull);
        x = get(x.id);
        expect(x.slotId, to.slot.id);
      }
      expect(await ok(bookings.rescheduleOptions(x.id)), isEmpty);
      expect((await err(bookings.changeDate(x.id, days.first.slot.id, priceDiffPaise: 0))).code, 'no_change_left');
    });

    test('a cheaper session refunds the difference', () async {
      final to = plain()[1];
      final x = await book();
      price(to, 79900);
      final o = (await ok(bookings.rescheduleOptions(x.id))).firstWhere((o) => o.slot.slot.id == to.slot.id);
      expect(o.priceDiffPaise, -20000);
      await ok(bookings.changeDate(x.id, to.slot.id, priceDiffPaise: -20000));
      expect(cashRefunded(x.id), 20000);
      expect(get(x.id).totalPaise, x.totalPaise - 20000);
      // Cancelling later returns the rest, not the whole first payment.
      final q = await ok(bookings.cancel(x.id));
      expect(q.totalPaise, x.totalPaise - 20000);
      expect(cashRefunded(x.id), x.totalPaise);
    });

    test('a dearer session moves only once the difference is paid', () async {
      final days = plain();
      price(days.first, 69900);
      final x = await book(slotId: days.first.slot.id);
      final to = days[1].slot;
      final r = await ok(bookings.changeDate(x.id, to.id, priceDiffPaise: 40000));
      expect(r.order!.amountPaise, 40000);
      expect(get(x.id).slotId, days.first.slot.id);
      expect(db.slots.require(to.id).seatsHeld, to.seatsHeld + 2);
      await capture(r.order!);
      expect(get(x.id).slotId, to.id);
      expect(get(x.id).totalPaise, x.totalPaise + 40000);
      expect(db.slots.require(to.id).seatsHeld, to.seatsHeld);
      expect(db.slots.require(to.id).seatsBooked, to.seatsBooked + 2);
    });

    test('an unpaid change lets go of the new seats and keeps the old date', () async {
      final days = plain();
      price(days.first, 69900);
      final x = await book(slotId: days.first.slot.id);
      final to = days[1].slot;
      final r = await ok(bookings.changeDate(x.id, to.id, priceDiffPaise: 40000));
      clock.advance(const Duration(minutes: 20));
      await fns.expireHolds();
      expect(get(x.id).slotId, days.first.slot.id);
      expect(db.slots.require(to.id).seatsHeld, to.seatsHeld);
      expect((await payments.watchPayment(r.order!.orderId).first).stage, PaymentStage.ended);
      await capture(r.order!);
      expect(cashRefunded(x.id), 40000, reason: 'a late payment goes back');
      expect(get(x.id).status, BookingStatus.confirmed);
    });

    test('a price that changed meanwhile is refused', () async {
      final x = await book();
      expect((await err(bookings.changeDate(x.id, plain()[1].slot.id, priceDiffPaise: 100))).code, 'options_changed');
    });
  });

  test('waitlist: a freed seat is held for the person waiting for 30 minutes', () async {
    final s = plain().first.slot;
    final x = await book(slotId: s.id);
    db.slots.put(db.slots.require(s.id).copyWith(seatsBooked: s.capacity, seatsHeld: 0, status: SlotStatus.full));
    await signIn(b, SeedIds.user('aditi'));
    await ok(slots.joinWaitlist(s.id, 2));
    expect((await slots.watchWaitlist().first).keys, contains(s.id));
    await signIn(b, SeedIds.rohan);
    await ok(bookings.cancel(x.id));
    // Not for Rohan, but for Aditi.
    expect(b.slotVm(db.slots.require(s.id), forUser: SeedIds.rohan).seatsLeft, 0);
    final hers = b.slotVm(db.slots.require(s.id), forUser: SeedIds.user('aditi'));
    expect(hers.heldForYou, 2);
    expect(hers.heldForYouUntil, clock.now().add(const Duration(minutes: 30)));
    clock.advance(const Duration(minutes: 30, seconds: 1));
    await fns.expireHolds();
    expect(b.slotVm(db.slots.require(s.id), forUser: SeedIds.rohan).seatsLeft, 2);
  });
}
