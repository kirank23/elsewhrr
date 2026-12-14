// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_badges.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserBadge {

 String get userId; String get badgeId; DateTime get earnedAt; bool get seenCelebration;
/// Create a copy of UserBadge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserBadgeCopyWith<UserBadge> get copyWith => _$UserBadgeCopyWithImpl<UserBadge>(this as UserBadge, _$identity);

  /// Serializes this UserBadge to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserBadge;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserBadge&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.badgeId, _this.badgeId) || other.badgeId == _this.badgeId)&&(identical(other.earnedAt, _this.earnedAt) || other.earnedAt == _this.earnedAt)&&(identical(other.seenCelebration, _this.seenCelebration) || other.seenCelebration == _this.seenCelebration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserBadge;
  return Object.hash(runtimeType,_this.userId,_this.badgeId,_this.earnedAt,_this.seenCelebration);
}

@override
String toString() {
  final _this = this as UserBadge;
  return 'UserBadge(userId: ${_this.userId}, badgeId: ${_this.badgeId}, earnedAt: ${_this.earnedAt}, seenCelebration: ${_this.seenCelebration})';
}


}

/// @nodoc
abstract mixin class $UserBadgeCopyWith<$Res>  {
  factory $UserBadgeCopyWith(UserBadge value, $Res Function(UserBadge) _then) = _$UserBadgeCopyWithImpl;
@useResult
$Res call({
 String userId, String badgeId, DateTime earnedAt, bool seenCelebration
});




}
/// @nodoc
class _$UserBadgeCopyWithImpl<$Res>
    implements $UserBadgeCopyWith<$Res> {
  _$UserBadgeCopyWithImpl(this._self, this._then);

  final UserBadge _self;
  final $Res Function(UserBadge) _then;

/// Create a copy of UserBadge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? badgeId = null,Object? earnedAt = null,Object? seenCelebration = null,}) {
  return _then(UserBadge(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,earnedAt: null == earnedAt ? _self.earnedAt : earnedAt // ignore: cast_nullable_to_non_nullable
as DateTime,seenCelebration: null == seenCelebration ? _self.seenCelebration : seenCelebration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UserBadge].
extension UserBadgePatterns on UserBadge {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserBadge value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserBadge() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserBadge value)  $default,){
final _that = this;
switch (_that) {
case _UserBadge():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserBadge value)?  $default,){
final _that = this;
switch (_that) {
case _UserBadge() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String badgeId,  DateTime earnedAt,  bool seenCelebration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserBadge() when $default != null:
return $default(_that.userId,_that.badgeId,_that.earnedAt,_that.seenCelebration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String badgeId,  DateTime earnedAt,  bool seenCelebration)  $default,) {final _that = this;
switch (_that) {
case _UserBadge():
return $default(_that.userId,_that.badgeId,_that.earnedAt,_that.seenCelebration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String badgeId,  DateTime earnedAt,  bool seenCelebration)?  $default,) {final _that = this;
switch (_that) {
case _UserBadge() when $default != null:
return $default(_that.userId,_that.badgeId,_that.earnedAt,_that.seenCelebration);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _UserBadge extends UserBadge {
  const _UserBadge({required this.userId, required this.badgeId, required this.earnedAt, this.seenCelebration = false}): super._();
  factory _UserBadge.fromJson(Map<String, dynamic> json) => _$UserBadgeFromJson(json);

@override final  String userId;
@override final  String badgeId;
@override final  DateTime earnedAt;
@override@JsonKey() final  bool seenCelebration;

/// Create a copy of UserBadge
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserBadgeCopyWith<_UserBadge> get copyWith => __$UserBadgeCopyWithImpl<_UserBadge>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserBadgeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserBadge&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.badgeId, badgeId) || other.badgeId == badgeId)&&(identical(other.earnedAt, earnedAt) || other.earnedAt == earnedAt)&&(identical(other.seenCelebration, seenCelebration) || other.seenCelebration == seenCelebration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,badgeId,earnedAt,seenCelebration);
}

@override
String toString() {
    return 'UserBadge(userId: $userId, badgeId: $badgeId, earnedAt: $earnedAt, seenCelebration: $seenCelebration)';
}


}

/// @nodoc
abstract mixin class _$UserBadgeCopyWith<$Res> implements $UserBadgeCopyWith<$Res> {
  factory _$UserBadgeCopyWith(_UserBadge value, $Res Function(_UserBadge) _then) = __$UserBadgeCopyWithImpl;
@override @useResult
$Res call({
 String userId, String badgeId, DateTime earnedAt, bool seenCelebration
});




}
/// @nodoc
class __$UserBadgeCopyWithImpl<$Res>
    implements _$UserBadgeCopyWith<$Res> {
  __$UserBadgeCopyWithImpl(this._self, this._then);

  final _UserBadge _self;
  final $Res Function(_UserBadge) _then;

/// Create a copy of UserBadge
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? badgeId = null,Object? earnedAt = null,Object? seenCelebration = null,}) {
  return _then(_UserBadge(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,earnedAt: null == earnedAt ? _self.earnedAt : earnedAt // ignore: cast_nullable_to_non_nullable
as DateTime,seenCelebration: null == seenCelebration ? _self.seenCelebration : seenCelebration // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
