// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_votes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FaqVote _$FaqVoteFromJson(Map<String, dynamic> json) => _FaqVote(
  articleId: json['article_id'] as String,
  userId: json['user_id'] as String,
  helpful: json['helpful'] as bool,
);

Map<String, dynamic> _$FaqVoteToJson(_FaqVote instance) => <String, dynamic>{
  'article_id': instance.articleId,
  'user_id': instance.userId,
  'helpful': instance.helpful,
};
