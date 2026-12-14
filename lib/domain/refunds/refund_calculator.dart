import '../../core/money.dart';
import '../pricing/pricing_engine.dart';

/// One payer's money on a booking.
class PayerPaid {
  const PayerPaid({required this.shareId, required this.payerName, required this.cashPaise, required this.creditsPaise, this.userId});

  final String? shareId;
  final String? userId;
  final String payerName;
  final Paise cashPaise;
  final Paise creditsPaise;
}

class PayerRefund {
  const PayerRefund({required this.payer, required this.cashPaise, required this.creditsPaise});

  final PayerPaid payer;
  final Paise cashPaise;
  final Paise creditsPaise;
}

class RefundQuote {
  const RefundQuote({
    required this.eligible,
    required this.payerRefunds,
    required this.goodwillCreditPaise,
    required this.lostDiscountPaise,
    required this.newTotalPaise,
    required this.reason,
  });

  /// False when cancelled inside the cancellation window (no refund).
  final bool eligible;
  final List<PayerRefund> payerRefunds;

  /// ₹200 when the host cancels.
  final Paise goodwillCreditPaise;

  /// On partial cancellation: discount lost because the promo no longer
  /// qualifies, deducted from the refund (shown before confirming).
  final Paise lostDiscountPaise;

  /// Booking total after a partial cancellation (0 for full).
  final Paise newTotalPaise;
  final String reason;

  Paise get cashPaise => payerRefunds.fold(0, (a, r) => a + r.cashPaise);
  Paise get creditsPaise => payerRefunds.fold(0, (a, r) => a + r.creditsPaise);
  Paise get totalPaise => cashPaise + creditsPaise;
}

/// Refund rules (BUILD_PROMPT §10.9).
abstract final class RefundCalculator {
  static const Paise hostCancelGoodwillPaise = 20000;

  /// Full refund if cancelled ≥ cancellation_hours before start, else 0.
  static bool isRefundable({required DateTime now, required DateTime startsAt, required int cancellationHours}) =>
      !now.isAfter(startsAt.subtract(Duration(hours: cancellationHours)));

  /// Whole-booking cancellation. Each payer gets back their own cash and
  /// credits. Host cancellation is always a full refund + goodwill credit.
  static RefundQuote full({
    required List<PayerPaid> payers,
    required DateTime now,
    required DateTime startsAt,
    required int cancellationHours,
    bool byHost = false,
  }) {
    final eligible = byHost || isRefundable(now: now, startsAt: startsAt, cancellationHours: cancellationHours);
    return RefundQuote(
      eligible: eligible,
      payerRefunds: <PayerRefund>[
        for (final p in payers)
          PayerRefund(payer: p, cashPaise: eligible ? p.cashPaise : 0, creditsPaise: eligible ? p.creditsPaise : 0),
      ],
      goodwillCreditPaise: byHost ? hostCancelGoodwillPaise : 0,
      lostDiscountPaise: 0,
      newTotalPaise: 0,
      reason: byHost
          ? 'Host cancelled: full refund plus ${Money.format(hostCancelGoodwillPaise)} credit'
          : eligible
              ? 'Cancelled at least $cancellationHours h before start: full refund'
              : 'Cancelled less than $cancellationHours h before start: no refund',
    );
  }

  /// Removing guests. Re-runs steps 2–5 for the new count. The refund goes to
  /// the organiser: oldTotal − newTotal, where newTotal loses the promo if it
  /// no longer qualifies ([newDiscountPaise] = 0). Cash first, then credits.
  static RefundQuote partial({
    required PayerPaid organiser,
    required Paise seatPricePaise,
    required int oldGuests,
    required int newGuests,
    required Paise oldDiscountPaise,
    required Paise newDiscountPaise,
    required bool promoStillQualifies,
    required DateTime now,
    required DateTime startsAt,
    required int cancellationHours,
  }) {
    assert(newGuests >= 1 && newGuests < oldGuests, 'partial cancellation keeps at least one guest');
    final eligible = isRefundable(now: now, startsAt: startsAt, cancellationHours: cancellationHours);
    final oldTotal = seatPricePaise * oldGuests - oldDiscountPaise;
    final newSubtotal = seatPricePaise * newGuests;
    final keptDiscount = promoStillQualifies ? (newDiscountPaise > newSubtotal ? newSubtotal : newDiscountPaise) : 0;
    final newTotal = newSubtotal - keptDiscount;
    // What the discount would have been had the promo still applied.
    final hypothetical = promoStillQualifies ? keptDiscount : (newDiscountPaise > newSubtotal ? newSubtotal : newDiscountPaise);
    final lost = promoStillQualifies ? 0 : hypothetical;
    final refundable = eligible ? (oldTotal - newTotal).clamp(0, oldTotal) : 0;
    final cash = refundable < organiser.cashPaise ? refundable : organiser.cashPaise;
    final credits = refundable - cash;
    return RefundQuote(
      eligible: eligible,
      payerRefunds: <PayerRefund>[PayerRefund(payer: organiser, cashPaise: cash, creditsPaise: credits)],
      goodwillCreditPaise: 0,
      lostDiscountPaise: eligible ? lost : 0,
      newTotalPaise: newTotal,
      reason: eligible ? 'Removed ${oldGuests - newGuests} guest(s)' : 'Inside the cancellation window: no refund',
    );
  }

  /// Convenience for callers that only have totals: split the new total.
  static (Paise organiser, Paise friend) resplit(Paise total, int payers) => PricingEngine.split(total, payers);
}
