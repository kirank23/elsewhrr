// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guess_attempts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GuessAttempt _$GuessAttemptFromJson(Map<String, dynamic> json) =>
    _GuessAttempt(
      id: json['id'] as String,
      gameId: json['game_id'] as String,
      userId: json['user_id'] as String,
      guess: json['guess'] as String,
      cluesUsed: (json['clues_used'] as num).toInt(),
      isCorrect: json['is_correct'] as bool,
      xpAwarded: (json['xp_awarded'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$GuessAttemptToJson(_GuessAttempt instance) =>
    <String, dynamic>{
      'id': instance.id,
      'game_id': instance.gameId,
      'user_id': instance.userId,
      'guess': instance.guess,
      'clues_used': instance.cluesUsed,
      'is_correct': instance.isCorrect,
      'xp_awarded': instance.xpAwarded,
      'created_at': instance.createdAt.toIso8601String(),
    };
