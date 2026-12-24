// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passport_reminders.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PassportReminder _$PassportReminderFromJson(Map<String, dynamic> json) => _PassportReminder(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  areaId: json['area_id'] as String?,
  questId: json['quest_id'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  sentAt: json['sent_at'] == null ? null : DateTime.parse(json['sent_at'] as String),
);

Map<String, dynamic> _$PassportReminderToJson(_PassportReminder instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'area_id': instance.areaId,
  'quest_id': instance.questId,
  'created_at': instance.createdAt.toIso8601String(),
  'sent_at': instance.sentAt?.toIso8601String(),
};
