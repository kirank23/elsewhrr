// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_methods.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentMethod _$PaymentMethodFromJson(Map<String, dynamic> json) =>
    _PaymentMethod(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: $enumDecode(_$PaymentMethodTypeEnumMap, json['type']),
      label: json['label'] as String,
      gatewayToken: json['gateway_token'] as String,
      cardBrand: json['card_brand'] as String?,
      cardLast4: json['card_last4'] as String?,
      cardExpiry: json['card_expiry'] as String?,
      upiHandle: json['upi_handle'] as String?,
      isDefault: json['is_default'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$PaymentMethodToJson(_PaymentMethod instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'type': _$PaymentMethodTypeEnumMap[instance.type]!,
      'label': instance.label,
      'gateway_token': instance.gatewayToken,
      'card_brand': instance.cardBrand,
      'card_last4': instance.cardLast4,
      'card_expiry': instance.cardExpiry,
      'upi_handle': instance.upiHandle,
      'is_default': instance.isDefault,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$PaymentMethodTypeEnumMap = {
  PaymentMethodType.upiApp: 'upi_app',
  PaymentMethodType.upiId: 'upi_id',
  PaymentMethodType.card: 'card',
  PaymentMethodType.netbanking: 'netbanking',
  PaymentMethodType.wallet: 'wallet',
};
