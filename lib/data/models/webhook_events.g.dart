// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webhook_events.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WebhookEvent _$WebhookEventFromJson(Map<String, dynamic> json) =>
    _WebhookEvent(
      id: json['id'] as String,
      type: json['type'] as String,
      payload: json['payload'] as Map<String, dynamic>,
      processedAt: DateTime.parse(json['processed_at'] as String),
    );

Map<String, dynamic> _$WebhookEventToJson(_WebhookEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'payload': instance.payload,
      'processed_at': instance.processedAt.toIso8601String(),
    };
