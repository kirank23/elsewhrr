// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_documents.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LegalDocument _$LegalDocumentFromJson(Map<String, dynamic> json) =>
    _LegalDocument(
      id: json['id'] as String,
      type: $enumDecode(_$LegalDocTypeEnumMap, json['type']),
      version: (json['version'] as num).toInt(),
      title: json['title'] as String,
      bodyMd: json['body_md'] as String,
      publishedAt: DateTime.parse(json['published_at'] as String),
    );

Map<String, dynamic> _$LegalDocumentToJson(_LegalDocument instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$LegalDocTypeEnumMap[instance.type]!,
      'version': instance.version,
      'title': instance.title,
      'body_md': instance.bodyMd,
      'published_at': instance.publishedAt.toIso8601String(),
    };

const _$LegalDocTypeEnumMap = {
  LegalDocType.terms: 'terms',
  LegalDocType.privacy: 'privacy',
  LegalDocType.cancellation: 'cancellation',
  LegalDocType.community: 'community',
};
