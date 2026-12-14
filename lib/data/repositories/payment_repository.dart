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
  const ShareLinkVm({required this.share, required this.booking, required this.experience, required this.slot, required this.organiserName});

  final PaymentShare share;
  final Booking booking;
  final Experience experience;
  final Slot slot;
  final String organiserName;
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

  /// Pay link (`/pay/<token>`).
  Future<AppResult<ShareLinkVm>> shareByToken(String token);
  Future<AppResult<GatewayOrder>> orderForShare(String token);
}
