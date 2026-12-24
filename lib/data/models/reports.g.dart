// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reports.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Report _$ReportFromJson(Map<String, dynamic> json) => _Report(
  id: json['id'] as String,
  reporterId: json['reporter_id'] as String,
  targetType: $enumDecode(_$ReportTargetEnumMap, json['target_type']),
  targetId: json['target_id'] as String,
  reason: json['reason'] as String,
  details: json['details'] as String?,
  status: json['status'] as String? ?? 'open',
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ReportToJson(_Report instance) => <String, dynamic>{
  'id': instance.id,
  'reporter_id': instance.reporterId,
  'target_type': _$ReportTargetEnumMap[instance.targetType]!,
  'target_id': instance.targetId,
  'reason': instance.reason,
  'details': instance.details,
  'status': instance.status,
  'created_at': instance.createdAt.toIso8601String(),
};

const _$ReportTargetEnumMap = {
  ReportTarget.user: 'user',
  ReportTarget.review: 'review',
  ReportTarget.experience: 'experience',
  ReportTarget.message: 'message',
};
