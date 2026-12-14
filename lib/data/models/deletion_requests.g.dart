// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deletion_requests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeletionRequest _$DeletionRequestFromJson(Map<String, dynamic> json) =>
    _DeletionRequest(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      status:
          $enumDecodeNullable(_$DeletionStatusEnumMap, json['status']) ??
          DeletionStatus.scheduled,
      reason: json['reason'] as String?,
      scheduledFor: DateTime.parse(json['scheduled_for'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$DeletionRequestToJson(_DeletionRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'status': _$DeletionStatusEnumMap[instance.status]!,
      'reason': instance.reason,
      'scheduled_for': instance.scheduledFor.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$DeletionStatusEnumMap = {
  DeletionStatus.scheduled: 'scheduled',
  DeletionStatus.cancelled: 'cancelled',
  DeletionStatus.completed: 'completed',
};
