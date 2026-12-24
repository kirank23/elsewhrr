// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_area_stamps.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserAreaStamp {

 String get userId; String get areaId; StampTier get tier; DateTime? get goldAt; String? get rewardPromoId; bool get seenCelebration;
/// Create a copy of UserAreaStamp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserAreaStampCopyWith<UserAreaStamp> get copyWith => _$UserAreaStampCopyWithImpl<UserAreaStamp>(this as UserAreaStamp, _$identity);

  /// Serializes this UserAreaStamp to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserAreaStamp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserAreaStamp&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.areaId, _this.areaId) || other.areaId == _this.areaId)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.goldAt, _this.goldAt) || other.goldAt == _this.goldAt)&&(identical(other.rewardPromoId, _this.rewardPromoId) || other.rewardPromoId == _this.rewardPromoId)&&(identical(other.seenCelebration, _this.seenCelebration) || other.seenCelebration == _this.seenCelebration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserAreaStamp;
  return Object.hash(runtimeType,_this.userId,_this.areaId,_this.tier,_this.goldAt,_this.rewardPromoId,_this.seenCelebration);
}

@override
String toString() {
  final _this = this as UserAreaStamp;
  return 'UserAreaStamp(userId: ${_this.userId}, areaId: ${_this.areaId}, tier: ${_this.tier}, goldAt: ${_this.goldAt}, rewardPromoId: ${_this.rewardPromoId}, seenCelebration: ${_this.seenCelebration})';
}


}

/// @nodoc
abstract mixin class $UserAreaStampCopyWith<$Res>  {
  factory $UserAreaStampCopyWith(UserAreaStamp value, $Res Function(UserAreaStamp) _then) = _$UserAreaStampCopyWithImpl;
@useResult
$Res call({
 String userId, String areaId, StampTier tier, DateTime? goldAt, String? rewardPromoId, bool seenCelebration
});




}
/// @nodoc
class _$UserAreaStampCopyWithImpl<$Res>
    implements $UserAreaStampCopyWith<$Res> {
  _$UserAreaStampCopyWithImpl(this._self, this._then);

  final UserAreaStamp _self;
  final $Res Function(UserAreaStamp) _then;

/// Create a copy of UserAreaStamp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? areaId = null,Object? tier = null,Object? goldAt = freezed,Object? rewardPromoId = freezed,Object? seenCelebration = null,}) {
  return _then(UserAreaStamp(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,areaId: null == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as StampTier,goldAt: freezed == goldAt ? _self.goldAt : goldAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rewardPromoId: freezed == rewardPromoId ? _self.rewardPromoId : rewardPromoId // ignore: cast_nullable_to_non_nullable
as String?,seenCelebration: null == seenCelebration ? _self.seenCelebration : seenCelebration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UserAreaStamp].
extension UserAreaStampPatterns on UserAreaStamp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserAreaStamp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserAreaStamp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserAreaStamp value)  $default,){
final _that = this;
switch (_that) {
case _UserAreaStamp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserAreaStamp value)?  $default,){
final _that = this;
switch (_that) {
case _UserAreaStamp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String areaId,  StampTier tier,  DateTime? goldAt,  String? rewardPromoId,  bool seenCelebration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserAreaStamp() when $default != null:
return $default(_that.userId,_that.areaId,_that.tier,_that.goldAt,_that.rewardPromoId,_that.seenCelebration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String areaId,  StampTier tier,  DateTime? goldAt,  String? rewardPromoId,  bool seenCelebration)  $default,) {final _that = this;
switch (_that) {
case _UserAreaStamp():
return $default(_that.userId,_that.areaId,_that.tier,_that.goldAt,_that.rewardPromoId,_that.seenCelebration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String areaId,  StampTier tier,  DateTime? goldAt,  String? rewardPromoId,  bool seenCelebration)?  $default,) {final _that = this;
switch (_that) {
case _UserAreaStamp() when $default != null:
return $default(_that.userId,_that.areaId,_that.tier,_that.goldAt,_that.rewardPromoId,_that.seenCelebration);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _UserAreaStamp extends UserAreaStamp {
  const _UserAreaStamp({required this.userId, required this.areaId, required this.tier, this.goldAt, this.rewardPromoId, this.seenCelebration = false}): super._();
  factory _UserAreaStamp.fromJson(Map<String, dynamic> json) => _$UserAreaStampFromJson(json);

@override final  String userId;
@override final  String areaId;
@override final  StampTier tier;
@override final  DateTime? goldAt;
@override final  String? rewardPromoId;
@override@JsonKey() final  bool seenCelebration;

/// Create a copy of UserAreaStamp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserAreaStampCopyWith<_UserAreaStamp> get copyWith => __$UserAreaStampCopyWithImpl<_UserAreaStamp>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserAreaStampToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserAreaStamp&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.areaId, areaId) || other.areaId == areaId)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.goldAt, goldAt) || other.goldAt == goldAt)&&(identical(other.rewardPromoId, rewardPromoId) || other.rewardPromoId == rewardPromoId)&&(identical(other.seenCelebration, seenCelebration) || other.seenCelebration == seenCelebration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,areaId,tier,goldAt,rewardPromoId,seenCelebration);
}

@override
String toString() {
    return 'UserAreaStamp(userId: $userId, areaId: $areaId, tier: $tier, goldAt: $goldAt, rewardPromoId: $rewardPromoId, seenCelebration: $seenCelebration)';
}


}

/// @nodoc
abstract mixin class _$UserAreaStampCopyWith<$Res> implements $UserAreaStampCopyWith<$Res> {
  factory _$UserAreaStampCopyWith(_UserAreaStamp value, $Res Function(_UserAreaStamp) _then) = __$UserAreaStampCopyWithImpl;
@override @useResult
$Res call({
 String userId, String areaId, StampTier tier, DateTime? goldAt, String? rewardPromoId, bool seenCelebration
});




}
/// @nodoc
class __$UserAreaStampCopyWithImpl<$Res>
    implements _$UserAreaStampCopyWith<$Res> {
  __$UserAreaStampCopyWithImpl(this._self, this._then);

  final _UserAreaStamp _self;
  final $Res Function(_UserAreaStamp) _then;

/// Create a copy of UserAreaStamp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? areaId = null,Object? tier = null,Object? goldAt = freezed,Object? rewardPromoId = freezed,Object? seenCelebration = null,}) {
  return _then(_UserAreaStamp(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,areaId: null == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as StampTier,goldAt: freezed == goldAt ? _self.goldAt : goldAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rewardPromoId: freezed == rewardPromoId ? _self.rewardPromoId : rewardPromoId // ignore: cast_nullable_to_non_nullable
as String?,seenCelebration: null == seenCelebration ? _self.seenCelebration : seenCelebration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
