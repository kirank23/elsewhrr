// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'star_host_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StarHostProgress _$StarHostProgressFromJson(Map<String, dynamic> json) =>
    _StarHostProgress(
      hostId: json['host_id'] as String,
      ratingAvg: (json['rating_avg'] as num).toDouble(),
      cancellationRateBps: (json['cancellation_rate_bps'] as num).toInt(),
      replyMinutesAvg: (json['reply_minutes_avg'] as num).toInt(),
      guestsHosted: (json['guests_hosted'] as num).toInt(),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$StarHostProgressToJson(_StarHostProgress instance) =>
    <String, dynamic>{
      'host_id': instance.hostId,
      'rating_avg': instance.ratingAvg,
      'cancellation_rate_bps': instance.cancellationRateBps,
      'reply_minutes_avg': instance.replyMinutesAvg,
      'guests_hosted': instance.guestsHosted,
      'updated_at': instance.updatedAt.toIso8601String(),
    };
