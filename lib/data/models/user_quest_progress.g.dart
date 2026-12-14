// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_quest_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserQuestProgress _$UserQuestProgressFromJson(Map<String, dynamic> json) =>
    _UserQuestProgress(
      userId: json['user_id'] as String,
      questId: json['quest_id'] as String,
      completedExperienceIds:
          (json['completed_experience_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );

Map<String, dynamic> _$UserQuestProgressToJson(_UserQuestProgress instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'quest_id': instance.questId,
      'completed_experience_ids': instance.completedExperienceIds,
      'completed_at': instance.completedAt?.toIso8601String(),
    };
