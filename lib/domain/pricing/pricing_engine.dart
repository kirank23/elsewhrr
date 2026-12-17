import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/slot_discounts.dart';
import '../commission/commission_resolver.dart';
import '../promos/promo_validator.dart';

/// Inputs re-read from the DB by the caller (never trusted from the client).
class PricingInput {
  const PricingInput({
    required this.experiencePricePaise,
    required this.guests,
    required this.at,
    required this.commission,
    this.deal,
    this.promo,
    this.payers = 1,
    this.organiserCreditsAvailablePaise = 0,
    this.useCredits = false,
  });

  final Paise experiencePricePaise;
  final int guests;

  /// Order time (deal activity is judged at this instant).
  final DateTime at;

  /// The slot's deal row, if any (active or not; the engine checks).
  final SlotDiscount? deal;

  /// Already-validated promo (`PromoCheck.isOk`), or null.
  final PromoCheck? promo;

  /// Organiser + friends paying. 1 = no split.
  final int payers;

  /// The organiser's spendable credit balance.
  final Paise organiserCreditsAvailablePaise;
  final bool useCredits;
  final ResolvedCommission commission;
}

/// Every number for a booking, all integer paise (BUILD_PROMPT §10).
class PriceQuote {
  const PriceQuote({
    required this.seatPricePaise,
    required this.referencePricePaise,
    required this.isDeal,
    required this.guests,
    required this.subtotalPaise,
    required this.promoDiscountPaise,
    required this.promoFundedBy,
    required this.totalPaise,
    required this.payers,
    required this.friendSharePaise,
    required this.organiserSharePaise,
    required this.creditsUsedPaise,
    required this.commissionBasePaise,
    required this.commissionRateBps,
    required this.commissionScope,
    required this.commissionRuleId,
    required this.commissionPaise,
    required this.hostSharePaise,
  });

  final Paise seatPricePaise;

  /// Experience list price (shown crossed out when [isDeal]).
  final Paise referencePricePaise;
  final bool isDeal;
  final int guests;
  final Paise subtotalPaise;
  final Paise promoDiscountPaise;
  final FundedBy? promoFundedBy;
  final Paise totalPaise;
  final int payers;

  /// What each friend pays (0 when not split).
  final Paise friendSharePaise;

  /// What the organiser's share is before credits.
  final Paise organiserSharePaise;

  /// Credits applied to the organiser's share.
  final Paise creditsUsedPaise;
  final Paise commissionBasePaise;
  final int commissionRateBps;
  final CommissionScope commissionScope;
  final String commissionRuleId;
  final Paise commissionPaise;
  final Paise hostSharePaise;

  /// Cash the organiser pays at the gateway. 0 skips the gateway.
  Paise get organiserCashPaise => organiserSharePaise - creditsUsedPaise;

  bool get isSplit => payers > 1;

  /// Platform-funded discount + credits the platform absorbs.
  Paise get platformFundedPaise => (promoFundedBy == FundedBy.platform ? promoDiscountPaise : 0) + creditsUsedPaise;

  /// Commission minus what the platform funded. Negative = loss-making.
  Paise get platformNetPaise => commissionPaise - platformFundedPaise;

  /// Loss guard (§10.10).
  bool get isLossMaking => platformFundedPaise > commissionPaise;

  /// All payer shares, organiser first. Always sums to [totalPaise].
  List<Paise> get shares => <Paise>[organiserSharePaise, for (int i = 1; i < payers; i++) friendSharePaise];
}

abstract final class PricingEngine {
  /// Is the deal live at [at]? A deal that ends while a customer pays is
  /// honoured if the order was created before it ended.
  static bool dealActive(SlotDiscount? d, DateTime at) => d != null && d.isActive && !at.isBefore(d.startsAt) && at.isBefore(d.endsAt);

  /// Step 1: seat price.
  static Paise seatPrice(Paise experiencePrice, SlotDiscount? deal, DateTime at) => dealActive(deal, at) ? deal!.dealPricePaise : experiencePrice;

