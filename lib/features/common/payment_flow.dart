import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

/// What the app knows about a payment that the backend doesn't: whether the
/// person still has to approve it, and where the request went.
class PaymentHint {
  const PaymentHint({this.needsApproval = false, this.payTo});

  final bool needsApproval;
  final String? payTo;
}

abstract final class PaymentFlow {
  /// Opens the payment sheet for [order], reports the outcome to the backend
  /// and opens Payment status, which follows it from there. Closing the sheet
  /// without paying stays on this screen. Returns true if Payment status
  /// opened.
  static Future<bool> pay(BuildContext context, WidgetRef ref, GatewayOrder order, {bool replace = false}) async {
    final outcome = await ref.read(paymentGatewayProvider).openCheckout(context, order, demoMode: true);
    if (outcome.kind == PaymentOutcomeKind.cancelled) return false;
    final verified = await ref.read(paymentRepositoryProvider).verify(order, outcome);
    if (!context.mounted) return false;
    if (verified.failureOrNull case final f?) {
      Toast.show(context, f.message, kind: ToastKind.error);
      return false;
    }
    final hint = PaymentHint(needsApproval: outcome.kind == PaymentOutcomeKind.pending, payTo: outcome.payTo);
    final route = Routes.payment(order.orderId);
    replace ? context.pushReplacement(route, extra: hint) : context.push(route, extra: hint).ignore();
    return true;
  }

  /// Where a booking goes once its organiser has paid.
  static String afterPayment(Booking b) => switch (b.status) {
    BookingStatus.confirmed || BookingStatus.completed => Routes.bookingConfirmed(b.code),
    BookingStatus.awaitingFriends => Routes.splitWaiting(b.code),
    BookingStatus.cancelledByUser || BookingStatus.cancelledByHost => Routes.bookingCancelled(b.code),
    _ => Routes.booking(b.code),
  };
}
