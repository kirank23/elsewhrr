import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

/// Opens the payment sheet for [order], verifies the outcome with the
/// backend and moves to the right screen. Returns the outcome kind (null if
/// the screen went away).
abstract final class PaymentFlow {
  static Future<PaymentOutcomeKind?> pay(BuildContext context, WidgetRef ref, GatewayOrder order, {String? successRoute, bool navigate = true}) async {
    final gateway = ref.read(paymentGatewayProvider);
    final outcome = await gateway.openCheckout(context, order, demoMode: true);
    if (outcome.kind == PaymentOutcomeKind.cancelled) return outcome.kind;
    final verified = await ref.read(paymentRepositoryProvider).verify(order, outcome);
    if (!context.mounted) return null;
    final failure = verified.failureOrNull;
    if (failure != null) {
      Toast.show(context, failure.message, kind: ToastKind.error);
      return PaymentOutcomeKind.failure;
    }
    switch (outcome.kind) {
      case PaymentOutcomeKind.success:
        if (navigate) context.go(successRoute ?? Routes.bookingConfirmed(order.bookingCode));
      case PaymentOutcomeKind.pending:
        if (navigate) context.go(Routes.paymentPending(order.bookingCode));
      case PaymentOutcomeKind.failure:
        final hold = order.holdExpiresAt;
        Toast.show(
          context,
          hold == null ? 'Payment didn’t go through. No money was taken.' : 'Payment didn’t go through. Your seats are held until ${hold.time}.',
          kind: ToastKind.error,
        );
      case PaymentOutcomeKind.cancelled:
        break;
    }
    return outcome.kind;
  }
}
