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
    this.whatsappReminder = false,
  });

  /// The most guests in one booking.
  static const int maxGuests = 12;

  final String slotId;
  final int guests;
  final String? promoCode;

  /// Friends who'll pay a share (split). Names for non-users.
  final List<String> friendUserIds;
  final List<String> friendNames;
  final bool useCredits;
  final List<String> guestNames;
  final String? note;

  /// They asked to be reminded on WhatsApp.
  final bool whatsappReminder;

  int get payers => 1 + friendUserIds.length + friendNames.length;
}

/// Server-computed quote for checkout.
class CheckoutQuote {
  const CheckoutQuote({
    required this.quote,
    required this.slot,
    required this.experience,
    required this.creditsAvailablePaise,
    this.promo,
    this.viaHostLink = false,
  });

  final PriceQuote quote;
  final SlotVm slot;
  final Experience experience;
  final int creditsAvailablePaise;
  final PromoCheck? promo;

  /// A new customer's first booking, from the host's own link.
  final bool viaHostLink;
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

/// Another session a booking can move to (`reschedule_options`).
class RescheduleOption {
  const RescheduleOption({required this.slot, required this.seatPricePaise, required this.priceDiffPaise});

  final SlotVm slot;
  final int seatPricePaise;

  /// For the whole booking. Positive: pay more. Negative: money back.
  final int priceDiffPaise;
}

class DateChangeResult {
  const DateChangeResult({required this.booking, this.order});

  final Booking booking;

  /// Set when the difference must be paid before the booking moves.
  final GatewayOrder? order;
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

  /// Sessions this booking can move to. Empty when it can't move any more.
  Future<AppResult<List<RescheduleOption>>> rescheduleOptions(String bookingId);

  /// Moves the booking, or returns an order when there is more to pay. Fails
  /// if the difference is no longer [priceDiffPaise].
  Future<AppResult<DateChangeResult>> changeDate(String bookingId, String newSlotId, {required int priceDiffPaise});

  /// Moves to the date the host offered. Say no with [cancel].
  Future<AppResult<void>> acceptOffer(String bookingId);

  /// Takes an unpaid friend out of a split booking.
  Future<AppResult<void>> dropSeat(String shareId);

  /// Turns the WhatsApp reminder on or off. Organiser only.
  Future<AppResult<void>> setWhatsappReminder(String bookingId, bool on);

  /// Nudges a friend. Returns a message with their payment link.
  Future<AppResult<String>> remindFriend(String shareId);
  Future<AppResult<InvoiceVm>> invoice(String bookingId);
}
