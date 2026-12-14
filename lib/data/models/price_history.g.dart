// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PriceHistory _$PriceHistoryFromJson(Map<String, dynamic> json) =>
    _PriceHistory(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      pricePaise: (json['price_paise'] as num).toInt(),
      effectiveFrom: DateTime.parse(json['effective_from'] as String),
    );

Map<String, dynamic> _$PriceHistoryToJson(_PriceHistory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'experience_id': instance.experienceId,
      'price_paise': instance.pricePaise,
      'effective_from': instance.effectiveFrom.toIso8601String(),
    };
