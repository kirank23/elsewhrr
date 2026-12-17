// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Waitlist _$WaitlistFromJson(Map<String, dynamic> json) => _Waitlist(
  id: json['id'] as String,
  slotId: json['slot_id'] as String,
  userId: json['user_id'] as String,
  seats: (json['seats'] as num?)?.toInt() ?? 1,
  status:
      $enumDecodeNullable(_$WaitlistStatusEnumMap, json['status']) ??
      WaitlistStatus.waiting,
  notifiedAt: json['notified_at'] == null
      ? null
      : DateTime.parse(json['notified_at'] as String),
  offerExpiresAt: json['offer_expires_at'] == null
      ? null
      : DateTime.parse(json['offer_expires_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$WaitlistToJson(_Waitlist instance) => <String, dynamic>{
  'id': instance.id,
  'slot_id': instance.slotId,
  'user_id': instance.userId,
  'seats': instance.seats,
  'status': _$WaitlistStatusEnumMap[instance.status]!,
  'notified_at': instance.notifiedAt?.toIso8601String(),
  'offer_expires_at': instance.offerExpiresAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};

const _$WaitlistStatusEnumMap = {
  WaitlistStatus.waiting: 'waiting',
  WaitlistStatus.offered: 'offered',
  WaitlistStatus.booked: 'booked',
  WaitlistStatus.expired: 'expired',
  WaitlistStatus.left: 'left',
};
