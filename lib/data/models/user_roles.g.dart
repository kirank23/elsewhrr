// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_roles.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserRole _$UserRoleFromJson(Map<String, dynamic> json) => _UserRole(
  userId: json['user_id'] as String,
  role: $enumDecode(_$AppRoleEnumMap, json['role']),
  grantedAt: DateTime.parse(json['granted_at'] as String),
);

Map<String, dynamic> _$UserRoleToJson(_UserRole instance) => <String, dynamic>{
  'user_id': instance.userId,
  'role': _$AppRoleEnumMap[instance.role]!,
  'granted_at': instance.grantedAt.toIso8601String(),
};

const _$AppRoleEnumMap = {
  AppRole.customer: 'customer',
  AppRole.host: 'host',
  AppRole.admin: 'admin',
  AppRole.adminFinance: 'admin_finance',
  AppRole.support: 'support',
};
