// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promo_codes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PromoCode _$PromoCodeFromJson(Map<String, dynamic> json) => _PromoCode(
  id: json['id'] as String,
  code: json['code'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  type: $enumDecode(_$PromoTypeEnumMap, json['type']),
  percentOff: (json['percent_off'] as num?)?.toInt(),
  maxDiscountPaise: (json['max_discount_paise'] as num?)?.toInt(),
  amountOffPaise: (json['amount_off_paise'] as num?)?.toInt(),
  minOrderPaise: (json['min_order_paise'] as num?)?.toInt() ?? 0,
  minGuests: (json['min_guests'] as num?)?.toInt() ?? 1,
  firstBookingOnly: json['first_booking_only'] as bool? ?? false,
  stacksWithDeals: json['stacks_with_deals'] as bool? ?? false,
  cityId: json['city_id'] as String?,
  categoryId: json['category_id'] as String?,
  requiresEntitlement: json['requires_entitlement'] as bool? ?? false,
  perUserLimit: (json['per_user_limit'] as num?)?.toInt() ?? 1,
  totalLimit: (json['total_limit'] as num?)?.toInt(),
  usedCount: (json['used_count'] as num?)?.toInt() ?? 0,
  fundedBy:
      $enumDecodeNullable(_$FundedByEnumMap, json['funded_by']) ??
      FundedBy.platform,
  budgetPaise: (json['budget_paise'] as num?)?.toInt(),
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  isActive: json['is_active'] as bool? ?? true,
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
);

Map<String, dynamic> _$PromoCodeToJson(_PromoCode instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'title': instance.title,
      'description': instance.description,
      'type': _$PromoTypeEnumMap[instance.type]!,
      'percent_off': instance.percentOff,
      'max_discount_paise': instance.maxDiscountPaise,
      'amount_off_paise': instance.amountOffPaise,
      'min_order_paise': instance.minOrderPaise,
      'min_guests': instance.minGuests,
      'first_booking_only': instance.firstBookingOnly,
      'stacks_with_deals': instance.stacksWithDeals,
      'city_id': instance.cityId,
      'category_id': instance.categoryId,
      'requires_entitlement': instance.requiresEntitlement,
      'per_user_limit': instance.perUserLimit,
      'total_limit': instance.totalLimit,
      'used_count': instance.usedCount,
      'funded_by': _$FundedByEnumMap[instance.fundedBy]!,
      'budget_paise': instance.budgetPaise,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'is_active': instance.isActive,
      'deleted_at': instance.deletedAt?.toIso8601String(),
    };

const _$PromoTypeEnumMap = {
  PromoType.percent: 'percent',
  PromoType.fixed: 'fixed',
};

const _$FundedByEnumMap = {
  FundedBy.platform: 'platform',
  FundedBy.host: 'host',
};
