// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'city_votes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CityVote _$CityVoteFromJson(Map<String, dynamic> json) =>
    _CityVote(userId: json['user_id'] as String, cityName: json['city_name'] as String, createdAt: DateTime.parse(json['created_at'] as String));

Map<String, dynamic> _$CityVoteToJson(_CityVote instance) => <String, dynamic>{
  'user_id': instance.userId,
  'city_name': instance.cityName,
  'created_at': instance.createdAt.toIso8601String(),
};
