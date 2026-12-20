// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'city_votes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CityVote {

 String get userId; String get cityName; DateTime get createdAt;
/// Create a copy of CityVote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CityVoteCopyWith<CityVote> get copyWith => _$CityVoteCopyWithImpl<CityVote>(this as CityVote, _$identity);

  /// Serializes this CityVote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CityVote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CityVote&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.cityName, _this.cityName) || other.cityName == _this.cityName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CityVote;
  return Object.hash(runtimeType,_this.userId,_this.cityName,_this.createdAt);
}

@override
String toString() {
  final _this = this as CityVote;
  return 'CityVote(userId: ${_this.userId}, cityName: ${_this.cityName}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CityVoteCopyWith<$Res>  {
  factory $CityVoteCopyWith(CityVote value, $Res Function(CityVote) _then) = _$CityVoteCopyWithImpl;
@useResult
$Res call({
 String userId, String cityName, DateTime createdAt
});




}
/// @nodoc
class _$CityVoteCopyWithImpl<$Res>
    implements $CityVoteCopyWith<$Res> {
  _$CityVoteCopyWithImpl(this._self, this._then);

  final CityVote _self;
  final $Res Function(CityVote) _then;

/// Create a copy of CityVote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? cityName = null,Object? createdAt = null,}) {
  return _then(CityVote(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CityVote].
extension CityVotePatterns on CityVote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CityVote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CityVote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CityVote value)  $default,){
final _that = this;
switch (_that) {
case _CityVote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CityVote value)?  $default,){
final _that = this;
switch (_that) {
case _CityVote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String cityName,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CityVote() when $default != null:
return $default(_that.userId,_that.cityName,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String cityName,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CityVote():
return $default(_that.userId,_that.cityName,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String cityName,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CityVote() when $default != null:
return $default(_that.userId,_that.cityName,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CityVote extends CityVote {
  const _CityVote({required this.userId, required this.cityName, required this.createdAt}): super._();
  factory _CityVote.fromJson(Map<String, dynamic> json) => _$CityVoteFromJson(json);

@override final  String userId;
@override final  String cityName;
@override final  DateTime createdAt;

/// Create a copy of CityVote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CityVoteCopyWith<_CityVote> get copyWith => __$CityVoteCopyWithImpl<_CityVote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CityVoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CityVote&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.cityName, cityName) || other.cityName == cityName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,cityName,createdAt);
}

@override
String toString() {
    return 'CityVote(userId: $userId, cityName: $cityName, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CityVoteCopyWith<$Res> implements $CityVoteCopyWith<$Res> {
  factory _$CityVoteCopyWith(_CityVote value, $Res Function(_CityVote) _then) = __$CityVoteCopyWithImpl;
@override @useResult
$Res call({
 String userId, String cityName, DateTime createdAt
});




}
/// @nodoc
class __$CityVoteCopyWithImpl<$Res>
    implements _$CityVoteCopyWith<$Res> {
  __$CityVoteCopyWithImpl(this._self, this._then);

  final _CityVote _self;
  final $Res Function(_CityVote) _then;

/// Create a copy of CityVote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? cityName = null,Object? createdAt = null,}) {
  return _then(_CityVote(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,cityName: null == cityName ? _self.cityName : cityName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
