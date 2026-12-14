// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_notices.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CommissionNotice _$CommissionNoticeFromJson(Map<String, dynamic> json) =>
    _CommissionNotice(
      id: json['id'] as String,
      ruleId: json['rule_id'] as String,
      hostId: json['host_id'] as String,
      oldRateBps: (json['old_rate_bps'] as num).toInt(),
      newRateBps: (json['new_rate_bps'] as num).toInt(),
      effectiveFrom: DateTime.parse(json['effective_from'] as String),
      notifiedAt: json['notified_at'] == null
          ? null
          : DateTime.parse(json['notified_at'] as String),
      cancelledAt: json['cancelled_at'] == null
          ? null
          : DateTime.parse(json['cancelled_at'] as String),
    );

Map<String, dynamic> _$CommissionNoticeToJson(_CommissionNotice instance) =>
    <String, dynamic>{
      'id': instance.id,
      'rule_id': instance.ruleId,
      'host_id': instance.hostId,
      'old_rate_bps': instance.oldRateBps,
      'new_rate_bps': instance.newRateBps,
      'effective_from': instance.effectiveFrom.toIso8601String(),
      'notified_at': instance.notifiedAt?.toIso8601String(),
      'cancelled_at': instance.cancelledAt?.toIso8601String(),
    };
