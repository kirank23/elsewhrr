// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_guests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookingGuest _$BookingGuestFromJson(Map<String, dynamic> json) =>
    _BookingGuest(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      userId: json['user_id'] as String?,
      name: json['name'] as String,
      isOrganiser: json['is_organiser'] as bool? ?? false,
      note: json['note'] as String?,
      status:
          $enumDecodeNullable(_$GuestStatusEnumMap, json['status']) ??
          GuestStatus.booked,
      checkedInAt: json['checked_in_at'] == null
          ? null
          : DateTime.parse(json['checked_in_at'] as String),
      qrToken: json['qr_token'] as String,
    );

Map<String, dynamic> _$BookingGuestToJson(_BookingGuest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'booking_id': instance.bookingId,
      'user_id': instance.userId,
      'name': instance.name,
      'is_organiser': instance.isOrganiser,
      'note': instance.note,
      'status': _$GuestStatusEnumMap[instance.status]!,
      'checked_in_at': instance.checkedInAt?.toIso8601String(),
      'qr_token': instance.qrToken,
    };

const _$GuestStatusEnumMap = {
  GuestStatus.booked: 'booked',
  GuestStatus.checkedIn: 'checked_in',
  GuestStatus.noShow: 'no_show',
  GuestStatus.cancelled: 'cancelled',
};