  /// Step 5: split. Friends pay floorToRupee(total / payers); the organiser
  /// pays the remainder, so shares always sum to total.
  static (Paise organiser, Paise friend) split(Paise total, int payers) {
    if (payers <= 1) return (total, 0);
    final share = Money.floorToRupee(total ~/ payers);
    return (total - share * (payers - 1), share);
  }

  /// A split booking after unpaid payers are dropped. The seats kept are the
  /// ones the remaining money covers in full. With more guests than payers a
  /// share can cover part of a seat; the organiser gets that part back.
  static ({int guests, Paise totalPaise, Paise refundPaise}) afterDrop({
    required int guests,
    required int payers,
    required int payersLeft,
    required Paise totalPaise,
    required Paise keptPaise,
  }) {
    final seats = (guests * keptPaise ~/ totalPaise).clamp(payersLeft, guests);
    final worth = (totalPaise * seats / guests).ceil();
    final refund = guests > payers && keptPaise > worth ? Money.floorToRupee(keptPaise - worth) : 0;
    return (guests: seats, totalPaise: keptPaise - refund, refundPaise: refund);
  }

  /// Step 7: commission = roundToRupee(base × rate / 10000), half up.
  static Paise commission(Paise base, int rateBps) => Money.divRoundHalfUp(base * rateBps, 10000 * Money.paisePerRupee) * Money.paisePerRupee;

  static const int gstOnFeeBps = 1800;

  /// GST on Elsewhrr's fee, taken from the host's share. ₹162 → ₹29.
  static Paise gstOnFee(Paise commissionPaise) => commission(commissionPaise, gstOnFeeBps);

  /// What the host gets: base − commission − GST on the commission.
  static Paise hostShare(Paise base, Paise commissionPaise) => base - commissionPaise - gstOnFee(commissionPaise);

  /// Commission base: host-funded promo → total; otherwise subtotal
  /// (platform-funded promos and credits never reduce the host's base).
  static Paise commissionBase({required Paise subtotal, required Paise total, required FundedBy? promoFundedBy}) =>
      promoFundedBy == FundedBy.host ? total : subtotal;

  static PriceQuote quote(PricingInput i) {
    if (i.guests < 1 || i.guests > 20) {
      throw ArgumentError.value(i.guests, 'guests', 'must be 1..20');
    }
    if (i.payers < 1 || i.payers > i.guests) {
      throw ArgumentError.value(i.payers, 'payers', 'must be 1..guests');
    }
    final isDeal = dealActive(i.deal, i.at);
    final seat = seatPrice(i.experiencePricePaise, i.deal, i.at);
    final subtotal = seat * i.guests;
    final promo = (i.promo?.isOk ?? false) ? i.promo : null;
    final discount = promo == null ? 0 : (promo.discountPaise > subtotal ? subtotal : promo.discountPaise);
    final total = subtotal - discount;
    final (organiserShare, friendShare) = split(total, i.payers);
    final credits = i.useCredits ? (i.organiserCreditsAvailablePaise < organiserShare ? i.organiserCreditsAvailablePaise : organiserShare) : 0;
    final base = commissionBase(subtotal: subtotal, total: total, promoFundedBy: promo?.fundedBy);
    final commissionPaise = commission(base, i.commission.rateBps);
    return PriceQuote(
      seatPricePaise: seat,
      referencePricePaise: isDeal ? i.deal!.referencePricePaise : i.experiencePricePaise,
      isDeal: isDeal,
      guests: i.guests,
      subtotalPaise: subtotal,
      promoDiscountPaise: discount,
      promoFundedBy: promo?.fundedBy,
      totalPaise: total,
      payers: i.payers,
      friendSharePaise: friendShare,
      organiserSharePaise: organiserShare,
      creditsUsedPaise: credits < 0 ? 0 : credits,
      commissionBasePaise: base,
      commissionRateBps: i.commission.rateBps,
      commissionScope: i.commission.scope,
      commissionRuleId: i.commission.ruleId,
      commissionPaise: commissionPaise,
      hostSharePaise: hostShare(base, commissionPaise),
    );
  }
}
