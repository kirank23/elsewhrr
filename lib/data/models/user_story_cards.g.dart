// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_story_cards.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserStoryCard _$UserStoryCardFromJson(Map<String, dynamic> json) =>
    _UserStoryCard(
      userId: json['user_id'] as String,
      storyCardId: json['story_card_id'] as String,
      unlockedAt: DateTime.parse(json['unlocked_at'] as String),
    );

Map<String, dynamic> _$UserStoryCardToJson(_UserStoryCard instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'story_card_id': instance.storyCardId,
      'unlocked_at': instance.unlockedAt.toIso8601String(),
    };
