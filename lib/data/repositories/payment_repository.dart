import '../../core/result.dart';
import '../models/models.dart';
import 'booking_repository.dart';
import 'payment_gateway.dart';

/// A payment row with its booking context (Payments and invoices).
class PaymentHistoryVm {
  const PaymentHistoryVm({
    required this.payment,
    required this.experienceTitle,
    required this.bookingCode,
    required this.bookingId,
    this.refunds = const <Refund>[],
  });

  final Payment payment;
  final String experienceTitle;
  final String bookingCode;
  final String bookingId;
  final List<Refund> refunds;
}

/// What a friend sees when opening a pay link.
class ShareLinkVm {
  const ShareLinkVm({required this.share, required this.detail, required this.organiserName, required this.isOrganiser});

  final PaymentShare share;
  final BookingDetailVm detail;
  final String organiserName;

  /// The organiser is checking what friends see.
  final bool isOrganiser;
}

enum PaymentPurpose {
  /// The organiser's own payment.
  booking,

  /// A friend paying from their link.
  friendShare,

  /// The organiser paying for friends who haven't.
  friendsShares,

  /// The difference for a dearer session.
  dateChange,
}

enum PaymentStage {
  /// Waiting for the bank or a UPI approval.
  processing,

  /// Declined; the seats are still held.
  failed,

  /// The money arrived and was used.
  done,

  /// The money arrived too late or twice and went back.
  refunded,

  /// The seats are no longer held.
  ended,
}

/// One payment, as the backend sees it.
class PaymentStatusVm {
  const PaymentStatusVm({
    required this.payment,
    required this.purpose,
    required this.stage,
    required this.booking,
    required this.experience,
    required this.slot,
    this.holdExpiresAt,
    this.shareToken,
  });

  final Payment payment;
  final PaymentPurpose purpose;
  final PaymentStage stage;
  final Booking booking;
  final Experience experience;

  /// The session being paid for (the new one for a date change).
  final Slot slot;
  final DateTime? holdExpiresAt;
  final String? shareToken;

  int get seats => purpose == PaymentPurpose.friendShare ? 1 : booking.guests;
}

abstract interface class PaymentRepository {
  Stream<List<PaymentMethod>> watchMethods();
  Future<AppResult<PaymentMethod>> addUpi(String handle);
  Future<AppResult<PaymentMethod>> addCard(CardToken token);
  Future<AppResult<void>> removeMethod(String id);
  Future<AppResult<void>> setDefault(String id);

  Stream<List<PaymentHistoryVm>> watchHistory();

  /// Sends the gateway result to the backend (verify-payment); the booking
  /// is confirmed when the webhook arrives.
  Future<AppResult<void>> verify(GatewayOrder order, PaymentOutcome outcome);

  /// Follows one payment until the backend has settled it.
  Stream<PaymentStatusVm> watchPayment(String orderId);

  /// A new order for a payment that failed, while the seats are held.
  Future<AppResult<GatewayOrder>> retryPayment(String orderId);

  /// Pay link (`/pay/<token>`).
  Stream<ShareLinkVm> watchShare(String token);

  /// "I can't make it": gives the seat back. Nothing is charged.
  Future<AppResult<void>> declineShare(String token);
  Future<AppResult<GatewayOrder>> orderForShare(String token);
}
