// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'levels.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Level _$LevelFromJson(Map<String, dynamic> json) => _Level(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  minXp: (json['min_xp'] as num).toInt(),
);

Map<String, dynamic> _$LevelToJson(_Level instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'min_xp': instance.minXp,
};
