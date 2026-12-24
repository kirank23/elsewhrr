import 'dart:async';

import '../../../core/ids.dart';
import '../../../core/money.dart';
import '../../../domain/credits/credit_allocator.dart';
import '../../../domain/refunds/refund_calculator.dart';
import '../../enums/enums.dart';
import '../../models/models.dart';
import '../mock_database.dart';
import 'booking_functions.dart';
import 'function_base.dart';

/// Writes refunds for cancellations, dropped seats, date changes and money
/// that arrived too late. Every refund goes back to the payment it came from.
class RefundWriter {
  RefundWriter(this.fn);

  final MockFunction fn;
  MockDatabase get db => fn.db;

  /// What is left of a payment after refunds.
  int netOf(Payment p) => p.status != PaymentStatus.captured && p.status != PaymentStatus.partiallyRefunded
      ? 0
      : p.amountPaise - db.refunds.where((r) => r.paymentId == p.id).fold<int>(0, (a, r) => a + r.amountPaise);

  String? _organiserShareId(Booking b) => db.paymentShares.firstWhere((s) => s.bookingId == b.id && s.paymentLinkUrl == null)?.id;

  /// The share a payment belongs to. Null is the organiser, who also pays for
  /// friends and for date changes.
  String? _payerKey(Payment p, String? organiserShareId) => p.shareId == organiserShareId ? null : p.shareId;

  /// Who has money in a booking, net of refunds. The organiser comes first.
  List<PayerPaid> payersOf(Booking b) {
    final organiserShare = _organiserShareId(b);
    final cash = <String?, int>{};
    for (final p in db.payments.where((p) => p.bookingId == b.id)) {
      final key = _payerKey(p, organiserShare);
      cash[key] = (cash[key] ?? 0) + netOf(p);
    }
    final returned = db.refunds.where((r) => r.bookingId == b.id).fold<int>(0, (a, r) => a + r.creditsReturnedPaise);
    return <PayerPaid>[
      PayerPaid(
        shareId: organiserShare,
        userId: b.userId,
        payerName: fn.backend.displayName(b.userId),
        cashPaise: cash[null] ?? 0,
        creditsPaise: b.creditsUsedPaise - returned,
      ),
      for (final s in db.paymentShares.where((s) => s.bookingId == b.id && s.id != organiserShare))
        if ((cash[s.id] ?? 0) > 0) PayerPaid(shareId: s.id, userId: s.payerUserId, payerName: s.payerName, cashPaise: cash[s.id]!, creditsPaise: 0),
    ];
  }

  /// Writes refunds (pending → processed after 2 s) and returns credits.
  void apply(Booking b, RefundQuote quote, PaymentWebhookFn webhook, {String reason = 'Cancellation'}) {
    final organiserShare = _organiserShareId(b);
    for (final r in quote.payerRefunds) {
      var credits = r.creditsPaise;
      var left = r.cashPaise;
      final key = r.payer.shareId == organiserShare ? null : r.payer.shareId;
      final payments = db.payments.where((p) => p.bookingId == b.id && _payerKey(p, organiserShare) == key && netOf(p) > 0).toList()
        ..sort((a, c) => c.createdAt.compareTo(a.createdAt));
      for (final p in payments) {
        if (left <= 0) break;
        final net = netOf(p);
        final amount = left < net ? left : net;
        _write(b, p, amount, credits, reason, webhook);
        credits = 0;
        left -= amount;
      }
      if (credits > 0) _write(b, null, 0, credits, reason, webhook);
      final cash = r.cashPaise - left;
      if (cash > 0 && r.payer.userId != null) _tell(r.payer.userId!, cash);
      if (r.creditsPaise > 0 && r.payer.userId != null) _returnCredits(b, r.payer.userId!, r.creditsPaise);
    }
  }

  /// Gives back money that didn't buy a seat.
  void returnPayment(Booking b, Payment p, int amount, PaymentWebhookFn webhook) {
    _write(b, p, amount, 0, 'Paid twice or after the hold ended', webhook);
    final payer = p.shareId == null ? b.userId : db.paymentShares.require(p.shareId!).payerUserId;
    if (payer != null) _tell(payer, amount);
  }

  /// A cancelled booking gives its promo code back.
  void returnPromo(Booking b) {
    for (final r in db.promoRedemptions.where((r) => r.bookingId == b.id)) {
      db.promoRedemptions.remove(r.id);
      final promo = db.promoCodes.require(r.promoCodeId);
      db.promoCodes.put(promo.copyWith(usedCount: promo.usedCount > 0 ? promo.usedCount - 1 : 0));
    }
  }

  void _write(Booking b, Payment? p, int amount, int credits, String reason, PaymentWebhookFn webhook) {
    final refund = Refund(
      id: Ids.uuid(),
      bookingId: b.id,
      paymentId: p?.id,
      amountPaise: amount,
      creditsReturnedPaise: credits,
      reason: reason,
      createdAt: fn.now,
    );
    if (p != null) {
      final rest = netOf(p) - amount;
      db.payments.put(p.copyWith(status: rest <= 0 ? PaymentStatus.refunded : PaymentStatus.partiallyRefunded));
    }
    db.refunds.put(refund);
    unawaited(
      Future<void>.delayed(const Duration(seconds: 2), () => webhook.handle(eventId: 'evt_rfnd_${refund.id}', type: 'refund.processed', refundId: refund.id)),
    );
  }

  void _tell(String userId, int amount) => fn.notify(
    userId,
    NotificationType.payment,
    'Refund on its way',
    '${Money.format(amount)} is being refunded to your original payment method.',
    '/account/payments',
  );

  /// Credits come back with their original expiry (or 30 days if expired).
  void _returnCredits(Booking b, String userId, int amount) {
    final used = db.creditLedger.where((c) => c.bookingId == b.id && c.userId == userId && c.amountPaise < 0);
    DateTime? originalExpiry;
    for (final u in used) {
      final buckets = db.creditLedger.where((c) => c.userId == userId && c.amountPaise > 0 && c.createdAt.isBefore(u.createdAt));
      for (final bk in buckets) {
        if (bk.expiresAt != null && (originalExpiry == null || bk.expiresAt!.isBefore(originalExpiry))) originalExpiry = bk.expiresAt;
      }
    }
    db.creditLedger.put(
      CreditLedger(
        id: Ids.uuid(),
        userId: userId,
        amountPaise: amount,
        reason: CreditReason.refundReturn,
        bookingId: b.id,
        note: 'Credits returned from ${b.code}',
        expiresAt: CreditAllocator.returnExpiry(originalExpiry, fn.now) ?? fn.now.add(const Duration(days: 365)),
        createdAt: fn.now,
      ),
    );
  }
}
