// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hosts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Host {

 String get id; String get userId; String get displayName; String? get bio; String get cityId; bool get isStarHost; DateTime? get starHostSince; double get ratingAvg; int get ratingCount; int? get responseMinutesAvg; int get cancellationRateBps; int get guestsHosted; VendorType get vendorType; String? get payoutAccountRef; HostPayoutStatus get payoutStatus; Map<String, bool> get onboardingSteps; DateTime get createdAt;
/// Create a copy of Host
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HostCopyWith<Host> get copyWith => _$HostCopyWithImpl<Host>(this as Host, _$identity);

  /// Serializes this Host to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Host;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Host&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.isStarHost, _this.isStarHost) || other.isStarHost == _this.isStarHost)&&(identical(other.starHostSince, _this.starHostSince) || other.starHostSince == _this.starHostSince)&&(identical(other.ratingAvg, _this.ratingAvg) || other.ratingAvg == _this.ratingAvg)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount)&&(identical(other.responseMinutesAvg, _this.responseMinutesAvg) || other.responseMinutesAvg == _this.responseMinutesAvg)&&(identical(other.cancellationRateBps, _this.cancellationRateBps) || other.cancellationRateBps == _this.cancellationRateBps)&&(identical(other.guestsHosted, _this.guestsHosted) || other.guestsHosted == _this.guestsHosted)&&(identical(other.vendorType, _this.vendorType) || other.vendorType == _this.vendorType)&&(identical(other.payoutAccountRef, _this.payoutAccountRef) || other.payoutAccountRef == _this.payoutAccountRef)&&(identical(other.payoutStatus, _this.payoutStatus) || other.payoutStatus == _this.payoutStatus)&&const DeepCollectionEquality().equals(other.onboardingSteps, _this.onboardingSteps)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Host;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.displayName,_this.bio,_this.cityId,_this.isStarHost,_this.starHostSince,_this.ratingAvg,_this.ratingCount,_this.responseMinutesAvg,_this.cancellationRateBps,_this.guestsHosted,_this.vendorType,_this.payoutAccountRef,_this.payoutStatus,const DeepCollectionEquality().hash(_this.onboardingSteps),_this.createdAt);
}

