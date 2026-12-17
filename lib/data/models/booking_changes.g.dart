// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_changes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookingChange _$BookingChangeFromJson(Map<String, dynamic> json) =>
    _BookingChange(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      fromSlotId: json['from_slot_id'] as String,
      toSlotId: json['to_slot_id'] as String,
      priceDiffPaise: (json['price_diff_paise'] as num).toInt(),
      changedBy: json['changed_by'] as String?,
      byHost: json['by_host'] as bool? ?? false,
      paymentId: json['payment_id'] as String?,
      holdExpiresAt: json['hold_expires_at'] == null
          ? null
          : DateTime.parse(json['hold_expires_at'] as String),
      appliedAt: json['applied_at'] == null
          ? null
          : DateTime.parse(json['applied_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$BookingChangeToJson(_BookingChange instance) =>
    <String, dynamic>{
      'id': instance.id,
      'booking_id': instance.bookingId,
      'from_slot_id': instance.fromSlotId,
      'to_slot_id': instance.toSlotId,
      'price_diff_paise': instance.priceDiffPaise,
      'changed_by': instance.changedBy,
      'by_host': instance.byHost,
      'payment_id': instance.paymentId,
      'hold_expires_at': instance.holdExpiresAt?.toIso8601String(),
      'applied_at': instance.appliedAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };
