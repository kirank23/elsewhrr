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
  notifiedAt: json['notified_at'] == null
      ? null
      : DateTime.parse(json['notified_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$WaitlistToJson(_Waitlist instance) => <String, dynamic>{
  'id': instance.id,
  'slot_id': instance.slotId,
  'user_id': instance.userId,
  'seats': instance.seats,
  'notified_at': instance.notifiedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};
