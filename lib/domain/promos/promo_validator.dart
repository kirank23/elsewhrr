import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/promo_codes.dart';

/// Why a promo code was rejected. `code` is the stable API value.
enum PromoFailure {
  notFound('not_found', 'We couldn’t find that code.'),
  expired('expired', 'This code has expired.'),
  minOrder('min_order', 'Add a little more to use this code.'),
  firstBookingOnly('first_booking_only', 'This code is for your first booking only.'),
  minGuests('min_guests', 'This code needs more guests.'),
  wrongCity('wrong_city', 'This code doesn’t work in this city.'),
  wrongCategory('wrong_category', 'This code doesn’t work for this kind of experience.'),
  limitReached('limit_reached', 'This code has been fully used.'),
  notWithDeals('not_with_deals', 'This code can’t be used with a last-minute deal.'),
  notWithHostLink('not_with_host_link', 'You came from a host’s link, so our codes start from your next booking.');

  const PromoFailure(this.code, this.message);

  final String code;
  final String message;
}

/// Everything the validator needs about the order and the user.
class PromoContext {
  const PromoContext({
    required this.now,
    required this.subtotalPaise,
    required this.guests,
    required this.cityId,
    required this.categoryId,
    required this.isDeal,
    required this.userCompletedOrPaidBookings,
    required this.userRedemptionsOfThisCode,
    this.givenPaise = 0,
  });

  final DateTime now;
  final Paise subtotalPaise;
  final int guests;
  final String cityId;
  final String categoryId;
  final bool isDeal;

  /// Bookings the user already has (for first-booking-only).
  final int userCompletedOrPaidBookings;
  final int userRedemptionsOfThisCode;

  /// What the code has given everyone so far, counted against its budget.
  final Paise givenPaise;
}

/// Result of validating a code: a discount, or a specific failure.
class PromoCheck {
  const PromoCheck.ok(this.discountPaise, this.fundedBy) : failure = null, detail = null;

  const PromoCheck.fail(this.failure, [this.detail]) : discountPaise = 0, fundedBy = null;

  final Paise discountPaise;
  final FundedBy? fundedBy;
  final PromoFailure? failure;

  /// Extra human detail, e.g. "Minimum order ₹500".
  final String? detail;

  bool get isOk => failure == null;

  String get message => detail == null ? (failure?.message ?? '') : '${failure!.message} $detail';
}

/// Validates a promo code and computes its discount (BUILD_PROMPT §10 step 3).
abstract final class PromoValidator {
  static PromoCheck validate(PromoCode? promo, PromoContext ctx) {
    if (promo == null) return const PromoCheck.fail(PromoFailure.notFound);
    if (!promo.isActive || ctx.now.isBefore(promo.startsAt) || !ctx.now.isBefore(promo.endsAt)) {
      return const PromoCheck.fail(PromoFailure.expired);
    }
    if (promo.totalLimit != null && promo.usedCount >= promo.totalLimit!) {
      return const PromoCheck.fail(PromoFailure.limitReached);
    }
    if (ctx.userRedemptionsOfThisCode >= promo.perUserLimit) {
      return const PromoCheck.fail(PromoFailure.limitReached, 'You’ve already used it.');
    }
    if (promo.firstBookingOnly && ctx.userCompletedOrPaidBookings > 0) {
      return const PromoCheck.fail(PromoFailure.firstBookingOnly);
    }
    if (promo.cityId != null && promo.cityId != ctx.cityId) {
      return const PromoCheck.fail(PromoFailure.wrongCity);
    }
    if (promo.categoryId != null && promo.categoryId != ctx.categoryId) {
      return const PromoCheck.fail(PromoFailure.wrongCategory);
    }
    if (ctx.isDeal && !promo.stacksWithDeals) {
      return const PromoCheck.fail(PromoFailure.notWithDeals);
    }
    if (ctx.guests < promo.minGuests) {
      return PromoCheck.fail(PromoFailure.minGuests, 'Minimum ${promo.minGuests} guests.');
    }
    if (ctx.subtotalPaise < promo.minOrderPaise) {
      return PromoCheck.fail(PromoFailure.minOrder, 'Minimum order ${Money.format(promo.minOrderPaise)}.');
    }
    final discount = discountFor(promo, ctx.subtotalPaise);
    // The last discount has to fit in what's left, so a code never goes over.
    if (promo.budgetPaise != null && ctx.givenPaise + discount > promo.budgetPaise!) {
      return const PromoCheck.fail(PromoFailure.limitReached);
    }
    return PromoCheck.ok(discount, promo.fundedBy);
  }

  /// Whether the budget has nothing left to give.
  static bool isSpent(PromoCode promo, Paise given) {
    final budget = promo.budgetPaise;
    if (budget == null) return false;
    return given >= budget || (promo.type == PromoType.fixed && given + (promo.amountOffPaise ?? 0) > budget);
  }

  /// Percent: min(floorToRupee(subtotal × pct / 100), cap). Fixed: min(amount, subtotal).
  static Paise discountFor(PromoCode promo, Paise subtotal) {
    switch (promo.type) {
      case PromoType.percent:
        final raw = Money.floorToRupee(subtotal * (promo.percentOff ?? 0) ~/ 100);
        final cap = promo.maxDiscountPaise;
        return cap == null ? raw : (raw < cap ? raw : cap);
      case PromoType.fixed:
        final amount = promo.amountOffPaise ?? 0;
        return amount < subtotal ? amount : subtotal;
    }
  }
}
