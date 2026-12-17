// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sponsored_placements.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SponsoredPlacement _$SponsoredPlacementFromJson(Map<String, dynamic> json) =>
    _SponsoredPlacement(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      cityId: json['city_id'] as String,
      rails:
          (json['rails'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
      label: json['label'] as String? ?? 'Sponsored',
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      dailyCap: (json['daily_cap'] as num?)?.toInt(),
      pricePaise: (json['price_paise'] as num?)?.toInt(),
      isActive: json['is_active'] as bool? ?? true,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$SponsoredPlacementToJson(_SponsoredPlacement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'experience_id': instance.experienceId,
      'city_id': instance.cityId,
      'rails': instance.rails,
      'label': instance.label,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'daily_cap': instance.dailyCap,
      'price_paise': instance.pricePaise,
      'is_active': instance.isActive,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
    };
