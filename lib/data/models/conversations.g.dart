// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversations.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Conversation _$ConversationFromJson(Map<String, dynamic> json) =>
    _Conversation(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String?,
      hostId: json['host_id'] as String?,
      userId: json['user_id'] as String,
      ticketId: json['ticket_id'] as String?,
      lastMessageAt: json['last_message_at'] == null
          ? null
          : DateTime.parse(json['last_message_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ConversationToJson(_Conversation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'booking_id': instance.bookingId,
      'host_id': instance.hostId,
      'user_id': instance.userId,
      'ticket_id': instance.ticketId,
      'last_message_at': instance.lastMessageAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };
