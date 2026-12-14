// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'experience_photos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExperiencePhoto _$ExperiencePhotoFromJson(Map<String, dynamic> json) =>
    _ExperiencePhoto(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      url: json['url'] as String,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      alt: json['alt'] as String?,
    );

Map<String, dynamic> _$ExperiencePhotoToJson(_ExperiencePhoto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'experience_id': instance.experienceId,
      'url': instance.url,
      'sort_order': instance.sortOrder,
      'alt': instance.alt,
    };
