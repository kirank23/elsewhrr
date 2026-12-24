// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bookings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Booking _$BookingFromJson(Map<String, dynamic> json) => _Booking(
  id: json['id'] as String,
  code: json['code'] as String,
  userId: json['user_id'] as String,
  slotId: json['slot_id'] as String,
  experienceId: json['experience_id'] as String,
  hostId: json['host_id'] as String,
  guests: (json['guests'] as num).toInt(),
  seatPricePaise: (json['seat_price_paise'] as num).toInt(),
  isDeal: json['is_deal'] as bool? ?? false,
  subtotalPaise: (json['subtotal_paise'] as num).toInt(),
  promoCodeId: json['promo_code_id'] as String?,
  promoDiscountPaise: (json['promo_discount_paise'] as num?)?.toInt() ?? 0,
  promoFundedBy: $enumDecodeNullable(
    _$FundedByEnumMap,
    json['promo_funded_by'],
  ),
  totalPaise: (json['total_paise'] as num).toInt(),
  creditsUsedPaise: (json['credits_used_paise'] as num?)?.toInt() ?? 0,
  commissionBasePaise: (json['commission_base_paise'] as num).toInt(),
  commissionRateBps: (json['commission_rate_bps'] as num).toInt(),
  commissionRule: $enumDecode(
    _$CommissionScopeEnumMap,
    json['commission_rule'],
  ),
  commissionVersionId: json['commission_version_id'] as String,
  commissionPaise: (json['commission_paise'] as num).toInt(),
  hostSharePaise: (json['host_share_paise'] as num).toInt(),
  cancellationHours: (json['cancellation_hours'] as num?)?.toInt() ?? 24,
  allowCancellation: json['allow_cancellation'] as bool? ?? true,
  allowDateChange: json['allow_date_change'] as bool? ?? true,
  whatsappReminder: json['whatsapp_reminder'] as bool? ?? false,
  viaHostLink: json['via_host_link'] as bool? ?? false,
  isSplit: json['is_split'] as bool? ?? false,
  holdExpiresAt: json['hold_expires_at'] == null
      ? null
      : DateTime.parse(json['hold_expires_at'] as String),
  status:
      $enumDecodeNullable(_$BookingStatusEnumMap, json['status']) ??
      BookingStatus.pendingPayment,
  cancelledAt: json['cancelled_at'] == null
      ? null
      : DateTime.parse(json['cancelled_at'] as String),
  cancelReason: json['cancel_reason'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$BookingToJson(_Booking instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'user_id': instance.userId,
  'slot_id': instance.slotId,
  'experience_id': instance.experienceId,
  'host_id': instance.hostId,
  'guests': instance.guests,
  'seat_price_paise': instance.seatPricePaise,
  'is_deal': instance.isDeal,
  'subtotal_paise': instance.subtotalPaise,
  'promo_code_id': instance.promoCodeId,
  'promo_discount_paise': instance.promoDiscountPaise,
  'promo_funded_by': _$FundedByEnumMap[instance.promoFundedBy],
  'total_paise': instance.totalPaise,
  'credits_used_paise': instance.creditsUsedPaise,
  'commission_base_paise': instance.commissionBasePaise,
  'commission_rate_bps': instance.commissionRateBps,
  'commission_rule': _$CommissionScopeEnumMap[instance.commissionRule]!,
  'commission_version_id': instance.commissionVersionId,
  'commission_paise': instance.commissionPaise,
  'host_share_paise': instance.hostSharePaise,
  'cancellation_hours': instance.cancellationHours,
  'allow_cancellation': instance.allowCancellation,
  'allow_date_change': instance.allowDateChange,
  'whatsapp_reminder': instance.whatsappReminder,
  'via_host_link': instance.viaHostLink,
  'is_split': instance.isSplit,
  'hold_expires_at': instance.holdExpiresAt?.toIso8601String(),
  'status': _$BookingStatusEnumMap[instance.status]!,
  'cancelled_at': instance.cancelledAt?.toIso8601String(),
  'cancel_reason': instance.cancelReason,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$FundedByEnumMap = {
  FundedBy.platform: 'platform',
  FundedBy.host: 'host',
};

const _$CommissionScopeEnumMap = {
  CommissionScope.standard: 'default',
  CommissionScope.starHost: 'star_host',
  CommissionScope.deal: 'deal',
  CommissionScope.category: 'category',
  CommissionScope.host: 'host',
};

const _$BookingStatusEnumMap = {
  BookingStatus.pendingPayment: 'pending_payment',
  BookingStatus.awaitingFriends: 'awaiting_friends',
  BookingStatus.confirmed: 'confirmed',
  BookingStatus.completed: 'completed',
  BookingStatus.cancelledByUser: 'cancelled_by_user',
  BookingStatus.cancelledByHost: 'cancelled_by_host',
  BookingStatus.expired: 'expired',
};
