// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'area_quests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AreaQuestRow _$AreaQuestRowFromJson(Map<String, dynamic> json) => _AreaQuestRow(
  id: json['id'] as String,
  areaId: json['area_id'] as String,
  kind: $enumDecode(_$AreaQuestKindEnumMap, json['kind']),
  title: json['title'] as String,
  meta: json['meta'] as String? ?? '',
  experienceId: json['experience_id'] as String?,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
  radiusM: (json['radius_m'] as num?)?.toInt() ?? 150,
  seasonMonths: (json['season_months'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
  sortOrder: (json['sort_order'] as num).toInt(),
  isLive: json['is_live'] as bool? ?? true,
);

Map<String, dynamic> _$AreaQuestRowToJson(_AreaQuestRow instance) => <String, dynamic>{
  'id': instance.id,
  'area_id': instance.areaId,
  'kind': _$AreaQuestKindEnumMap[instance.kind]!,
  'title': instance.title,
  'meta': instance.meta,
  'experience_id': instance.experienceId,
  'lat': instance.lat,
  'lng': instance.lng,
  'radius_m': instance.radiusM,
  'season_months': instance.seasonMonths,
  'sort_order': instance.sortOrder,
  'is_live': instance.isLive,
};

const _$AreaQuestKindEnumMap = {
  AreaQuestKind.booked: 'booked',
  AreaQuestKind.selfGuided: 'self_guided',
  AreaQuestKind.seasonal: 'seasonal',
  AreaQuestKind.social: 'social',
};
