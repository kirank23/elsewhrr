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
    this.refundPercent = 100,
  });

  /// False when there is no refund at all.
  final bool eligible;

  /// 100, or less when cancelled after free cancellation ended. The host is
  /// paid for the rest.
  final int refundPercent;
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

  static Paise _part(Paise amount, int percent) => Money.divRoundHalfUp(amount * percent, 100 * Money.paisePerRupee) * Money.paisePerRupee;

  static int percentFor({required DateTime now, required DateTime startsAt, required int cancellationHours, int lateRefundPercent = 0}) =>
      isRefundable(now: now, startsAt: startsAt, cancellationHours: cancellationHours)
      ? 100
      : now.isBefore(startsAt)
      ? lateRefundPercent
      : 0;

  /// Can they still cancel for a full refund?
  static bool isRefundable({required DateTime now, required DateTime startsAt, required int cancellationHours}) =>
      !now.isAfter(startsAt.subtract(Duration(hours: cancellationHours)));

  /// Whole-booking cancellation. Each payer gets back their own cash and
  /// credits. Host cancellation is always a full refund + goodwill credit.
  static RefundQuote full({
    required List<PayerPaid> payers,
    required DateTime now,
    required DateTime startsAt,
    required int cancellationHours,
    int lateRefundPercent = 0,
    bool byHost = false,
  }) {
    final percent = byHost ? 100 : percentFor(now: now, startsAt: startsAt, cancellationHours: cancellationHours, lateRefundPercent: lateRefundPercent);
    final eligible = percent > 0;
    Paise part(Paise amount) => percent == 100 ? amount : _part(amount, percent);
    return RefundQuote(
      eligible: eligible,
      refundPercent: percent,
      payerRefunds: <PayerRefund>[for (final p in payers) PayerRefund(payer: p, cashPaise: part(p.cashPaise), creditsPaise: part(p.creditsPaise))],
      goodwillCreditPaise: byHost ? hostCancelGoodwillPaise : 0,
      lostDiscountPaise: 0,
      newTotalPaise: 0,
      reason: byHost
          ? 'Host cancelled: full refund plus ${Money.format(hostCancelGoodwillPaise)} credit'
          : percent > 0 && percent < 100
          ? 'Cancelled less than $cancellationHours h before start: $percent% back'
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
    int lateRefundPercent = 0,
  }) {
    assert(newGuests >= 1 && newGuests < oldGuests, 'partial cancellation keeps at least one guest');
    final percent = percentFor(now: now, startsAt: startsAt, cancellationHours: cancellationHours, lateRefundPercent: lateRefundPercent);
    final eligible = percent > 0;
    final oldTotal = seatPricePaise * oldGuests - oldDiscountPaise;
    final newSubtotal = seatPricePaise * newGuests;
    final keptDiscount = promoStillQualifies ? (newDiscountPaise > newSubtotal ? newSubtotal : newDiscountPaise) : 0;
    final newTotal = newSubtotal - keptDiscount;
    // What the discount would have been had the promo still applied.
    final hypothetical = promoStillQualifies ? keptDiscount : (newDiscountPaise > newSubtotal ? newSubtotal : newDiscountPaise);
    final lost = promoStillQualifies ? 0 : hypothetical;
    final dropped = (oldTotal - newTotal).clamp(0, oldTotal);
    final refundable = percent == 100 ? dropped : _part(dropped, percent);
    final cash = refundable < organiser.cashPaise ? refundable : organiser.cashPaise;
    final credits = refundable - cash;
    return RefundQuote(
      eligible: eligible,
      refundPercent: percent,
      payerRefunds: <PayerRefund>[PayerRefund(payer: organiser, cashPaise: cash, creditsPaise: credits)],
      goodwillCreditPaise: 0,
      lostDiscountPaise: eligible ? lost : 0,
      newTotalPaise: newTotal,
      reason: eligible ? 'Removed ${oldGuests - newGuests} guest(s)' : 'Inside the cancellation window: no refund',
    );
  }

  /// Gives [amountPaise] back evenly, never more than someone paid. Cash
  /// first, then the organiser's credits. [payers] starts with the organiser.
  static RefundQuote shareOut({required List<PayerPaid> payers, required Paise amountPaise, required String reason}) {
    final (organiser, friend) = PricingEngine.split(amountPaise, payers.length);
    final cash = <Paise>[for (final (i, p) in payers.indexed) _min(i == 0 ? organiser : friend, p.cashPaise)];
    var left = amountPaise - cash.fold<int>(0, (a, c) => a + c);
    for (final (i, p) in payers.indexed) {
      final more = _min(left, p.cashPaise - cash[i]);
      cash[i] += more;
      left -= more;
    }
    return RefundQuote(
      eligible: true,
      payerRefunds: <PayerRefund>[
        for (final (i, p) in payers.indexed) PayerRefund(payer: p, cashPaise: cash[i], creditsPaise: i == 0 ? _min(left, p.creditsPaise) : 0),
      ],
      goodwillCreditPaise: 0,
      lostDiscountPaise: 0,
      newTotalPaise: 0,
      reason: reason,
    );
  }

  static Paise _min(Paise a, Paise b) => a < b ? a : b;

  /// Convenience for callers that only have totals: split the new total.
  static (Paise organiser, Paise friend) resplit(Paise total, int payers) => PricingEngine.split(total, payers);
}