@override
String toString() {
  final _this = this as Host;
  return 'Host(id: ${_this.id}, userId: ${_this.userId}, displayName: ${_this.displayName}, bio: ${_this.bio}, cityId: ${_this.cityId}, isStarHost: ${_this.isStarHost}, starHostSince: ${_this.starHostSince}, ratingAvg: ${_this.ratingAvg}, ratingCount: ${_this.ratingCount}, responseMinutesAvg: ${_this.responseMinutesAvg}, cancellationRateBps: ${_this.cancellationRateBps}, guestsHosted: ${_this.guestsHosted}, vendorType: ${_this.vendorType}, payoutAccountRef: ${_this.payoutAccountRef}, payoutStatus: ${_this.payoutStatus}, onboardingSteps: ${_this.onboardingSteps}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $HostCopyWith<$Res>  {
  factory $HostCopyWith(Host value, $Res Function(Host) _then) = _$HostCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String displayName, String? bio, String cityId, bool isStarHost, DateTime? starHostSince, double ratingAvg, int ratingCount, int? responseMinutesAvg, int cancellationRateBps, int guestsHosted, VendorType vendorType, String? payoutAccountRef, HostPayoutStatus payoutStatus, Map<String, bool> onboardingSteps, DateTime createdAt
});




}
/// @nodoc
class _$HostCopyWithImpl<$Res>
    implements $HostCopyWith<$Res> {
  _$HostCopyWithImpl(this._self, this._then);

  final Host _self;
  final $Res Function(Host) _then;

/// Create a copy of Host
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? displayName = null,Object? bio = freezed,Object? cityId = null,Object? isStarHost = null,Object? starHostSince = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? responseMinutesAvg = freezed,Object? cancellationRateBps = null,Object? guestsHosted = null,Object? vendorType = null,Object? payoutAccountRef = freezed,Object? payoutStatus = null,Object? onboardingSteps = null,Object? createdAt = null,}) {
  return _then(Host(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,isStarHost: null == isStarHost ? _self.isStarHost : isStarHost // ignore: cast_nullable_to_non_nullable
as bool,starHostSince: freezed == starHostSince ? _self.starHostSince : starHostSince // ignore: cast_nullable_to_non_nullable
as DateTime?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,responseMinutesAvg: freezed == responseMinutesAvg ? _self.responseMinutesAvg : responseMinutesAvg // ignore: cast_nullable_to_non_nullable
as int?,cancellationRateBps: null == cancellationRateBps ? _self.cancellationRateBps : cancellationRateBps // ignore: cast_nullable_to_non_nullable
as int,guestsHosted: null == guestsHosted ? _self.guestsHosted : guestsHosted // ignore: cast_nullable_to_non_nullable
as int,vendorType: null == vendorType ? _self.vendorType : vendorType // ignore: cast_nullable_to_non_nullable
as VendorType,payoutAccountRef: freezed == payoutAccountRef ? _self.payoutAccountRef : payoutAccountRef // ignore: cast_nullable_to_non_nullable
as String?,payoutStatus: null == payoutStatus ? _self.payoutStatus : payoutStatus // ignore: cast_nullable_to_non_nullable
as HostPayoutStatus,onboardingSteps: null == onboardingSteps ? _self.onboardingSteps : onboardingSteps // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Host].
extension HostPatterns on Host {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Host value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Host() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Host value)  $default,){
final _that = this;
switch (_that) {
case _Host():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Host value)?  $default,){
final _that = this;
switch (_that) {
case _Host() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String displayName,  String? bio,  String cityId,  bool isStarHost,  DateTime? starHostSince,  double ratingAvg,  int ratingCount,  int? responseMinutesAvg,  int cancellationRateBps,  int guestsHosted,  VendorType vendorType,  String? payoutAccountRef,  HostPayoutStatus payoutStatus,  Map<String, bool> onboardingSteps,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Host() when $default != null:
return $default(_that.id,_that.userId,_that.displayName,_that.bio,_that.cityId,_that.isStarHost,_that.starHostSince,_that.ratingAvg,_that.ratingCount,_that.responseMinutesAvg,_that.cancellationRateBps,_that.guestsHosted,_that.vendorType,_that.payoutAccountRef,_that.payoutStatus,_that.onboardingSteps,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String displayName,  String? bio,  String cityId,  bool isStarHost,  DateTime? starHostSince,  double ratingAvg,  int ratingCount,  int? responseMinutesAvg,  int cancellationRateBps,  int guestsHosted,  VendorType vendorType,  String? payoutAccountRef,  HostPayoutStatus payoutStatus,  Map<String, bool> onboardingSteps,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Host():
return $default(_that.id,_that.userId,_that.displayName,_that.bio,_that.cityId,_that.isStarHost,_that.starHostSince,_that.ratingAvg,_that.ratingCount,_that.responseMinutesAvg,_that.cancellationRateBps,_that.guestsHosted,_that.vendorType,_that.payoutAccountRef,_that.payoutStatus,_that.onboardingSteps,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String displayName,  String? bio,  String cityId,  bool isStarHost,  DateTime? starHostSince,  double ratingAvg,  int ratingCount,  int? responseMinutesAvg,  int cancellationRateBps,  int guestsHosted,  VendorType vendorType,  String? payoutAccountRef,  HostPayoutStatus payoutStatus,  Map<String, bool> onboardingSteps,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Host() when $default != null:
return $default(_that.id,_that.userId,_that.displayName,_that.bio,_that.cityId,_that.isStarHost,_that.starHostSince,_that.ratingAvg,_that.ratingCount,_that.responseMinutesAvg,_that.cancellationRateBps,_that.guestsHosted,_that.vendorType,_that.payoutAccountRef,_that.payoutStatus,_that.onboardingSteps,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Host extends Host {
  const _Host({required this.id, required this.userId, required this.displayName, this.bio, required this.cityId, this.isStarHost = false, this.starHostSince, this.ratingAvg = 0.0, this.ratingCount = 0, this.responseMinutesAvg, this.cancellationRateBps = 0, this.guestsHosted = 0, this.vendorType = VendorType.individual, this.payoutAccountRef, this.payoutStatus = HostPayoutStatus.notStarted,  Map<String, bool> onboardingSteps = const <String, bool>{}, required this.createdAt}): _onboardingSteps = onboardingSteps,super._();
  factory _Host.fromJson(Map<String, dynamic> json) => _$HostFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String displayName;
@override final  String? bio;
@override final  String cityId;
@override@JsonKey() final  bool isStarHost;
@override final  DateTime? starHostSince;
@override@JsonKey() final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
@override final  int? responseMinutesAvg;
@override@JsonKey() final  int cancellationRateBps;
@override@JsonKey() final  int guestsHosted;
@override@JsonKey() final  VendorType vendorType;
@override final  String? payoutAccountRef;
@override@JsonKey() final  HostPayoutStatus payoutStatus;
 final  Map<String, bool> _onboardingSteps;
@override@JsonKey() Map<String, bool> get onboardingSteps {
  if (_onboardingSteps is EqualUnmodifiableMapView) return _onboardingSteps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_onboardingSteps);
}

@override final  DateTime createdAt;

/// Create a copy of Host
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HostCopyWith<_Host> get copyWith => __$HostCopyWithImpl<_Host>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HostToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Host&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.isStarHost, isStarHost) || other.isStarHost == isStarHost)&&(identical(other.starHostSince, starHostSince) || other.starHostSince == starHostSince)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.responseMinutesAvg, responseMinutesAvg) || other.responseMinutesAvg == responseMinutesAvg)&&(identical(other.cancellationRateBps, cancellationRateBps) || other.cancellationRateBps == cancellationRateBps)&&(identical(other.guestsHosted, guestsHosted) || other.guestsHosted == guestsHosted)&&(identical(other.vendorType, vendorType) || other.vendorType == vendorType)&&(identical(other.payoutAccountRef, payoutAccountRef) || other.payoutAccountRef == payoutAccountRef)&&(identical(other.payoutStatus, payoutStatus) || other.payoutStatus == payoutStatus)&&const DeepCollectionEquality().equals(other.onboardingSteps, _onboardingSteps)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,displayName,bio,cityId,isStarHost,starHostSince,ratingAvg,ratingCount,responseMinutesAvg,cancellationRateBps,guestsHosted,vendorType,payoutAccountRef,payoutStatus,const DeepCollectionEquality().hash(_onboardingSteps),createdAt);
}

@override
String toString() {
    return 'Host(id: $id, userId: $userId, displayName: $displayName, bio: $bio, cityId: $cityId, isStarHost: $isStarHost, starHostSince: $starHostSince, ratingAvg: $ratingAvg, ratingCount: $ratingCount, responseMinutesAvg: $responseMinutesAvg, cancellationRateBps: $cancellationRateBps, guestsHosted: $guestsHosted, vendorType: $vendorType, payoutAccountRef: $payoutAccountRef, payoutStatus: $payoutStatus, onboardingSteps: $onboardingSteps, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$HostCopyWith<$Res> implements $HostCopyWith<$Res> {
  factory _$HostCopyWith(_Host value, $Res Function(_Host) _then) = __$HostCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String displayName, String? bio, String cityId, bool isStarHost, DateTime? starHostSince, double ratingAvg, int ratingCount, int? responseMinutesAvg, int cancellationRateBps, int guestsHosted, VendorType vendorType, String? payoutAccountRef, HostPayoutStatus payoutStatus, Map<String, bool> onboardingSteps, DateTime createdAt
});




}
/// @nodoc
class __$HostCopyWithImpl<$Res>
    implements _$HostCopyWith<$Res> {
  __$HostCopyWithImpl(this._self, this._then);

  final _Host _self;
  final $Res Function(_Host) _then;

/// Create a copy of Host
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? displayName = null,Object? bio = freezed,Object? cityId = null,Object? isStarHost = null,Object? starHostSince = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? responseMinutesAvg = freezed,Object? cancellationRateBps = null,Object? guestsHosted = null,Object? vendorType = null,Object? payoutAccountRef = freezed,Object? payoutStatus = null,Object? onboardingSteps = null,Object? createdAt = null,}) {
  return _then(_Host(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,isStarHost: null == isStarHost ? _self.isStarHost : isStarHost // ignore: cast_nullable_to_non_nullable
as bool,starHostSince: freezed == starHostSince ? _self.starHostSince : starHostSince // ignore: cast_nullable_to_non_nullable
as DateTime?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,responseMinutesAvg: freezed == responseMinutesAvg ? _self.responseMinutesAvg : responseMinutesAvg // ignore: cast_nullable_to_non_nullable
as int?,cancellationRateBps: null == cancellationRateBps ? _self.cancellationRateBps : cancellationRateBps // ignore: cast_nullable_to_non_nullable
as int,guestsHosted: null == guestsHosted ? _self.guestsHosted : guestsHosted // ignore: cast_nullable_to_non_nullable
as int,vendorType: null == vendorType ? _self.vendorType : vendorType // ignore: cast_nullable_to_non_nullable
as VendorType,payoutAccountRef: freezed == payoutAccountRef ? _self.payoutAccountRef : payoutAccountRef // ignore: cast_nullable_to_non_nullable
as String?,payoutStatus: null == payoutStatus ? _self.payoutStatus : payoutStatus // ignore: cast_nullable_to_non_nullable
as HostPayoutStatus,onboardingSteps: null == onboardingSteps ? _self._onboardingSteps : onboardingSteps // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
