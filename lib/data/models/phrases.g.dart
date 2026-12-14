// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phrases.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Phrase _$PhraseFromJson(Map<String, dynamic> json) => _Phrase(
  id: json['id'] as String,
  experienceId: json['experience_id'] as String,
  phrase: json['phrase'] as String,
  language: json['language'] as String,
  meaning: json['meaning'] as String,
  audioUrl: json['audio_url'] as String?,
);

Map<String, dynamic> _$PhraseToJson(_Phrase instance) => <String, dynamic>{
  'id': instance.id,
  'experience_id': instance.experienceId,
  'phrase': instance.phrase,
  'language': instance.language,
  'meaning': instance.meaning,
  'audio_url': instance.audioUrl,
};
