// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_flags.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeatureFlag _$FeatureFlagFromJson(Map<String, dynamic> json) => _FeatureFlag(
  key: json['key'] as String,
  enabled: json['enabled'] as bool,
  description: json['description'] as String?,
);

Map<String, dynamic> _$FeatureFlagToJson(_FeatureFlag instance) =>
    <String, dynamic>{
      'key': instance.key,
      'enabled': instance.enabled,
      'description': instance.description,
    };
