import 'package:experiences/data/enums/enums.dart';
import 'package:experiences/data/models/models.dart';
import 'package:experiences/domain/commission/commission_resolver.dart';

final DateTime t0 = DateTime.utc(2025, 12, 11, 4, 30);

CommissionRule rule(String id, CommissionScope scope, int bps, {String? categoryId, String? hostId, int version = 1, DateTime? from, DateTime? to}) =>
    CommissionRule(
      id: id,
      scope: scope,
      categoryId: categoryId,
      hostId: hostId,
      rateBps: bps,
      version: version,
      effectiveFrom: from ?? t0.subtract(const Duration(days: 365)),
      effectiveTo: to,
      createdBy: 'admin',
      createdAt: t0.subtract(const Duration(days: 400)),
    );

ResolvedCommission rate(int bps, {CommissionScope scope = CommissionScope.standard}) {
  final r = rule('r$bps', scope, bps);
  return ResolvedCommission(rateBps: bps, scope: scope, ruleId: r.id, rule: r);
}

PromoCode promo({
  String code = 'MONSOON20',
  PromoType type = PromoType.percent,
  int? percentOff = 20,
  int? maxDiscountPaise = 75000,
  int? amountOffPaise,
  int minOrderPaise = 0,
  int minGuests = 1,
  bool firstBookingOnly = false,
  bool stacksWithDeals = false,
  String? cityId,
  String? categoryId,
  int perUserLimit = 3,
  int? totalLimit,
  int usedCount = 0,
  FundedBy fundedBy = FundedBy.platform,
  int? budgetPaise,
  DateTime? startsAt,
  DateTime? endsAt,
  bool isActive = true,
}) => PromoCode(
  id: 'p-$code',
  code: code,
  title: code,
  type: type,
  percentOff: type == PromoType.percent ? percentOff : null,
  maxDiscountPaise: maxDiscountPaise,
  amountOffPaise: amountOffPaise,
  minOrderPaise: minOrderPaise,
  minGuests: minGuests,
  firstBookingOnly: firstBookingOnly,
  stacksWithDeals: stacksWithDeals,
  cityId: cityId,
  categoryId: categoryId,
  perUserLimit: perUserLimit,
  totalLimit: totalLimit,
  usedCount: usedCount,
  fundedBy: fundedBy,
  budgetPaise: budgetPaise,
  startsAt: startsAt ?? t0.subtract(const Duration(days: 30)),
  endsAt: endsAt ?? t0.add(const Duration(days: 30)),
  isActive: isActive,
);

SlotDiscount deal({int percent = 30, int reference = 89900, int price = 62900, DateTime? startsAt, DateTime? endsAt, bool active = true}) => SlotDiscount(
  id: 'd1',
  slotId: 's1',
  percentOff: percent,
  referencePricePaise: reference,
  dealPricePaise: price,
  startsAt: startsAt ?? t0.subtract(const Duration(hours: 1)),
  endsAt: endsAt ?? t0.add(const Duration(hours: 20)),
  createdBy: 'host',
  isActive: active,
);

CreditLedger credit(String id, int amount, {DateTime? at, DateTime? expires, CreditReason reason = CreditReason.referral}) =>
    CreditLedger(id: id, userId: 'u1', amountPaise: amount, reason: reason, expiresAt: expires, createdAt: at ?? t0.subtract(const Duration(days: 60)));
