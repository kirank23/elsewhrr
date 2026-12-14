// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promo_redemptions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PromoRedemption _$PromoRedemptionFromJson(Map<String, dynamic> json) =>
    _PromoRedemption(
      id: json['id'] as String,
      promoCodeId: json['promo_code_id'] as String,
      userId: json['user_id'] as String,
      bookingId: json['booking_id'] as String,
      discountPaise: (json['discount_paise'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$PromoRedemptionToJson(_PromoRedemption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'promo_code_id': instance.promoCodeId,
      'user_id': instance.userId,
      'booking_id': instance.bookingId,
      'discount_paise': instance.discountPaise,
      'created_at': instance.createdAt.toIso8601String(),
    };
