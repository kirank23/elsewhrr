// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_votes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReviewVote _$ReviewVoteFromJson(Map<String, dynamic> json) => _ReviewVote(
  reviewId: json['review_id'] as String,
  userId: json['user_id'] as String,
);

Map<String, dynamic> _$ReviewVoteToJson(_ReviewVote instance) =>
    <String, dynamic>{
      'review_id': instance.reviewId,
      'user_id': instance.userId,
    };
