// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'host_applications.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HostApplication _$HostApplicationFromJson(Map<String, dynamic> json) =>
    _HostApplication(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      businessName: json['business_name'] as String,
      cityId: json['city_id'] as String,
      categories: (json['categories'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      yearsRunning: (json['years_running'] as num?)?.toInt() ?? 0,
      instagramUrl: json['instagram_url'] as String?,
      websiteUrl: json['website_url'] as String?,
      about: json['about'] as String,
      status:
          $enumDecodeNullable(_$HostApplicationStatusEnumMap, json['status']) ??
          HostApplicationStatus.submitted,
      trialVisitAt: json['trial_visit_at'] == null
          ? null
          : DateTime.parse(json['trial_visit_at'] as String),
      adminNote: json['admin_note'] as String?,
      decidedBy: json['decided_by'] as String?,
      decidedAt: json['decided_at'] == null
          ? null
          : DateTime.parse(json['decided_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$HostApplicationToJson(_HostApplication instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'business_name': instance.businessName,
      'city_id': instance.cityId,
      'categories': instance.categories,
      'years_running': instance.yearsRunning,
      'instagram_url': instance.instagramUrl,
      'website_url': instance.websiteUrl,
      'about': instance.about,
      'status': _$HostApplicationStatusEnumMap[instance.status]!,
      'trial_visit_at': instance.trialVisitAt?.toIso8601String(),
      'admin_note': instance.adminNote,
      'decided_by': instance.decidedBy,
      'decided_at': instance.decidedAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$HostApplicationStatusEnumMap = {
  HostApplicationStatus.submitted: 'submitted',
  HostApplicationStatus.trialScheduled: 'trial_scheduled',
  HostApplicationStatus.approved: 'approved',
  HostApplicationStatus.rejected: 'rejected',
};
