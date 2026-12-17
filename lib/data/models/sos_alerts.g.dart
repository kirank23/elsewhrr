// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sos_alerts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SosAlert _$SosAlertFromJson(Map<String, dynamic> json) => _SosAlert(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  bookingId: json['booking_id'] as String?,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
  accuracyM: (json['accuracy_m'] as num?)?.toInt(),
  notifyContacts: json['notify_contacts'] as bool? ?? true,
  contactIds:
      (json['contact_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  notifyTeam: json['notify_team'] as bool? ?? true,
  shareUntil: DateTime.parse(json['share_until'] as String),
  status:
      $enumDecodeNullable(_$SosStatusEnumMap, json['status']) ?? SosStatus.open,
  ticketId: json['ticket_id'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  resolvedAt: json['resolved_at'] == null
      ? null
      : DateTime.parse(json['resolved_at'] as String),
  resolvedBy: json['resolved_by'] as String?,
);

Map<String, dynamic> _$SosAlertToJson(_SosAlert instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'booking_id': instance.bookingId,
  'lat': instance.lat,
  'lng': instance.lng,
  'accuracy_m': instance.accuracyM,
  'notify_contacts': instance.notifyContacts,
  'contact_ids': instance.contactIds,
  'notify_team': instance.notifyTeam,
  'share_until': instance.shareUntil.toIso8601String(),
  'status': _$SosStatusEnumMap[instance.status]!,
  'ticket_id': instance.ticketId,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'resolved_at': instance.resolvedAt?.toIso8601String(),
  'resolved_by': instance.resolvedBy,
};

const _$SosStatusEnumMap = {
  SosStatus.open: 'open',
  SosStatus.safe: 'safe',
  SosStatus.closed: 'closed',
};
