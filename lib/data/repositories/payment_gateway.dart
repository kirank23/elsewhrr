import 'package:flutter/widgets.dart';

import 'booking_repository.dart';

enum PaymentOutcomeKind { success, failure, pending, cancelled }

class PaymentOutcome {
  const PaymentOutcome(this.kind, {this.paymentId, this.method, this.payTo, this.failureReason});

  final PaymentOutcomeKind kind;
  final String? paymentId;

  /// payment_method_type db value.
  final String? method;

  /// The UPI ID, app or bank that was asked to pay.
  final String? payTo;
  final String? failureReason;
}

/// A tokenised card returned by the gateway (never a full card number).
class CardToken {
  const CardToken({required this.token, required this.brand, required this.last4, required this.expiry});

  final String token;
  final String brand;
  final String last4;
  final String expiry;
}

/// Payment gateway. Mock today; Razorpay later implements the same interface.
abstract interface class PaymentGateway {
  Future<PaymentOutcome> openCheckout(BuildContext context, GatewayOrder order, {required bool demoMode});

  /// Opens the gateway's secure card form and returns a token.
  Future<CardToken?> tokeniseCard(BuildContext context);
}
