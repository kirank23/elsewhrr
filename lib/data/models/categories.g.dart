// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categories.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExperienceCategory _$ExperienceCategoryFromJson(Map<String, dynamic> json) =>
    _ExperienceCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      minPricePaise: (json['min_price_paise'] as num?)?.toInt() ?? 0,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ExperienceCategoryToJson(_ExperienceCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'icon': instance.icon,
      'min_price_paise': instance.minPricePaise,
      'sort_order': instance.sortOrder,
    };
