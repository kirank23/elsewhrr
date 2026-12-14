// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Quest _$QuestFromJson(Map<String, dynamic> json) => _Quest(
  id: json['id'] as String,
  name: json['name'] as String,
  cityId: json['city_id'] as String,
  description: json['description'] as String,
  rule: $enumDecodeNullable(_$QuestRuleEnumMap, json['rule']) ?? QuestRule.all,
  requiredCount: (json['required_count'] as num).toInt(),
  badgeId: json['badge_id'] as String,
  rewardPromoId: json['reward_promo_id'] as String?,
  xpReward: (json['xp_reward'] as num?)?.toInt() ?? 200,
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$QuestToJson(_Quest instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'city_id': instance.cityId,
  'description': instance.description,
  'rule': _$QuestRuleEnumMap[instance.rule]!,
  'required_count': instance.requiredCount,
  'badge_id': instance.badgeId,
  'reward_promo_id': instance.rewardPromoId,
  'xp_reward': instance.xpReward,
  'starts_at': instance.startsAt.toIso8601String(),
  'ends_at': instance.endsAt.toIso8601String(),
  'is_active': instance.isActive,
};

const _$QuestRuleEnumMap = {QuestRule.all: 'all', QuestRule.anyN: 'any_n'};
