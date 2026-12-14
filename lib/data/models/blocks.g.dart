// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocks.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Block _$BlockFromJson(Map<String, dynamic> json) => _Block(
  blockerId: json['blocker_id'] as String,
  blockedId: json['blocked_id'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$BlockToJson(_Block instance) => <String, dynamic>{
  'blocker_id': instance.blockerId,
  'blocked_id': instance.blockedId,
  'created_at': instance.createdAt.toIso8601String(),
};
