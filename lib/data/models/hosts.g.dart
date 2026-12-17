// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hosts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Host _$HostFromJson(Map<String, dynamic> json) => _Host(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  displayName: json['display_name'] as String,
  bio: json['bio'] as String?,
  cityId: json['city_id'] as String,
  isStarHost: json['is_star_host'] as bool? ?? false,
  starHostSince: json['star_host_since'] == null
      ? null
      : DateTime.parse(json['star_host_since'] as String),
  ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
  ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
  responseMinutesAvg: (json['response_minutes_avg'] as num?)?.toInt(),
  cancellationRateBps: (json['cancellation_rate_bps'] as num?)?.toInt() ?? 0,
  guestsHosted: (json['guests_hosted'] as num?)?.toInt() ?? 0,
  vendorType:
      $enumDecodeNullable(_$VendorTypeEnumMap, json['vendor_type']) ??
      VendorType.individual,
  payoutAccountRef: json['payout_account_ref'] as String?,
  payoutStatus:
      $enumDecodeNullable(_$HostPayoutStatusEnumMap, json['payout_status']) ??
      HostPayoutStatus.notStarted,
  onboardingSteps:
      (json['onboarding_steps'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const <String, bool>{},
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$HostToJson(_Host instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'display_name': instance.displayName,
  'bio': instance.bio,
  'city_id': instance.cityId,
  'is_star_host': instance.isStarHost,
  'star_host_since': instance.starHostSince?.toIso8601String(),
  'rating_avg': instance.ratingAvg,
  'rating_count': instance.ratingCount,
  'response_minutes_avg': instance.responseMinutesAvg,
  'cancellation_rate_bps': instance.cancellationRateBps,
  'guests_hosted': instance.guestsHosted,
  'vendor_type': _$VendorTypeEnumMap[instance.vendorType]!,
  'payout_account_ref': instance.payoutAccountRef,
  'payout_status': _$HostPayoutStatusEnumMap[instance.payoutStatus]!,
  'onboarding_steps': instance.onboardingSteps,
  'created_at': instance.createdAt.toIso8601String(),
};

const _$VendorTypeEnumMap = {
  VendorType.individual: 'individual',
  VendorType.smallBusiness: 'small_business',
  VendorType.agency: 'agency',
  VendorType.venue: 'venue',
  VendorType.ngo: 'ngo',
};

const _$HostPayoutStatusEnumMap = {
  HostPayoutStatus.notStarted: 'not_started',
  HostPayoutStatus.pending: 'pending',
  HostPayoutStatus.active: 'active',
  HostPayoutStatus.actionNeeded: 'action_needed',
};
