import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/clock.dart';
import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_auth.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_booking_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/repositories.dart';
import 'package:elsewhrr/domain/commission/host_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/test_backend.dart';

/// Hosts' own links: new people only, once, for exactly the payment fee.
void main() {
  test('the standard fee on ₹1,000 is ₹20 and ₹3.60 GST', () {
    expect(HostLink.standardFee(100000), (fee: 2360, tax: 360));
    expect(HostLink.split(100000, fee: 2360, tax: 360), (commission: 2000, hostShare: 97640));
  });

  test('the shared link opens the activity and carries the mark', () {
    expect(Routes.fromDeepLink(Routes.hostLink('x')), '/experience/x?from=host');
  });

  group('booking', () {
    late MockBackend b;
    late MockFunctions fns;
    late MockDatabase db;
    late FixedClock clock;
    late MockAuthRepository auth;
    late MockBookingRepository bookings;
    const slug = 'koli-village-sunrise-walk';
    var phones = 0;

    setUp(() async {
      final (backend, f, c) = await testBackend();
      b = backend;
      clock = c;
      fns = f..verifyPayment.capturedDelay = Duration.zero;
      db = b.db;
      auth = MockAuthRepository(b, fns);
      bookings = MockBookingRepository(b, fns);
    });

    Future<T> ok<T>(Future<AppResult<T>> f) async => (await f).fold((v) => v, (e) => fail(e.message));
    Future<void> capture(GatewayOrder o) async {
      await fns.verifyPayment(o, const PaymentOutcome(PaymentOutcomeKind.success, method: 'upi_app'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    Future<String> join({bool viaLink = true}) async {
      await auth.signOut();
      if (viaLink) await auth.openedHostLink(slug);
      final phone = '98000${(10000 + phones++).toString()}';
      await ok(auth.sendOtp(phone, OtpChannel.whatsapp));
      return (await ok(auth.verifyOtp(phone, '123456'))).userId;
    }

    List<SlotVm> open([String s = slug]) => b.upcomingSlots(SeedIds.experience(s)).where((x) => !x.hasDeal && x.seatsLeft >= 4).toList();
    Future<Booking> book({int guests = 2, String experience = slug}) async {
      final r = await ok(bookings.createOrder(CheckoutRequest(slotId: open(experience).first.slot.id, guests: guests)));
      await capture(r.order!);
      return db.bookings.require(r.booking.id);
    }

    int feesOf(Booking x) => db.payments.where((p) => p.bookingId == x.id).fold(0, (a, p) => a + (p.gatewayFeePaise ?? 0));

    test('a new person’s first booking costs the host exactly the payment fee', () async {
      await join();
      final x = await book();
      expect(x.status, BookingStatus.confirmed);
      expect(x.viaHostLink, isTrue);
      expect(feesOf(x), greaterThan(0));
      expect(x.totalPaise - x.hostSharePaise, feesOf(x));
      expect(db.payouts.firstWhere((p) => p.bookingId == x.id)!.amountPaise, x.hostSharePaise);
      expect(x.earnedCommissionPaise, 0);
    });

    test('Razorpay’s own figures are used when they differ from the standard fee', () async {
      await join();
      final x = await book();
      final p = db.payments.firstWhere((p) => p.bookingId == x.id)!;
      db.payments.put(p.copyWith(gatewayFeePaise: 4321, gatewayTaxPaise: 659));
      expect(b.commissionOn(x, x.commissionBasePaise), (commission: 3662, hostShare: x.commissionBasePaise - 4321));
    });

    test('it can’t be repeated', () async {
      await join();
      expect((await book()).viaHostLink, isTrue);
      final again = await book();
      expect(again.viaHostLink, isFalse);
      expect(again.earnedCommissionPaise, greaterThan(0));
    });

    test('people already on Elsewhrr never count', () async {
      await auth.signOut();
      await auth.openedHostLink(slug);
      await ok(auth.switchUser(SeedIds.rohan));
      // Signed in, opening it again changes nothing either.
      await auth.openedHostLink(slug);
      expect((await book()).viaHostLink, isFalse);
      // And it isn't left behind for the next account on the phone.
      final next = await join(viaLink: false);
      expect(db.profiles.require(next).joinedViaHostId, isNull);
      expect((await book()).viaHostLink, isFalse);
    });

    test('only that host, only for 7 days, only while it’s on', () async {
      final id = await join();
      final host = db.profiles.require(id).joinedViaHostId!;
      final other = db.hosts.firstWhere((h) => h.id != host)!.id;
      expect(b.hostLinkApplies(id, host), isTrue);
      expect(b.hostLinkApplies(id, other), isFalse);
      b.setHostLinksOn(false);
      expect(b.hostLinkApplies(id, host), isFalse);
      b.setHostLinksOn(true);
      db.profiles.put(db.profiles.require(id).copyWith(phoneE164: null));
      expect(b.hostLinkApplies(id, host), isFalse, reason: 'no verified phone');
      db.profiles.put(db.profiles.require(id).copyWith(phoneE164: '+919800099999'));
      clock.advance(HostLink.lasts);
      expect(b.hostLinkApplies(id, host), isFalse);
    });

    test('two checkouts open at once: only the first one paid counts', () async {
      await join();
      final slots = open();
      final one = await ok(bookings.createOrder(CheckoutRequest(slotId: slots[0].slot.id, guests: 1)));
      final two = await ok(bookings.createOrder(CheckoutRequest(slotId: slots[1].slot.id, guests: 1)));
      await capture(two.order!);
      await capture(one.order!);
      final first = db.bookings.require(two.booking.id), late = db.bookings.require(one.booking.id);
      expect((first.viaHostLink, late.viaHostLink), (true, false));
      expect(late.commissionPaise, greaterThan(late.commissionBasePaise ~/ 20));
      expect(db.payouts.firstWhere((p) => p.bookingId == late.id)!.amountPaise, late.hostSharePaise);
    });

    test('a split pays the fee on every share, and dropped seats leave nothing to cover', () async {
      final me = await join();
      final payments = MockPaymentRepository(b, fns);
      final r = await ok(
        bookings.createOrder(CheckoutRequest(slotId: open().first.slot.id, guests: 3, friendUserIds: <String>[SeedIds.user('aditi'), SeedIds.user('sahil')])),
      );
      await capture(r.order!);
      final share = db.paymentShares.firstWhere((s) => s.bookingId == r.booking.id && s.payerUserId == SeedIds.user('aditi'))!;
      await capture(await ok(payments.orderForShare(Uri.parse(share.paymentLinkUrl!).pathSegments.last)));
      await signIn(b, me);
      clock.advance(db.bookings.require(r.booking.id).holdExpiresAt!.difference(clock.now()) + const Duration(seconds: 1));
      await fns.expireHolds();
      final x = db.bookings.require(r.booking.id);
      expect((x.status, x.guests, x.viaHostLink), (BookingStatus.confirmed, 2, true));
      expect(db.payments.where((p) => p.bookingId == x.id && p.status == PaymentStatus.captured).length, 2);
      expect(x.hostSharePaise, x.totalPaise - feesOf(x));
    });

    test('our codes and credits aren’t given on top', () async {
      final id = await join();
      db.creditLedger.put(CreditLedger(id: 'c1', userId: id, amountPaise: 50000, reason: CreditReason.welcome, createdAt: clock.now()));
      final code = db.promoCodes.firstWhere((p) => p.fundedBy == FundedBy.platform)!;
      db.promoCodes.put(
        PromoCode(
          id: 'p1',
          code: 'OURS',
          title: 'Ours',
          type: PromoType.fixed,
          amountOffPaise: 1000,
          startsAt: code.startsAt.subtract(const Duration(days: 900)),
          endsAt: clock.now().add(const Duration(days: 30)),
        ),
      );
      final q = await ok(bookings.quote(CheckoutRequest(slotId: open().first.slot.id, guests: 2, promoCode: 'OURS', useCredits: true)));
      expect(q.promo!.isOk, isFalse);
      expect((q.creditsAvailablePaise, q.quote.creditsUsedPaise, q.quote.promoDiscountPaise), (0, 0, 0));
    });

    test('a full refund leaves the host with nothing to pay', () async {
      await join();
      final x = await book();
      await ok(bookings.cancel(x.id, reason: 'Plans changed'));
      final after = db.bookings.require(x.id);
      expect(after.hostSharePaise, greaterThanOrEqualTo(0));
      expect(after.commissionPaise + after.hostSharePaise, lessThanOrEqualTo(after.commissionBasePaise));
    });
  });

  testWidgets('Host: share from the listing, and the admin switch hides it', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: const Size(390, 2400));
    await h.visit(Routes.hostListings);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Share my link'), findsWidgets);
    expect(find.text('Bring new guests, pay no commission'), findsOneWidget);
    h.backend.setHostLinksOn(false);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Share my link'), findsNothing);
    expect(find.text('Bring new guests, pay no commission'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A visitor opening the link has it remembered until sign-up', (tester) async {
    final h = await AppHarness.pump(tester, size: const Size(390, 844));
    await h.visit(Routes.fromDeepLink(Routes.hostLink('koli-village-sunrise-walk')));
    await tester.pump(const Duration(seconds: 2));
    expect(h.backend.db.meta['opened_host_link'], isNotNull);
    await h.visit(Routes.explore);
    await tester.pump(const Duration(seconds: 2));
  });
}
