// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consents.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Consent _$ConsentFromJson(Map<String, dynamic> json) => _Consent(
  userId: json['user_id'] as String,
  key: json['key'] as String,
  granted: json['granted'] as bool,
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ConsentToJson(_Consent instance) => <String, dynamic>{
  'user_id': instance.userId,
  'key': instance.key,
  'granted': instance.granted,
  'updated_at': instance.updatedAt.toIso8601String(),
};
