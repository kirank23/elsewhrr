// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quest_items.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuestItem _$QuestItemFromJson(Map<String, dynamic> json) => _QuestItem(
  questId: json['quest_id'] as String,
  experienceId: json['experience_id'] as String,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$QuestItemToJson(_QuestItem instance) =>
    <String, dynamic>{
      'quest_id': instance.questId,
      'experience_id': instance.experienceId,
      'sort_order': instance.sortOrder,
    };
