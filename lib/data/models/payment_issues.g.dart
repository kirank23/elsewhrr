// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_issues.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentIssue _$PaymentIssueFromJson(Map<String, dynamic> json) =>
    _PaymentIssue(
      id: json['id'] as String,
      kind: $enumDecode(_$PaymentIssueKindEnumMap, json['kind']),
      bookingId: json['booking_id'] as String?,
      refundId: json['refund_id'] as String?,
      title: json['title'] as String,
      amountPaise: (json['amount_paise'] as num).toInt(),
      detail: json['detail'] as String,
      respondBy: json['respond_by'] == null
          ? null
          : DateTime.parse(json['respond_by'] as String),
      status:
          $enumDecodeNullable(_$PaymentIssueStatusEnumMap, json['status']) ??
          PaymentIssueStatus.open,
      resolution: json['resolution'] as String?,
      resolvedBy: json['resolved_by'] as String?,
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$PaymentIssueToJson(_PaymentIssue instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$PaymentIssueKindEnumMap[instance.kind]!,
      'booking_id': instance.bookingId,
      'refund_id': instance.refundId,
      'title': instance.title,
      'amount_paise': instance.amountPaise,
      'detail': instance.detail,
      'respond_by': instance.respondBy?.toIso8601String(),
      'status': _$PaymentIssueStatusEnumMap[instance.status]!,
      'resolution': instance.resolution,
      'resolved_by': instance.resolvedBy,
      'resolved_at': instance.resolvedAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$PaymentIssueKindEnumMap = {
  PaymentIssueKind.refundFailed: 'refund_failed',
  PaymentIssueKind.dispute: 'dispute',
  PaymentIssueKind.latePayment: 'late_payment',
  PaymentIssueKind.ledgerMismatch: 'ledger_mismatch',
};

const _$PaymentIssueStatusEnumMap = {
  PaymentIssueStatus.open: 'open',
  PaymentIssueStatus.waiting: 'waiting',
  PaymentIssueStatus.resolved: 'resolved',
};
