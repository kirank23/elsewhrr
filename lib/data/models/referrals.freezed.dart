// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'referrals.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Referral {

 String get id; String get referrerId; String? get inviteePhoneHash; String? get inviteeId; String get status; int get rewardPaise; DateTime? get remindedAt; DateTime get createdAt;
/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReferralCopyWith<Referral> get copyWith => _$ReferralCopyWithImpl<Referral>(this as Referral, _$identity);

  /// Serializes this Referral to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Referral;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Referral&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.referrerId, _this.referrerId) || other.referrerId == _this.referrerId)&&(identical(other.inviteePhoneHash, _this.inviteePhoneHash) || other.inviteePhoneHash == _this.inviteePhoneHash)&&(identical(other.inviteeId, _this.inviteeId) || other.inviteeId == _this.inviteeId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.rewardPaise, _this.rewardPaise) || other.rewardPaise == _this.rewardPaise)&&(identical(other.remindedAt, _this.remindedAt) || other.remindedAt == _this.remindedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Referral;
  return Object.hash(runtimeType,_this.id,_this.referrerId,_this.inviteePhoneHash,_this.inviteeId,_this.status,_this.rewardPaise,_this.remindedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as Referral;
  return 'Referral(id: ${_this.id}, referrerId: ${_this.referrerId}, inviteePhoneHash: ${_this.inviteePhoneHash}, inviteeId: ${_this.inviteeId}, status: ${_this.status}, rewardPaise: ${_this.rewardPaise}, remindedAt: ${_this.remindedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ReferralCopyWith<$Res>  {
  factory $ReferralCopyWith(Referral value, $Res Function(Referral) _then) = _$ReferralCopyWithImpl;
@useResult
$Res call({
 String id, String referrerId, String? inviteePhoneHash, String? inviteeId, String status, int rewardPaise, DateTime? remindedAt, DateTime createdAt
});




}
/// @nodoc
class _$ReferralCopyWithImpl<$Res>
    implements $ReferralCopyWith<$Res> {
  _$ReferralCopyWithImpl(this._self, this._then);

  final Referral _self;
  final $Res Function(Referral) _then;

/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? referrerId = null,Object? inviteePhoneHash = freezed,Object? inviteeId = freezed,Object? status = null,Object? rewardPaise = null,Object? remindedAt = freezed,Object? createdAt = null,}) {
  return _then(Referral(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,referrerId: null == referrerId ? _self.referrerId : referrerId // ignore: cast_nullable_to_non_nullable
as String,inviteePhoneHash: freezed == inviteePhoneHash ? _self.inviteePhoneHash : inviteePhoneHash // ignore: cast_nullable_to_non_nullable
as String?,inviteeId: freezed == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,rewardPaise: null == rewardPaise ? _self.rewardPaise : rewardPaise // ignore: cast_nullable_to_non_nullable
as int,remindedAt: freezed == remindedAt ? _self.remindedAt : remindedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Referral].
extension ReferralPatterns on Referral {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Referral value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Referral() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Referral value)  $default,){
final _that = this;
switch (_that) {
case _Referral():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Referral value)?  $default,){
final _that = this;
switch (_that) {
case _Referral() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String referrerId,  String? inviteePhoneHash,  String? inviteeId,  String status,  int rewardPaise,  DateTime? remindedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Referral() when $default != null:
return $default(_that.id,_that.referrerId,_that.inviteePhoneHash,_that.inviteeId,_that.status,_that.rewardPaise,_that.remindedAt,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String referrerId,  String? inviteePhoneHash,  String? inviteeId,  String status,  int rewardPaise,  DateTime? remindedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Referral():
return $default(_that.id,_that.referrerId,_that.inviteePhoneHash,_that.inviteeId,_that.status,_that.rewardPaise,_that.remindedAt,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String referrerId,  String? inviteePhoneHash,  String? inviteeId,  String status,  int rewardPaise,  DateTime? remindedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Referral() when $default != null:
return $default(_that.id,_that.referrerId,_that.inviteePhoneHash,_that.inviteeId,_that.status,_that.rewardPaise,_that.remindedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Referral extends Referral {
  const _Referral({required this.id, required this.referrerId, this.inviteePhoneHash, this.inviteeId, this.status = 'invited', this.rewardPaise = 20000, this.remindedAt, required this.createdAt}): super._();
  factory _Referral.fromJson(Map<String, dynamic> json) => _$ReferralFromJson(json);

@override final  String id;
@override final  String referrerId;
@override final  String? inviteePhoneHash;
@override final  String? inviteeId;
@override@JsonKey() final  String status;
@override@JsonKey() final  int rewardPaise;
@override final  DateTime? remindedAt;
@override final  DateTime createdAt;

/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReferralCopyWith<_Referral> get copyWith => __$ReferralCopyWithImpl<_Referral>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReferralToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Referral&&(identical(other.id, id) || other.id == id)&&(identical(other.referrerId, referrerId) || other.referrerId == referrerId)&&(identical(other.inviteePhoneHash, inviteePhoneHash) || other.inviteePhoneHash == inviteePhoneHash)&&(identical(other.inviteeId, inviteeId) || other.inviteeId == inviteeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.rewardPaise, rewardPaise) || other.rewardPaise == rewardPaise)&&(identical(other.remindedAt, remindedAt) || other.remindedAt == remindedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,referrerId,inviteePhoneHash,inviteeId,status,rewardPaise,remindedAt,createdAt);
}

@override
String toString() {
    return 'Referral(id: $id, referrerId: $referrerId, inviteePhoneHash: $inviteePhoneHash, inviteeId: $inviteeId, status: $status, rewardPaise: $rewardPaise, remindedAt: $remindedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ReferralCopyWith<$Res> implements $ReferralCopyWith<$Res> {
  factory _$ReferralCopyWith(_Referral value, $Res Function(_Referral) _then) = __$ReferralCopyWithImpl;
@override @useResult
$Res call({
 String id, String referrerId, String? inviteePhoneHash, String? inviteeId, String status, int rewardPaise, DateTime? remindedAt, DateTime createdAt
});




}
/// @nodoc
class __$ReferralCopyWithImpl<$Res>
    implements _$ReferralCopyWith<$Res> {
  __$ReferralCopyWithImpl(this._self, this._then);

  final _Referral _self;
  final $Res Function(_Referral) _then;

/// Create a copy of Referral
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? referrerId = null,Object? inviteePhoneHash = freezed,Object? inviteeId = freezed,Object? status = null,Object? rewardPaise = null,Object? remindedAt = freezed,Object? createdAt = null,}) {
  return _then(_Referral(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,referrerId: null == referrerId ? _self.referrerId : referrerId // ignore: cast_nullable_to_non_nullable
as String,inviteePhoneHash: freezed == inviteePhoneHash ? _self.inviteePhoneHash : inviteePhoneHash // ignore: cast_nullable_to_non_nullable
as String?,inviteeId: freezed == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,rewardPaise: null == rewardPaise ? _self.rewardPaise : rewardPaise // ignore: cast_nullable_to_non_nullable
as int,remindedAt: freezed == remindedAt ? _self.remindedAt : remindedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
