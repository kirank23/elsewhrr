// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_ledger.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreditLedger _$CreditLedgerFromJson(Map<String, dynamic> json) =>
    _CreditLedger(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amountPaise: (json['amount_paise'] as num).toInt(),
      reason: $enumDecode(_$CreditReasonEnumMap, json['reason']),
      bookingId: json['booking_id'] as String?,
      note: json['note'] as String?,
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$CreditLedgerToJson(_CreditLedger instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'amount_paise': instance.amountPaise,
      'reason': _$CreditReasonEnumMap[instance.reason]!,
      'booking_id': instance.bookingId,
      'note': instance.note,
      'expires_at': instance.expiresAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$CreditReasonEnumMap = {
  CreditReason.referral: 'referral',
  CreditReason.hostCancellation: 'host_cancellation',
  CreditReason.prize: 'prize',
  CreditReason.refundReturn: 'refund_return',
  CreditReason.bookingUse: 'booking_use',
  CreditReason.expiry: 'expiry',
  CreditReason.adminAdjustment: 'admin_adjustment',
  CreditReason.welcome: 'welcome',
};
