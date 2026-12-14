// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friend_requests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FriendRequest _$FriendRequestFromJson(Map<String, dynamic> json) =>
    _FriendRequest(
      id: json['id'] as String,
      fromUserId: json['from_user_id'] as String,
      toUserId: json['to_user_id'] as String,
      status:
          $enumDecodeNullable(_$FriendRequestStatusEnumMap, json['status']) ??
          FriendRequestStatus.pending,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$FriendRequestToJson(_FriendRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'from_user_id': instance.fromUserId,
      'to_user_id': instance.toUserId,
      'status': _$FriendRequestStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$FriendRequestStatusEnumMap = {
  FriendRequestStatus.pending: 'pending',
  FriendRequestStatus.accepted: 'accepted',
  FriendRequestStatus.ignored: 'ignored',
  FriendRequestStatus.cancelled: 'cancelled',
};
