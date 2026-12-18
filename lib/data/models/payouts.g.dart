// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payouts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Payout _$PayoutFromJson(Map<String, dynamic> json) => _Payout(
  id: json['id'] as String,
  hostId: json['host_id'] as String,
  bookingId: json['booking_id'] as String,
  amountPaise: (json['amount_paise'] as num).toInt(),
  status:
      $enumDecodeNullable(_$PayoutStatusEnumMap, json['status']) ??
      PayoutStatus.onHold,
  releaseAt: DateTime.parse(json['release_at'] as String),
  gatewayTransferId: json['gateway_transfer_id'] as String?,
  paidAt: json['paid_at'] == null
      ? null
      : DateTime.parse(json['paid_at'] as String),
  approvedBy:
      (json['approved_by'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$PayoutToJson(_Payout instance) => <String, dynamic>{
  'id': instance.id,
  'host_id': instance.hostId,
  'booking_id': instance.bookingId,
  'amount_paise': instance.amountPaise,
  'status': _$PayoutStatusEnumMap[instance.status]!,
  'release_at': instance.releaseAt.toIso8601String(),
  'gateway_transfer_id': instance.gatewayTransferId,
  'paid_at': instance.paidAt?.toIso8601String(),
  'approved_by': instance.approvedBy,
};

const _$PayoutStatusEnumMap = {
  PayoutStatus.onHold: 'on_hold',
  PayoutStatus.scheduled: 'scheduled',
  PayoutStatus.paid: 'paid',
  PayoutStatus.reversed: 'reversed',
};
