// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'emergency_contacts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EmergencyContact _$EmergencyContactFromJson(Map<String, dynamic> json) =>
    _EmergencyContact(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      phoneE164: json['phone_e164'] as String,
      relation: json['relation'] as String?,
      shareTripPlans: json['share_trip_plans'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$EmergencyContactToJson(_EmergencyContact instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'name': instance.name,
      'phone_e164': instance.phoneE164,
      'relation': instance.relation,
      'share_trip_plans': instance.shareTripPlans,
      'created_at': instance.createdAt.toIso8601String(),
    };
