// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'xp_events.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_XpEvent _$XpEventFromJson(Map<String, dynamic> json) => _XpEvent(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  source: $enumDecode(_$XpSourceEnumMap, json['source']),
  amount: (json['amount'] as num).toInt(),
  refId: json['ref_id'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$XpEventToJson(_XpEvent instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'source': _$XpSourceEnumMap[instance.source]!,
  'amount': instance.amount,
  'ref_id': instance.refId,
  'created_at': instance.createdAt.toIso8601String(),
};

const _$XpSourceEnumMap = {
  XpSource.checkIn: 'check_in',
  XpSource.review: 'review',
  XpSource.trivia: 'trivia',
  XpSource.guessPlace: 'guess_place',
  XpSource.quest: 'quest',
  XpSource.referral: 'referral',
  XpSource.greatGuest: 'great_guest',
  XpSource.streak: 'streak',
};
