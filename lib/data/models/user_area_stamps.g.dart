// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_area_stamps.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserAreaStamp _$UserAreaStampFromJson(Map<String, dynamic> json) => _UserAreaStamp(
  userId: json['user_id'] as String,
  areaId: json['area_id'] as String,
  tier: $enumDecode(_$StampTierEnumMap, json['tier']),
  goldAt: json['gold_at'] == null ? null : DateTime.parse(json['gold_at'] as String),
  rewardPromoId: json['reward_promo_id'] as String?,
  seenCelebration: json['seen_celebration'] as bool? ?? false,
);

Map<String, dynamic> _$UserAreaStampToJson(_UserAreaStamp instance) => <String, dynamic>{
  'user_id': instance.userId,
  'area_id': instance.areaId,
  'tier': _$StampTierEnumMap[instance.tier]!,
  'gold_at': instance.goldAt?.toIso8601String(),
  'reward_promo_id': instance.rewardPromoId,
  'seen_celebration': instance.seenCelebration,
};

const _$StampTierEnumMap = {StampTier.bronze: 'bronze', StampTier.silver: 'silver', StampTier.gold: 'gold'};
