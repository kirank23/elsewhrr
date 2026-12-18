// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slots.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Slot _$SlotFromJson(Map<String, dynamic> json) => _Slot(
  id: json['id'] as String,
  experienceId: json['experience_id'] as String,
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  capacity: (json['capacity'] as num).toInt(),
  seatsBooked: (json['seats_booked'] as num?)?.toInt() ?? 0,
  seatsHeld: (json['seats_held'] as num?)?.toInt() ?? 0,
  status:
      $enumDecodeNullable(_$SlotStatusEnumMap, json['status']) ??
      SlotStatus.open,
  repeatRule: json['repeat_rule'] as String?,
  cancelledAt: json['cancelled_at'] == null
      ? null
      : DateTime.parse(json['cancelled_at'] as String),
  cancelReason: json['cancel_reason'] as String?,
  cancellationExcused: json['cancellation_excused'] as bool? ?? false,
  hostStatus: $enumDecodeNullable(_$HostLiveStatusEnumMap, json['host_status']),
  hostStatusAt: json['host_status_at'] == null
      ? null
      : DateTime.parse(json['host_status_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$SlotToJson(_Slot instance) => <String, dynamic>{
  'id': instance.id,
  'experience_id': instance.experienceId,
  'starts_at': instance.startsAt.toIso8601String(),
  'ends_at': instance.endsAt.toIso8601String(),
  'capacity': instance.capacity,
  'seats_booked': instance.seatsBooked,
  'seats_held': instance.seatsHeld,
  'status': _$SlotStatusEnumMap[instance.status]!,
  'repeat_rule': instance.repeatRule,
  'cancelled_at': instance.cancelledAt?.toIso8601String(),
  'cancel_reason': instance.cancelReason,
  'cancellation_excused': instance.cancellationExcused,
  'host_status': _$HostLiveStatusEnumMap[instance.hostStatus],
  'host_status_at': instance.hostStatusAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};

const _$SlotStatusEnumMap = {
  SlotStatus.open: 'open',
  SlotStatus.full: 'full',
  SlotStatus.cancelled: 'cancelled',
  SlotStatus.completed: 'completed',
};

const _$HostLiveStatusEnumMap = {
  HostLiveStatus.onTheWay: 'on_the_way',
  HostLiveStatus.runningLate: 'running_late',
  HostLiveStatus.atMeetingPoint: 'at_meeting_point',
};
