// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friendships.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Friendship _$FriendshipFromJson(Map<String, dynamic> json) => _Friendship(
  userA: json['user_a'] as String,
  userB: json['user_b'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$FriendshipToJson(_Friendship instance) =>
    <String, dynamic>{
      'user_a': instance.userA,
      'user_b': instance.userB,
      'created_at': instance.createdAt.toIso8601String(),
    };
