// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payments.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Payment _$PaymentFromJson(Map<String, dynamic> json) => _Payment(
  id: json['id'] as String,
  bookingId: json['booking_id'] as String,
  shareId: json['share_id'] as String?,
  gateway: json['gateway'] as String? ?? 'razorpay',
  gatewayOrderId: json['gateway_order_id'] as String,
  gatewayPaymentId: json['gateway_payment_id'] as String?,
  method: $enumDecodeNullable(_$PaymentMethodTypeEnumMap, json['method']),
  amountPaise: (json['amount_paise'] as num).toInt(),
  status:
      $enumDecodeNullable(_$PaymentStatusEnumMap, json['status']) ??
      PaymentStatus.created,
  failureReason: json['failure_reason'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  capturedAt: json['captured_at'] == null
      ? null
      : DateTime.parse(json['captured_at'] as String),
  gatewayFeePaise: (json['gateway_fee_paise'] as num?)?.toInt(),
  gatewayTaxPaise: (json['gateway_tax_paise'] as num?)?.toInt(),
);

Map<String, dynamic> _$PaymentToJson(_Payment instance) => <String, dynamic>{
  'id': instance.id,
  'booking_id': instance.bookingId,
  'share_id': instance.shareId,
  'gateway': instance.gateway,
  'gateway_order_id': instance.gatewayOrderId,
  'gateway_payment_id': instance.gatewayPaymentId,
  'method': _$PaymentMethodTypeEnumMap[instance.method],
  'amount_paise': instance.amountPaise,
  'status': _$PaymentStatusEnumMap[instance.status]!,
  'failure_reason': instance.failureReason,
  'created_at': instance.createdAt.toIso8601String(),
  'captured_at': instance.capturedAt?.toIso8601String(),
  'gateway_fee_paise': instance.gatewayFeePaise,
  'gateway_tax_paise': instance.gatewayTaxPaise,
};

const _$PaymentMethodTypeEnumMap = {
  PaymentMethodType.upiApp: 'upi_app',
  PaymentMethodType.upiId: 'upi_id',
  PaymentMethodType.card: 'card',
  PaymentMethodType.netbanking: 'netbanking',
  PaymentMethodType.wallet: 'wallet',
};

const _$PaymentStatusEnumMap = {
  PaymentStatus.created: 'created',
  PaymentStatus.captured: 'captured',
  PaymentStatus.failed: 'failed',
  PaymentStatus.refunded: 'refunded',
  PaymentStatus.partiallyRefunded: 'partially_refunded',
};
