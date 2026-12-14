// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'great_guest_awards.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GreatGuestAward _$GreatGuestAwardFromJson(Map<String, dynamic> json) =>
    _GreatGuestAward(
      id: json['id'] as String,
      bookingGuestId: json['booking_guest_id'] as String,
      hostId: json['host_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$GreatGuestAwardToJson(_GreatGuestAward instance) =>
    <String, dynamic>{
      'id': instance.id,
      'booking_guest_id': instance.bookingGuestId,
      'host_id': instance.hostId,
      'created_at': instance.createdAt.toIso8601String(),
    };
