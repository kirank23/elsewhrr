// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_acceptances.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LegalAcceptance _$LegalAcceptanceFromJson(Map<String, dynamic> json) =>
    _LegalAcceptance(
      userId: json['user_id'] as String,
      documentId: json['document_id'] as String,
      acceptedAt: DateTime.parse(json['accepted_at'] as String),
    );

Map<String, dynamic> _$LegalAcceptanceToJson(_LegalAcceptance instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'document_id': instance.documentId,
      'accepted_at': instance.acceptedAt.toIso8601String(),
    };
