// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_shares.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentShare _$PaymentShareFromJson(Map<String, dynamic> json) =>
    _PaymentShare(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      payerUserId: json['payer_user_id'] as String?,
      payerName: json['payer_name'] as String,
      amountPaise: (json['amount_paise'] as num).toInt(),
      creditsUsedPaise: (json['credits_used_paise'] as num?)?.toInt() ?? 0,
      status:
          $enumDecodeNullable(_$ShareStatusEnumMap, json['status']) ??
          ShareStatus.pending,
      paymentLinkUrl: json['payment_link_url'] as String?,
      paidAt: json['paid_at'] == null
          ? null
          : DateTime.parse(json['paid_at'] as String),
      reminderSentAt: json['reminder_sent_at'] == null
          ? null
          : DateTime.parse(json['reminder_sent_at'] as String),
    );

Map<String, dynamic> _$PaymentShareToJson(_PaymentShare instance) =>
    <String, dynamic>{
      'id': instance.id,
      'booking_id': instance.bookingId,
      'payer_user_id': instance.payerUserId,
      'payer_name': instance.payerName,
      'amount_paise': instance.amountPaise,
      'credits_used_paise': instance.creditsUsedPaise,
      'status': _$ShareStatusEnumMap[instance.status]!,
      'payment_link_url': instance.paymentLinkUrl,
      'paid_at': instance.paidAt?.toIso8601String(),
      'reminder_sent_at': instance.reminderSentAt?.toIso8601String(),
    };

const _$ShareStatusEnumMap = {
  ShareStatus.pending: 'pending',
  ShareStatus.paid: 'paid',
  ShareStatus.expired: 'expired',
  ShareStatus.refunded: 'refunded',
};
