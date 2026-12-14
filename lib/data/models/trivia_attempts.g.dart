// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trivia_attempts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TriviaAttempt _$TriviaAttemptFromJson(Map<String, dynamic> json) =>
    _TriviaAttempt(
      id: json['id'] as String,
      questionId: json['question_id'] as String,
      userId: json['user_id'] as String,
      chosenIndex: (json['chosen_index'] as num).toInt(),
      isCorrect: json['is_correct'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$TriviaAttemptToJson(_TriviaAttempt instance) =>
    <String, dynamic>{
      'id': instance.id,
      'question_id': instance.questionId,
      'user_id': instance.userId,
      'chosen_index': instance.chosenIndex,
      'is_correct': instance.isCorrect,
      'created_at': instance.createdAt.toIso8601String(),
    };
