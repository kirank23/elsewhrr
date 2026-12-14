// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_neighbourhoods.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserNeighbourhood _$UserNeighbourhoodFromJson(Map<String, dynamic> json) =>
    _UserNeighbourhood(
      userId: json['user_id'] as String,
      neighbourhoodId: json['neighbourhood_id'] as String,
      firstVisitedAt: DateTime.parse(json['first_visited_at'] as String),
    );

Map<String, dynamic> _$UserNeighbourhoodToJson(_UserNeighbourhood instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'neighbourhood_id': instance.neighbourhoodId,
      'first_visited_at': instance.firstVisitedAt.toIso8601String(),
    };
