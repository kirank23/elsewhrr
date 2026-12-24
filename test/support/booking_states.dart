import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/repositories/mock_booking_repositories.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/data/repositories/repositories.dart';

const String koliSlug = 'koli-village-sunrise-walk';

/// Puts Rohan's bookings in the states the booking screens show. Runs real
/// backend functions, so call it inside `tester.runAsync`.
class BookingStates {
  BookingStates(this.b) : _fns = MockFunctions(b)..verifyPayment.capturedDelay = Duration.zero;

  final MockBackend b;
  final MockFunctions _fns;

  late final MockBookingRepository bookings = MockBookingRepository(b, _fns);
  late final MockPaymentRepository payments = MockPaymentRepository(b, _fns);

  static T _ok<T>(AppResult<T> r) => r.fold((v) => v, (f) => throw f);

  List<SlotVm> get sessions => b.upcomingSlots(SeedIds.experience(koliSlug)).where((s) => !s.hasDeal && s.seatsLeft >= 4).toList();

  Future<OrderResult> order({int guests = 2, bool split = false, String? promo}) async => _ok(
    await bookings.createOrder(
      CheckoutRequest(
        slotId: sessions.first.slot.id,
        guests: guests,
        promoCode: promo,
        friendUserIds: split ? <String>[SeedIds.user('aditi'), SeedIds.user('sahil'), SeedIds.user('neha')] : const <String>[],
      ),
    ),
  );

  Future<void> pay(GatewayOrder o, [PaymentOutcomeKind kind = PaymentOutcomeKind.success]) async {
    await _fns.verifyPayment(o, PaymentOutcome(kind, method: 'upi_id', payTo: 'rohan@okhdfc'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  Future<Booking> confirmed({int guests = 2}) async {
    final r = await order(guests: guests);
    await pay(r.order!);
    return b.db.bookings.require(r.booking.id);
  }

  List<PaymentShare> links(Booking x) => b.db.paymentShares.where((s) => s.bookingId == x.id && s.paymentLinkUrl != null);

  String token(PaymentShare s) => Uri.parse(s.paymentLinkUrl!).pathSegments.last;

  /// Four people; Rohan and the first [friendsPaid] friends have paid.
  Future<Booking> split({int friendsPaid = 1}) async {
    final r = await order(guests: 4, split: true, promo: 'MONSOON20');
    await pay(r.order!);
    for (final s in links(r.booking).take(friendsPaid)) {
      await pay(_ok(await payments.orderForShare(token(s))));
    }
    return b.db.bookings.require(r.booking.id);
  }

  Future<Booking> cancelled() async {
    final x = await split(friendsPaid: 3);
    _ok(await bookings.cancel(x.id, reason: 'Weather'));
    return b.db.bookings.require(x.id);
  }

  /// Booking codes are random; screenshots need the same one every time.
  String fixedCode(Booking x) {
    b.db.bookings.put(x.copyWith(code: 'EL-4821X'));
    return 'EL-4821X';
  }

  /// Makes a session cost [paise] a seat.
  void price(Slot s, int paise) => b.db.slotDiscounts.put(
    SlotDiscount(
      id: 'test-${s.id}',
      slotId: s.id,
      referencePricePaise: 89900,
      dealPricePaise: paise,
      percentOff: 100 - paise * 100 ~/ 89900,
      startsAt: b.now.subtract(const Duration(minutes: 1)),
      endsAt: s.startsAt,
      createdBy: SeedIds.ravi,
    ),
  );
}
