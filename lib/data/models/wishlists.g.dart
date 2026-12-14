// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wishlists.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Wishlist _$WishlistFromJson(Map<String, dynamic> json) => _Wishlist(
  userId: json['user_id'] as String,
  experienceId: json['experience_id'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$WishlistToJson(_Wishlist instance) => <String, dynamic>{
  'user_id': instance.userId,
  'experience_id': instance.experienceId,
  'created_at': instance.createdAt.toIso8601String(),
};
