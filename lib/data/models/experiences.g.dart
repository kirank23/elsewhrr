// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'experiences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Experience _$ExperienceFromJson(Map<String, dynamic> json) => _Experience(
  id: json['id'] as String,
  hostId: json['host_id'] as String,
  cityId: json['city_id'] as String,
  neighbourhoodId: json['neighbourhood_id'] as String?,
  categoryId: json['category_id'] as String,
  title: json['title'] as String,
  slug: json['slug'] as String,
  summary: json['summary'] as String,
  description: json['description'] as String,
  inclusions:
      (json['inclusions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  whatToBring:
      (json['what_to_bring'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  durationMinutes: (json['duration_minutes'] as num).toInt(),
  difficulty:
      $enumDecodeNullable(_$DifficultyLevelEnumMap, json['difficulty']) ??
      DifficultyLevel.easy,
  minAge: (json['min_age'] as num?)?.toInt(),
  maxGroupSize: (json['max_group_size'] as num).toInt(),
  pricePaise: (json['price_paise'] as num).toInt(),
  meetingPointName: json['meeting_point_name'] as String,
  meetingLat: (json['meeting_lat'] as num).toDouble(),
  meetingLng: (json['meeting_lng'] as num).toDouble(),
  cancellationHours: (json['cancellation_hours'] as num?)?.toInt() ?? 24,
  allowCancellation: json['allow_cancellation'] as bool? ?? true,
  allowDateChange: json['allow_date_change'] as bool? ?? true,
  safetyNotes: json['safety_notes'] as String?,
  rainPlan: json['rain_plan'] as String?,
  soloSafetyNotes: json['solo_safety_notes'] as String?,
  draftStep: (json['draft_step'] as num?)?.toInt() ?? 1,
  beginnerFriendly: json['beginner_friendly'] as bool? ?? true,
  goodForSolo: json['good_for_solo'] as bool? ?? false,
  isMystery: json['is_mystery'] as bool? ?? false,
  status:
      $enumDecodeNullable(_$ExperienceStatusEnumMap, json['status']) ??
      ExperienceStatus.draft,
  liveVersionId: json['live_version_id'] as String?,
  ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
  ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ExperienceToJson(_Experience instance) =>
    <String, dynamic>{
      'id': instance.id,
      'host_id': instance.hostId,
      'city_id': instance.cityId,
      'neighbourhood_id': instance.neighbourhoodId,
      'category_id': instance.categoryId,
      'title': instance.title,
      'slug': instance.slug,
      'summary': instance.summary,
      'description': instance.description,
      'inclusions': instance.inclusions,
      'what_to_bring': instance.whatToBring,
      'tags': instance.tags,
      'duration_minutes': instance.durationMinutes,
      'difficulty': _$DifficultyLevelEnumMap[instance.difficulty]!,
      'min_age': instance.minAge,
      'max_group_size': instance.maxGroupSize,
      'price_paise': instance.pricePaise,
      'meeting_point_name': instance.meetingPointName,
      'meeting_lat': instance.meetingLat,
      'meeting_lng': instance.meetingLng,
      'cancellation_hours': instance.cancellationHours,
      'allow_cancellation': instance.allowCancellation,
      'allow_date_change': instance.allowDateChange,
      'safety_notes': instance.safetyNotes,
      'rain_plan': instance.rainPlan,
      'solo_safety_notes': instance.soloSafetyNotes,
      'draft_step': instance.draftStep,
      'beginner_friendly': instance.beginnerFriendly,
      'good_for_solo': instance.goodForSolo,
      'is_mystery': instance.isMystery,
      'status': _$ExperienceStatusEnumMap[instance.status]!,
      'live_version_id': instance.liveVersionId,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$DifficultyLevelEnumMap = {
  DifficultyLevel.easy: 'easy',
  DifficultyLevel.moderate: 'moderate',
  DifficultyLevel.hard: 'hard',
};

const _$ExperienceStatusEnumMap = {
  ExperienceStatus.draft: 'draft',
  ExperienceStatus.inReview: 'in_review',
  ExperienceStatus.changesRequested: 'changes_requested',
  ExperienceStatus.live: 'live',
  ExperienceStatus.paused: 'paused',
  ExperienceStatus.rejected: 'rejected',
  ExperienceStatus.archived: 'archived',
};
