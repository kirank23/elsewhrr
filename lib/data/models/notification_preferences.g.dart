// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationPreference _$NotificationPreferenceFromJson(
  Map<String, dynamic> json,
) => _NotificationPreference(
  userId: json['user_id'] as String,
  tripReminders: json['trip_reminders'] as bool? ?? true,
  deals: json['deals'] as bool? ?? true,
  friendActivity: json['friend_activity'] as bool? ?? true,
  questUpdates: json['quest_updates'] as bool? ?? true,
  whatsappOffers: json['whatsapp_offers'] as bool? ?? false,
  hostUpdates: json['host_updates'] as bool? ?? true,
);

Map<String, dynamic> _$NotificationPreferenceToJson(
  _NotificationPreference instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'trip_reminders': instance.tripReminders,
  'deals': instance.deals,
  'friend_activity': instance.friendActivity,
  'quest_updates': instance.questUpdates,
  'whatsapp_offers': instance.whatsappOffers,
  'host_updates': instance.hostUpdates,
};
