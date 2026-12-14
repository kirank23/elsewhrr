// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_articles.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FaqArticle _$FaqArticleFromJson(Map<String, dynamic> json) => _FaqArticle(
  id: json['id'] as String,
  topic: json['topic'] as String,
  title: json['title'] as String,
  bodyMd: json['body_md'] as String,
  actionLabel: json['action_label'] as String?,
  actionDeepLink: json['action_deep_link'] as String?,
  relatedIds:
      (json['related_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  isPopular: json['is_popular'] as bool? ?? false,
  helpfulYes: (json['helpful_yes'] as num?)?.toInt() ?? 0,
  helpfulNo: (json['helpful_no'] as num?)?.toInt() ?? 0,
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$FaqArticleToJson(_FaqArticle instance) =>
    <String, dynamic>{
      'id': instance.id,
      'topic': instance.topic,
      'title': instance.title,
      'body_md': instance.bodyMd,
      'action_label': instance.actionLabel,
      'action_deep_link': instance.actionDeepLink,
      'related_ids': instance.relatedIds,
      'is_popular': instance.isPopular,
      'helpful_yes': instance.helpfulYes,
      'helpful_no': instance.helpfulNo,
      'updated_at': instance.updatedAt.toIso8601String(),
    };
