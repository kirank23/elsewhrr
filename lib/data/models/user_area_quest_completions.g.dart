// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_area_quest_completions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuestCompletion _$QuestCompletionFromJson(Map<String, dynamic> json) => _QuestCompletion(
  userId: json['user_id'] as String,
  questId: json['quest_id'] as String,
  completedAt: DateTime.parse(json['completed_at'] as String),
  source: $enumDecode(_$QuestCompletionSourceEnumMap, json['source']),
  photoPath: json['photo_path'] as String?,
  photoPublic: json['photo_public'] as bool? ?? false,
  peopleConsent: json['people_consent'] as bool? ?? false,
);

Map<String, dynamic> _$QuestCompletionToJson(_QuestCompletion instance) => <String, dynamic>{
  'user_id': instance.userId,
  'quest_id': instance.questId,
  'completed_at': instance.completedAt.toIso8601String(),
  'source': _$QuestCompletionSourceEnumMap[instance.source]!,
  'photo_path': instance.photoPath,
  'photo_public': instance.photoPublic,
  'people_consent': instance.peopleConsent,
};

const _$QuestCompletionSourceEnumMap = {
  QuestCompletionSource.booking: 'booking',
  QuestCompletionSource.checkIn: 'check_in',
  QuestCompletionSource.social: 'social',
};
