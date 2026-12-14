// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guess_games.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GuessGame _$GuessGameFromJson(Map<String, dynamic> json) => _GuessGame(
  id: json['id'] as String,
  cityId: json['city_id'] as String,
  imageUrl: json['image_url'] as String,
  answer: json['answer'] as String,
  acceptedAnswers: (json['accepted_answers'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  clues: (json['clues'] as List<dynamic>).map((e) => e as String).toList(),
  prizeCreditPaise: (json['prize_credit_paise'] as num?)?.toInt() ?? 5000,
  weekStart: const DateOnlyConverter().fromJson(json['week_start'] as String),
);

Map<String, dynamic> _$GuessGameToJson(_GuessGame instance) =>
    <String, dynamic>{
      'id': instance.id,
      'city_id': instance.cityId,
      'image_url': instance.imageUrl,
      'answer': instance.answer,
      'accepted_answers': instance.acceptedAnswers,
      'clues': instance.clues,
      'prize_credit_paise': instance.prizeCreditPaise,
      'week_start': const DateOnlyConverter().toJson(instance.weekStart),
    };
