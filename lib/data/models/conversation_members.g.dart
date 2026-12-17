// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_members.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationMember _$ConversationMemberFromJson(Map<String, dynamic> json) =>
    _ConversationMember(
      conversationId: json['conversation_id'] as String,
      userId: json['user_id'] as String,
      muted: json['muted'] as bool? ?? false,
      lastReadAt: json['last_read_at'] == null
          ? null
          : DateTime.parse(json['last_read_at'] as String),
      joinedAt: DateTime.parse(json['joined_at'] as String),
      leftAt: json['left_at'] == null
          ? null
          : DateTime.parse(json['left_at'] as String),
    );

Map<String, dynamic> _$ConversationMemberToJson(_ConversationMember instance) =>
    <String, dynamic>{
      'conversation_id': instance.conversationId,
      'user_id': instance.userId,
      'muted': instance.muted,
      'last_read_at': instance.lastReadAt?.toIso8601String(),
      'joined_at': instance.joinedAt.toIso8601String(),
      'left_at': instance.leftAt?.toIso8601String(),
    };
