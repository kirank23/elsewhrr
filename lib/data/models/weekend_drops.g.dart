// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekend_drops.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeekendDrop _$WeekendDropFromJson(Map<String, dynamic> json) => _WeekendDrop(
  id: json['id'] as String,
  cityId: json['city_id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  deepLink: json['deep_link'] as String,
  categoryIds:
      (json['category_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  skipRecentBookers: json['skip_recent_bookers'] as bool? ?? false,
  sendAt: DateTime.parse(json['send_at'] as String),
  sentAt: json['sent_at'] == null
      ? null
      : DateTime.parse(json['sent_at'] as String),
  recipients: (json['recipients'] as num?)?.toInt(),
  createdBy: json['created_by'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$WeekendDropToJson(_WeekendDrop instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city_id': instance.cityId,
      'title': instance.title,
      'body': instance.body,
      'deep_link': instance.deepLink,
      'category_ids': instance.categoryIds,
      'skip_recent_bookers': instance.skipRecentBookers,
      'send_at': instance.sendAt.toIso8601String(),
      'sent_at': instance.sentAt?.toIso8601String(),
      'recipients': instance.recipients,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
    };
