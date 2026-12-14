// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_cards.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StoryCard _$StoryCardFromJson(Map<String, dynamic> json) => _StoryCard(
  id: json['id'] as String,
  experienceId: json['experience_id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  imageUrl: json['image_url'] as String?,
);

Map<String, dynamic> _$StoryCardToJson(_StoryCard instance) =>
    <String, dynamic>{
      'id': instance.id,
      'experience_id': instance.experienceId,
      'title': instance.title,
      'body': instance.body,
      'image_url': instance.imageUrl,
    };
