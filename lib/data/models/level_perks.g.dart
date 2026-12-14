// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_perks.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LevelPerk _$LevelPerkFromJson(Map<String, dynamic> json) => _LevelPerk(
  id: json['id'] as String,
  levelId: (json['level_id'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String,
);

Map<String, dynamic> _$LevelPerkToJson(_LevelPerk instance) =>
    <String, dynamic>{
      'id': instance.id,
      'level_id': instance.levelId,
      'title': instance.title,
      'description': instance.description,
    };
