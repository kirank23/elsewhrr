// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reviews.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Review _$ReviewFromJson(Map<String, dynamic> json) => _Review(
  id: json['id'] as String,
  bookingId: json['booking_id'] as String,
  experienceId: json['experience_id'] as String,
  userId: json['user_id'] as String,
  rating: (json['rating'] as num).toInt(),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  body: json['body'] as String?,
  photoUrls:
      (json['photo_urls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  showName: json['show_name'] as bool? ?? true,
  hostReply: json['host_reply'] as String?,
  hostRepliedAt: json['host_replied_at'] == null
      ? null
      : DateTime.parse(json['host_replied_at'] as String),
  helpfulCount: (json['helpful_count'] as num?)?.toInt() ?? 0,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ReviewToJson(_Review instance) => <String, dynamic>{
  'id': instance.id,
  'booking_id': instance.bookingId,
  'experience_id': instance.experienceId,
  'user_id': instance.userId,
  'rating': instance.rating,
  'tags': instance.tags,
  'body': instance.body,
  'photo_urls': instance.photoUrls,
  'show_name': instance.showName,
  'host_reply': instance.hostReply,
  'host_replied_at': instance.hostRepliedAt?.toIso8601String(),
  'helpful_count': instance.helpfulCount,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};
