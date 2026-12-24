// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profiles.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  fullName: json['full_name'] as String,
  username: json['username'] as String,
  phoneE164: json['phone_e164'] as String?,
  email: json['email'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  about: json['about'] as String?,
  homeCityId: json['home_city_id'] as String?,
  interests:
      (json['interests'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  languageCode: json['language_code'] as String? ?? 'en',
  displayCurrency: json['display_currency'] as String? ?? 'INR',
  xp: (json['xp'] as num?)?.toInt() ?? 0,
  levelId: (json['level_id'] as num?)?.toInt() ?? 1,
  referralCode: json['referral_code'] as String,
  findableByPhone: json['findable_by_phone'] as bool? ?? true,
  showOnLeaderboards: json['show_on_leaderboards'] as bool? ?? true,
  friendsCanSeeTrips: json['friends_can_see_trips'] as bool? ?? true,
  isDeleted: json['is_deleted'] as bool? ?? false,
  joinedViaHostId: json['joined_via_host_id'] as String?,
  hostLinkOpenedAt: json['host_link_opened_at'] == null
      ? null
      : DateTime.parse(json['host_link_opened_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'full_name': instance.fullName,
  'username': instance.username,
  'phone_e164': instance.phoneE164,
  'email': instance.email,
  'avatar_url': instance.avatarUrl,
  'about': instance.about,
  'home_city_id': instance.homeCityId,
  'interests': instance.interests,
  'language_code': instance.languageCode,
  'display_currency': instance.displayCurrency,
  'xp': instance.xp,
  'level_id': instance.levelId,
  'referral_code': instance.referralCode,
  'findable_by_phone': instance.findableByPhone,
  'show_on_leaderboards': instance.showOnLeaderboards,
  'friends_can_see_trips': instance.friendsCanSeeTrips,
  'is_deleted': instance.isDeleted,
  'joined_via_host_id': instance.joinedViaHostId,
  'host_link_opened_at': instance.hostLinkOpenedAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};
