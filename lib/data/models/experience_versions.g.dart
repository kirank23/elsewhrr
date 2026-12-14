// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'experience_versions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExperienceVersion _$ExperienceVersionFromJson(Map<String, dynamic> json) =>
    _ExperienceVersion(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      version: (json['version'] as num).toInt(),
      snapshot: json['snapshot'] as Map<String, dynamic>,
      changeKind: json['change_kind'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ExperienceVersionToJson(_ExperienceVersion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'experience_id': instance.experienceId,
      'version': instance.version,
      'snapshot': instance.snapshot,
      'change_kind': instance.changeKind,
      'created_at': instance.createdAt.toIso8601String(),
    };
