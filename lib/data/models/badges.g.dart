// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badges.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppBadge _$AppBadgeFromJson(Map<String, dynamic> json) => _AppBadge(
  id: json['id'] as String,
  slug: json['slug'] as String,
  name: json['name'] as String,
  category: $enumDecode(_$BadgeCategoryEnumMap, json['category']),
  tier: $enumDecode(_$BadgeTierEnumMap, json['tier']),
  cityId: json['city_id'] as String?,
  description: json['description'] as String,
  isHidden: json['is_hidden'] as bool? ?? false,
  availableFrom: json['available_from'] == null
      ? null
      : DateTime.parse(json['available_from'] as String),
  availableTo: json['available_to'] == null
      ? null
      : DateTime.parse(json['available_to'] as String),
);

Map<String, dynamic> _$AppBadgeToJson(_AppBadge instance) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'name': instance.name,
  'category': _$BadgeCategoryEnumMap[instance.category]!,
  'tier': _$BadgeTierEnumMap[instance.tier]!,
  'city_id': instance.cityId,
  'description': instance.description,
  'is_hidden': instance.isHidden,
  'available_from': instance.availableFrom?.toIso8601String(),
  'available_to': instance.availableTo?.toIso8601String(),
};

const _$BadgeCategoryEnumMap = {
  BadgeCategory.monsoon: 'monsoon',
  BadgeCategory.food: 'food',
  BadgeCategory.heritage: 'heritage',
  BadgeCategory.trek: 'trek',
  BadgeCategory.social: 'social',
};

const _$BadgeTierEnumMap = {
  BadgeTier.bronze: 'bronze',
  BadgeTier.silver: 'silver',
  BadgeTier.gold: 'gold',
};
