// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'neighbourhoods.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Neighbourhood _$NeighbourhoodFromJson(Map<String, dynamic> json) =>
    _Neighbourhood(id: json['id'] as String, cityId: json['city_id'] as String, name: json['name'] as String, areaId: json['area_id'] as String?);

Map<String, dynamic> _$NeighbourhoodToJson(_Neighbourhood instance) => <String, dynamic>{
  'id': instance.id,
  'city_id': instance.cityId,
  'name': instance.name,
  'area_id': instance.areaId,
};
