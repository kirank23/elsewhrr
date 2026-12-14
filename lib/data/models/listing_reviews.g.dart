// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'listing_reviews.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ListingReview _$ListingReviewFromJson(Map<String, dynamic> json) =>
    _ListingReview(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      versionId: json['version_id'] as String,
      level: $enumDecode(_$ReviewLevelEnumMap, json['level']),
      status:
          $enumDecodeNullable(_$ListingReviewStatusEnumMap, json['status']) ??
          ListingReviewStatus.pending,
      aiFlags:
          (json['ai_flags'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const <Map<String, dynamic>>[],
      requestedChanges:
          (json['requested_changes'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const <Map<String, dynamic>>[],
      reviewerId: json['reviewer_id'] as String?,
      decidedAt: json['decided_at'] == null
          ? null
          : DateTime.parse(json['decided_at'] as String),
      rejectReason: json['reject_reason'] as String?,
      submittedAt: DateTime.parse(json['submitted_at'] as String),
    );

Map<String, dynamic> _$ListingReviewToJson(_ListingReview instance) =>
    <String, dynamic>{
      'id': instance.id,
      'experience_id': instance.experienceId,
      'version_id': instance.versionId,
      'level': _$ReviewLevelEnumMap[instance.level]!,
      'status': _$ListingReviewStatusEnumMap[instance.status]!,
      'ai_flags': instance.aiFlags,
      'requested_changes': instance.requestedChanges,
      'reviewer_id': instance.reviewerId,
      'decided_at': instance.decidedAt?.toIso8601String(),
      'reject_reason': instance.rejectReason,
      'submitted_at': instance.submittedAt.toIso8601String(),
    };

const _$ReviewLevelEnumMap = {
  ReviewLevel.full: 'full',
  ReviewLevel.quick: 'quick',
  ReviewLevel.auto: 'auto',
  ReviewLevel.spotCheck: 'spot_check',
};

const _$ListingReviewStatusEnumMap = {
  ListingReviewStatus.pending: 'pending',
  ListingReviewStatus.approved: 'approved',
  ListingReviewStatus.changesRequested: 'changes_requested',
  ListingReviewStatus.rejected: 'rejected',
};
