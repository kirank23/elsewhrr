// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_badges.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserBadge _$UserBadgeFromJson(Map<String, dynamic> json) => _UserBadge(
  userId: json['user_id'] as String,
  badgeId: json['badge_id'] as String,
  earnedAt: DateTime.parse(json['earned_at'] as String),
  seenCelebration: json['seen_celebration'] as bool? ?? false,
);

Map<String, dynamic> _$UserBadgeToJson(_UserBadge instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'badge_id': instance.badgeId,
      'earned_at': instance.earnedAt.toIso8601String(),
      'seen_celebration': instance.seenCelebration,
    };
