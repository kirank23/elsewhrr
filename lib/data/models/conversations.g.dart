// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversations.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Conversation _$ConversationFromJson(Map<String, dynamic> json) =>
    _Conversation(
      id: json['id'] as String,
      kind:
          $enumDecodeNullable(_$ConversationKindEnumMap, json['kind']) ??
          ConversationKind.direct,
      bookingId: json['booking_id'] as String?,
      hostId: json['host_id'] as String?,
      userId: json['user_id'] as String?,
      ticketId: json['ticket_id'] as String?,
      slotId: json['slot_id'] as String?,
      title: json['title'] as String?,
      opensAt: json['opens_at'] == null
          ? null
          : DateTime.parse(json['opens_at'] as String),
      closesAt: json['closes_at'] == null
          ? null
          : DateTime.parse(json['closes_at'] as String),
      lastMessageAt: json['last_message_at'] == null
          ? null
          : DateTime.parse(json['last_message_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ConversationToJson(_Conversation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$ConversationKindEnumMap[instance.kind]!,
      'booking_id': instance.bookingId,
      'host_id': instance.hostId,
      'user_id': instance.userId,
      'ticket_id': instance.ticketId,
      'slot_id': instance.slotId,
      'title': instance.title,
      'opens_at': instance.opensAt?.toIso8601String(),
      'closes_at': instance.closesAt?.toIso8601String(),
      'last_message_at': instance.lastMessageAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$ConversationKindEnumMap = {
  ConversationKind.direct: 'direct',
  ConversationKind.support: 'support',
  ConversationKind.tripGroup: 'trip_group',
};
