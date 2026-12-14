// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'squad_members.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SquadMember _$SquadMemberFromJson(Map<String, dynamic> json) => _SquadMember(
  squadId: json['squad_id'] as String,
  userId: json['user_id'] as String,
  joinedAt: DateTime.parse(json['joined_at'] as String),
);

Map<String, dynamic> _$SquadMemberToJson(_SquadMember instance) =>
    <String, dynamic>{
      'squad_id': instance.squadId,
      'user_id': instance.userId,
      'joined_at': instance.joinedAt.toIso8601String(),
    };
