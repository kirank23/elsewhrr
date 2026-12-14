// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trivia_questions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TriviaQuestion _$TriviaQuestionFromJson(Map<String, dynamic> json) =>
    _TriviaQuestion(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      question: json['question'] as String,
      options: (json['options'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      correctIndex: (json['correct_index'] as num).toInt(),
      explanation: json['explanation'] as String,
      xp: (json['xp'] as num?)?.toInt() ?? 10,
    );

Map<String, dynamic> _$TriviaQuestionToJson(_TriviaQuestion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'experience_id': instance.experienceId,
      'question': instance.question,
      'options': instance.options,
      'correct_index': instance.correctIndex,
      'explanation': instance.explanation,
      'xp': instance.xp,
    };
