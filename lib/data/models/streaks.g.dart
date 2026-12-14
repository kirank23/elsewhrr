// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'streaks.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Streak _$StreakFromJson(Map<String, dynamic> json) => _Streak(
  userId: json['user_id'] as String,
  currentMonths: (json['current_months'] as num?)?.toInt() ?? 0,
  bestMonths: (json['best_months'] as num?)?.toInt() ?? 0,
  lastMonth: const NullableDateOnlyConverter().fromJson(
    json['last_month'] as String?,
  ),
  freezesLeft: (json['freezes_left'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$StreakToJson(_Streak instance) => <String, dynamic>{
  'user_id': instance.userId,
  'current_months': instance.currentMonths,
  'best_months': instance.bestMonths,
  'last_month': const NullableDateOnlyConverter().toJson(instance.lastMonth),
  'freezes_left': instance.freezesLeft,
};
