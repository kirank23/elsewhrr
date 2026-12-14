// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'messages.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Message _$MessageFromJson(Map<String, dynamic> json) => _Message(
  id: json['id'] as String,
  conversationId: json['conversation_id'] as String,
  senderType: $enumDecode(_$MessageSenderTypeEnumMap, json['sender_type']),
  senderId: json['sender_id'] as String?,
  body: json['body'] as String,
  attachmentUrl: json['attachment_url'] as String?,
  isFlagged: json['is_flagged'] as bool? ?? false,
  flagReason: json['flag_reason'] as String?,
  readAt: json['read_at'] == null
      ? null
      : DateTime.parse(json['read_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$MessageToJson(_Message instance) => <String, dynamic>{
  'id': instance.id,
  'conversation_id': instance.conversationId,
  'sender_type': _$MessageSenderTypeEnumMap[instance.senderType]!,
  'sender_id': instance.senderId,
  'body': instance.body,
  'attachment_url': instance.attachmentUrl,
  'is_flagged': instance.isFlagged,
  'flag_reason': instance.flagReason,
  'read_at': instance.readAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};

const _$MessageSenderTypeEnumMap = {
  MessageSenderType.user: 'user',
  MessageSenderType.host: 'host',
  MessageSenderType.agent: 'agent',
  MessageSenderType.assistant: 'assistant',
  MessageSenderType.system: 'system',
};
