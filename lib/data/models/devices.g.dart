// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'devices.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Device _$DeviceFromJson(Map<String, dynamic> json) => _Device(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  platform: json['platform'] as String,
  pushToken: json['push_token'] as String,
  appVersion: json['app_version'] as String?,
  lastSeenAt: DateTime.parse(json['last_seen_at'] as String),
);

Map<String, dynamic> _$DeviceToJson(_Device instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'platform': instance.platform,
  'push_token': instance.pushToken,
  'app_version': instance.appVersion,
  'last_seen_at': instance.lastSeenAt.toIso8601String(),
};
