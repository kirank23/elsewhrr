// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_export_requests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DataExportRequest _$DataExportRequestFromJson(Map<String, dynamic> json) =>
    _DataExportRequest(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      status:
          $enumDecodeNullable(_$ExportStatusEnumMap, json['status']) ??
          ExportStatus.requested,
      fileUrl: json['file_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );

Map<String, dynamic> _$DataExportRequestToJson(_DataExportRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'status': _$ExportStatusEnumMap[instance.status]!,
      'file_url': instance.fileUrl,
      'created_at': instance.createdAt.toIso8601String(),
      'completed_at': instance.completedAt?.toIso8601String(),
    };

const _$ExportStatusEnumMap = {
  ExportStatus.requested: 'requested',
  ExportStatus.processing: 'processing',
  ExportStatus.ready: 'ready',
  ExportStatus.failed: 'failed',
};
