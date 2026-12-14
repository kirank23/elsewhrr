// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_rules.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CommissionRule _$CommissionRuleFromJson(Map<String, dynamic> json) =>
    _CommissionRule(
      id: json['id'] as String,
      scope: $enumDecode(_$CommissionScopeEnumMap, json['scope']),
      categoryId: json['category_id'] as String?,
      hostId: json['host_id'] as String?,
      rateBps: (json['rate_bps'] as num).toInt(),
      reason: json['reason'] as String?,
      version: (json['version'] as num).toInt(),
      effectiveFrom: DateTime.parse(json['effective_from'] as String),
      effectiveTo: json['effective_to'] == null
          ? null
          : DateTime.parse(json['effective_to'] as String),
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$CommissionRuleToJson(_CommissionRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scope': _$CommissionScopeEnumMap[instance.scope]!,
      'category_id': instance.categoryId,
      'host_id': instance.hostId,
      'rate_bps': instance.rateBps,
      'reason': instance.reason,
      'version': instance.version,
      'effective_from': instance.effectiveFrom.toIso8601String(),
      'effective_to': instance.effectiveTo?.toIso8601String(),
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$CommissionScopeEnumMap = {
  CommissionScope.standard: 'default',
  CommissionScope.starHost: 'star_host',
  CommissionScope.deal: 'deal',
  CommissionScope.category: 'category',
  CommissionScope.host: 'host',
};
