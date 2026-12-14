import '../../core/result.dart';
import '../../domain/pricing/pricing_engine.dart';
import '../../domain/promos/promo_validator.dart';
import '../../domain/refunds/refund_calculator.dart';
import '../models/models.dart';

/// What the customer asked for at checkout. Prices are never sent: the
/// backend re-reads them.
class CheckoutRequest {
  const CheckoutRequest({
    required this.slotId,
    required this.guests,
    this.promoCode,
    this.friendUserIds = const <String>[],
    this.friendNames = const <String>[],
    this.useCredits = false,
    this.guestNames = const <String>[],
    this.note,
  });

  final String slotId;
  final int guests;
  final String? promoCode;

  /// Friends who'll pay a share (split). Names for non-users.
  final List<String> friendUserIds;
  final List<String> friendNames;
  final bool useCredits;
  final List<String> guestNames;
  final String? note;

  int get payers => 1 + friendUserIds.length + friendNames.length;
}

/// Server-computed quote for checkout.
class CheckoutQuote {
  const CheckoutQuote({required this.quote, required this.slot, required this.experience, required this.creditsAvailablePaise, this.promo});

  final PriceQuote quote;
  final SlotVm slot;
  final Experience experience;
  final int creditsAvailablePaise;
  final PromoCheck? promo;
}

/// An order for the payment gateway.
class GatewayOrder {
  const GatewayOrder({
    required this.orderId,
    required this.bookingId,
    required this.bookingCode,
    required this.amountPaise,
    required this.description,
    this.shareId,
    this.holdExpiresAt,
  });

  final String orderId;
  final String bookingId;
  final String bookingCode;
  final int amountPaise;
  final String description;
  final String? shareId;
  final DateTime? holdExpiresAt;
}

class OrderResult {
  const OrderResult({required this.booking, this.order});

  final Booking booking;

  /// Null when the organiser's share is fully covered by credits (₹0 skips the gateway).
  final GatewayOrder? order;
}

/// A trip in "My trips".
typedef TripVm = BookingDetailVm;

/// Invoice data for the PDF.
class InvoiceVm {
  const InvoiceVm({required this.detail, required this.customer, required this.invoiceNumber, required this.issuedAt});

  final BookingDetailVm detail;
  final Profile customer;
  final String invoiceNumber;
  final DateTime issuedAt;
}

abstract interface class BookingRepository {
  Future<AppResult<CheckoutQuote>> quote(CheckoutRequest request);
  Future<AppResult<OrderResult>> createOrder(CheckoutRequest request);

  /// Re-opens payment for an existing pending booking (same order id).
  Future<AppResult<GatewayOrder>> retryOrder(String bookingId);

  /// Organiser covers any unpaid friend shares.
  Future<AppResult<GatewayOrder>> payRemaining(String bookingId);

  Stream<List<TripVm>> watchMyTrips();
  Stream<BookingDetailVm?> watchBooking(String idOrCode);

  Future<AppResult<RefundQuote>> refundQuote(String bookingId, {int? newGuests});
  Future<AppResult<RefundQuote>> cancel(String bookingId, {String? reason});
  Future<AppResult<RefundQuote>> reduceGuests(String bookingId, int newGuests);
  Future<AppResult<Booking>> changeDate(String bookingId, String newSlotId);

  /// Returns the share's payment link (to share again).
  Future<AppResult<String>> remindFriend(String shareId);
  Future<AppResult<InvoiceVm>> invoice(String bookingId);
}
