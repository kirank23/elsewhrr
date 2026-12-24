// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'areas.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Area _$AreaFromJson(Map<String, dynamic> json) => _Area(
  id: json['id'] as String,
  cityId: json['city_id'] as String,
  slug: json['slug'] as String,
  name: json['name'] as String,
  shortName: json['short_name'] as String,
  regionLabel: json['region_label'] as String?,
  description: json['description'] as String?,
  status:
      $enumDecodeNullable(_$AreaStateEnumMap, json['status']) ??
      AreaState.comingSoon,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  mapVersion: (json['map_version'] as num?)?.toInt() ?? 1,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
);

Map<String, dynamic> _$AreaToJson(_Area instance) => <String, dynamic>{
  'id': instance.id,
  'city_id': instance.cityId,
  'slug': instance.slug,
  'name': instance.name,
  'short_name': instance.shortName,
  'region_label': instance.regionLabel,
  'description': instance.description,
  'status': _$AreaStateEnumMap[instance.status]!,
  'sort_order': instance.sortOrder,
  'map_version': instance.mapVersion,
  'lat': instance.lat,
  'lng': instance.lng,
};

const _$AreaStateEnumMap = {
  AreaState.live: 'live',
  AreaState.comingSoon: 'coming_soon',
};
