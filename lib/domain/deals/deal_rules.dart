import '../../core/money.dart';
import '../../data/models/price_history.dart';
import '../pricing/pricing_engine.dart';

enum DealFailure {
  outsideWindow('outside_window', 'Deals can only be added to sessions starting in the next 72 hours.'),
  tooDeep('too_deep', 'Deals can be at most 40% off.'),
  tooShallow('too_shallow', 'Deals start at 5% off.'),
  belowMinimum('below_minimum', 'That would take the price below the minimum for this category.'),
  priceRaised('price_raised', 'The price went up in the last 30 days, so a deal can’t be added yet.'),
  slotFull('slot_full', 'This session is already full.'),
  alreadyStarted('already_started', 'This session has already started.');

  const DealFailure(this.code, this.message);
  final String code;
  final String message;
}

class DealCheck {
  const DealCheck.ok({required this.referencePricePaise, required this.dealPricePaise}) : failure = null;
  const DealCheck.fail(this.failure) : referencePricePaise = 0, dealPricePaise = 0;

  final DealFailure? failure;
  final Paise referencePricePaise;
  final Paise dealPricePaise;

  bool get isOk => failure == null;

  /// Per-seat discount.
  Paise get savingPaise => referencePricePaise - dealPricePaise;
}

/// Deal rules (BUILD_PROMPT §10 "Deal rules").
abstract final class DealRules {
  /// Deal price = floorToRupee(reference × (100 − pct) / 100). ₹899 @30% → ₹629.
  static Paise dealPrice(Paise reference, int percentOff) => Money.floorToRupee(reference * (100 - percentOff) ~/ 100);

  static DealCheck validate({
    required DateTime now,
    required DateTime slotStartsAt,
    required int percentOff,
    required Paise currentPricePaise,
    required Paise categoryMinPricePaise,
    required Iterable<PriceHistory> history,
    required int seatsLeft,
    int windowHours = 72,
    int maxPercent = 40,
    int referenceDays = 30,
  }) {
    if (!slotStartsAt.isAfter(now)) return const DealCheck.fail(DealFailure.alreadyStarted);
    if (slotStartsAt.isAfter(now.add(Duration(hours: windowHours)))) {
      return const DealCheck.fail(DealFailure.outsideWindow);
    }
    if (percentOff < 5) return const DealCheck.fail(DealFailure.tooShallow);
    if (percentOff > maxPercent) return const DealCheck.fail(DealFailure.tooDeep);
    if (seatsLeft <= 0) return const DealCheck.fail(DealFailure.slotFull);
    final reference = referencePrice(history: history, currentPricePaise: currentPricePaise, now: now, referenceDays: referenceDays);
    if (reference == null) return const DealCheck.fail(DealFailure.priceRaised);
    final price = dealPrice(reference, percentOff);
    if (price < categoryMinPricePaise) return const DealCheck.fail(DealFailure.belowMinimum);
    return DealCheck.ok(referencePricePaise: reference, dealPricePaise: price);
  }

  /// The price that held for the whole last [referenceDays]; null if it was
  /// raised in that window (no inflated "was" prices).
  static Paise? referencePrice({required Iterable<PriceHistory> history, required Paise currentPricePaise, required DateTime now, int referenceDays = 30}) {
    final windowStart = now.subtract(Duration(days: referenceDays));
    final sorted = history.toList()..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    Paise? previous;
    for (final h in sorted) {
      if (h.effectiveFrom.isAfter(windowStart) && !h.effectiveFrom.isAfter(now)) {
        if (previous != null && h.pricePaise > previous) return null;
      }
      if (!h.effectiveFrom.isAfter(now)) previous = h.pricePaise;
    }
    return currentPricePaise;
  }

  /// Flag listings with deals on more than half their slots in a month.
  static bool isOverusing({required int slotsInMonth, required int dealSlotsInMonth}) => slotsInMonth > 0 && dealSlotsInMonth * 2 > slotsInMonth;

  /// Host earning per seat at the deal price for a given commission rate.
  static Paise hostEarningPerSeat(Paise dealPricePaise, int rateBps) =>
      PricingEngine.hostShare(dealPricePaise, PricingEngine.commission(dealPricePaise, rateBps));
}
