// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_rates.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExchangeRate _$ExchangeRateFromJson(Map<String, dynamic> json) =>
    _ExchangeRate(
      currency: json['currency'] as String,
      inrPerUnit: (json['inr_per_unit'] as num).toDouble(),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ExchangeRateToJson(_ExchangeRate instance) =>
    <String, dynamic>{
      'currency': instance.currency,
      'inr_per_unit': instance.inrPerUnit,
      'updated_at': instance.updatedAt.toIso8601String(),
    };
