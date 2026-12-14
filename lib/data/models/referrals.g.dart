// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'referrals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Referral _$ReferralFromJson(Map<String, dynamic> json) => _Referral(
  id: json['id'] as String,
  referrerId: json['referrer_id'] as String,
  inviteePhoneHash: json['invitee_phone_hash'] as String?,
  inviteeId: json['invitee_id'] as String?,
  status: json['status'] as String? ?? 'invited',
  rewardPaise: (json['reward_paise'] as num?)?.toInt() ?? 20000,
  remindedAt: json['reminded_at'] == null
      ? null
      : DateTime.parse(json['reminded_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ReferralToJson(_Referral instance) => <String, dynamic>{
  'id': instance.id,
  'referrer_id': instance.referrerId,
  'invitee_phone_hash': instance.inviteePhoneHash,
  'invitee_id': instance.inviteeId,
  'status': instance.status,
  'reward_paise': instance.rewardPaise,
  'reminded_at': instance.remindedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};
