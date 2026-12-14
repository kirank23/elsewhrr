// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'squads.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Squad _$SquadFromJson(Map<String, dynamic> json) => _Squad(
  id: json['id'] as String,
  name: json['name'] as String,
  ownerId: json['owner_id'] as String,
  emoji: json['emoji'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$SquadToJson(_Squad instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'owner_id': instance.ownerId,
  'emoji': instance.emoji,
  'created_at': instance.createdAt.toIso8601String(),
};
