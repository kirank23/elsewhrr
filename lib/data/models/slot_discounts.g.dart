// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_discounts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SlotDiscount _$SlotDiscountFromJson(Map<String, dynamic> json) =>
    _SlotDiscount(
      id: json['id'] as String,
      slotId: json['slot_id'] as String,
      percentOff: (json['percent_off'] as num).toInt(),
      referencePricePaise: (json['reference_price_paise'] as num).toInt(),
      dealPricePaise: (json['deal_price_paise'] as num).toInt(),
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      createdBy: json['created_by'] as String,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$SlotDiscountToJson(_SlotDiscount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slot_id': instance.slotId,
      'percent_off': instance.percentOff,
      'reference_price_paise': instance.referencePricePaise,
      'deal_price_paise': instance.dealPricePaise,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'created_by': instance.createdBy,
      'is_active': instance.isActive,
    };
