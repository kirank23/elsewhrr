// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppConfig _$AppConfigFromJson(Map<String, dynamic> json) => _AppConfig(
  key: json['key'] as String,
  value: json['value'] as Object,
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$AppConfigToJson(_AppConfig instance) =>
    <String, dynamic>{
      'key': instance.key,
      'value': instance.value,
      'updated_at': instance.updatedAt.toIso8601String(),
    };
