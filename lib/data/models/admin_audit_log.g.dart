// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_audit_log.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminAuditLog _$AdminAuditLogFromJson(Map<String, dynamic> json) =>
    _AdminAuditLog(
      id: json['id'] as String,
      adminId: json['admin_id'] as String,
      action: json['action'] as String,
      targetType: json['target_type'] as String,
      targetId: json['target_id'] as String,
      before: json['before'] as Map<String, dynamic>?,
      after: json['after'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$AdminAuditLogToJson(_AdminAuditLog instance) =>
    <String, dynamic>{
      'id': instance.id,
      'admin_id': instance.adminId,
      'action': instance.action,
      'target_type': instance.targetType,
      'target_id': instance.targetId,
      'before': instance.before,
      'after': instance.after,
      'created_at': instance.createdAt.toIso8601String(),
    };
