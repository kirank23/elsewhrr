// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refunds.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Refund _$RefundFromJson(Map<String, dynamic> json) => _Refund(
  id: json['id'] as String,
  bookingId: json['booking_id'] as String,
  paymentId: json['payment_id'] as String?,
  amountPaise: (json['amount_paise'] as num).toInt(),
  creditsReturnedPaise: (json['credits_returned_paise'] as num?)?.toInt() ?? 0,
  reason: json['reason'] as String,
  status:
      $enumDecodeNullable(_$RefundStatusEnumMap, json['status']) ??
      RefundStatus.pending,
  gatewayRefundId: json['gateway_refund_id'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  processedAt: json['processed_at'] == null
      ? null
      : DateTime.parse(json['processed_at'] as String),
);

Map<String, dynamic> _$RefundToJson(_Refund instance) => <String, dynamic>{
  'id': instance.id,
  'booking_id': instance.bookingId,
  'payment_id': instance.paymentId,
  'amount_paise': instance.amountPaise,
  'credits_returned_paise': instance.creditsReturnedPaise,
  'reason': instance.reason,
  'status': _$RefundStatusEnumMap[instance.status]!,
  'gateway_refund_id': instance.gatewayRefundId,
  'created_at': instance.createdAt.toIso8601String(),
  'processed_at': instance.processedAt?.toIso8601String(),
};

const _$RefundStatusEnumMap = {
  RefundStatus.pending: 'pending',
  RefundStatus.processed: 'processed',
  RefundStatus.failed: 'failed',
};
