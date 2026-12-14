// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_tickets.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SupportTicket _$SupportTicketFromJson(Map<String, dynamic> json) =>
    _SupportTicket(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      bookingId: json['booking_id'] as String?,
      topic: json['topic'] as String,
      priority:
          $enumDecodeNullable(_$TicketPriorityEnumMap, json['priority']) ??
          TicketPriority.normal,
      status:
          $enumDecodeNullable(_$TicketStatusEnumMap, json['status']) ??
          TicketStatus.open,
      assignedTo: json['assigned_to'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
    );

Map<String, dynamic> _$SupportTicketToJson(_SupportTicket instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'booking_id': instance.bookingId,
      'topic': instance.topic,
      'priority': _$TicketPriorityEnumMap[instance.priority]!,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'assigned_to': instance.assignedTo,
      'created_at': instance.createdAt.toIso8601String(),
      'resolved_at': instance.resolvedAt?.toIso8601String(),
    };

const _$TicketPriorityEnumMap = {
  TicketPriority.normal: 'normal',
  TicketPriority.high: 'high',
  TicketPriority.safety: 'safety',
};

const _$TicketStatusEnumMap = {
  TicketStatus.open: 'open',
  TicketStatus.waitingOnUser: 'waiting_on_user',
  TicketStatus.waitingOnAgent: 'waiting_on_agent',
  TicketStatus.resolved: 'resolved',
};
