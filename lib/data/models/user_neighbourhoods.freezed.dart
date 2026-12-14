// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_neighbourhoods.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserNeighbourhood {

 String get userId; String get neighbourhoodId; DateTime get firstVisitedAt;
/// Create a copy of UserNeighbourhood
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserNeighbourhoodCopyWith<UserNeighbourhood> get copyWith => _$UserNeighbourhoodCopyWithImpl<UserNeighbourhood>(this as UserNeighbourhood, _$identity);

  /// Serializes this UserNeighbourhood to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserNeighbourhood;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserNeighbourhood&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.neighbourhoodId, _this.neighbourhoodId) || other.neighbourhoodId == _this.neighbourhoodId)&&(identical(other.firstVisitedAt, _this.firstVisitedAt) || other.firstVisitedAt == _this.firstVisitedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserNeighbourhood;
  return Object.hash(runtimeType,_this.userId,_this.neighbourhoodId,_this.firstVisitedAt);
}

@override
String toString() {
  final _this = this as UserNeighbourhood;
  return 'UserNeighbourhood(userId: ${_this.userId}, neighbourhoodId: ${_this.neighbourhoodId}, firstVisitedAt: ${_this.firstVisitedAt})';
}


}

/// @nodoc
abstract mixin class $UserNeighbourhoodCopyWith<$Res>  {
  factory $UserNeighbourhoodCopyWith(UserNeighbourhood value, $Res Function(UserNeighbourhood) _then) = _$UserNeighbourhoodCopyWithImpl;
@useResult
$Res call({
 String userId, String neighbourhoodId, DateTime firstVisitedAt
});




}
/// @nodoc
class _$UserNeighbourhoodCopyWithImpl<$Res>
    implements $UserNeighbourhoodCopyWith<$Res> {
  _$UserNeighbourhoodCopyWithImpl(this._self, this._then);

  final UserNeighbourhood _self;
  final $Res Function(UserNeighbourhood) _then;

/// Create a copy of UserNeighbourhood
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? neighbourhoodId = null,Object? firstVisitedAt = null,}) {
  return _then(UserNeighbourhood(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,neighbourhoodId: null == neighbourhoodId ? _self.neighbourhoodId : neighbourhoodId // ignore: cast_nullable_to_non_nullable
as String,firstVisitedAt: null == firstVisitedAt ? _self.firstVisitedAt : firstVisitedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [UserNeighbourhood].
extension UserNeighbourhoodPatterns on UserNeighbourhood {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserNeighbourhood value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserNeighbourhood() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserNeighbourhood value)  $default,){
final _that = this;
switch (_that) {
case _UserNeighbourhood():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserNeighbourhood value)?  $default,){
final _that = this;
switch (_that) {
case _UserNeighbourhood() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String neighbourhoodId,  DateTime firstVisitedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserNeighbourhood() when $default != null:
return $default(_that.userId,_that.neighbourhoodId,_that.firstVisitedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String neighbourhoodId,  DateTime firstVisitedAt)  $default,) {final _that = this;
switch (_that) {
case _UserNeighbourhood():
return $default(_that.userId,_that.neighbourhoodId,_that.firstVisitedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String neighbourhoodId,  DateTime firstVisitedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserNeighbourhood() when $default != null:
return $default(_that.userId,_that.neighbourhoodId,_that.firstVisitedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _UserNeighbourhood extends UserNeighbourhood {
  const _UserNeighbourhood({required this.userId, required this.neighbourhoodId, required this.firstVisitedAt}): super._();
  factory _UserNeighbourhood.fromJson(Map<String, dynamic> json) => _$UserNeighbourhoodFromJson(json);

@override final  String userId;
@override final  String neighbourhoodId;
@override final  DateTime firstVisitedAt;

/// Create a copy of UserNeighbourhood
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserNeighbourhoodCopyWith<_UserNeighbourhood> get copyWith => __$UserNeighbourhoodCopyWithImpl<_UserNeighbourhood>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserNeighbourhoodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserNeighbourhood&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.neighbourhoodId, neighbourhoodId) || other.neighbourhoodId == neighbourhoodId)&&(identical(other.firstVisitedAt, firstVisitedAt) || other.firstVisitedAt == firstVisitedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,neighbourhoodId,firstVisitedAt);
}

@override
String toString() {
    return 'UserNeighbourhood(userId: $userId, neighbourhoodId: $neighbourhoodId, firstVisitedAt: $firstVisitedAt)';
}


}

/// @nodoc
abstract mixin class _$UserNeighbourhoodCopyWith<$Res> implements $UserNeighbourhoodCopyWith<$Res> {
  factory _$UserNeighbourhoodCopyWith(_UserNeighbourhood value, $Res Function(_UserNeighbourhood) _then) = __$UserNeighbourhoodCopyWithImpl;
@override @useResult
$Res call({
 String userId, String neighbourhoodId, DateTime firstVisitedAt
});




}
/// @nodoc
class __$UserNeighbourhoodCopyWithImpl<$Res>
    implements _$UserNeighbourhoodCopyWith<$Res> {
  __$UserNeighbourhoodCopyWithImpl(this._self, this._then);

  final _UserNeighbourhood _self;
  final $Res Function(_UserNeighbourhood) _then;

/// Create a copy of UserNeighbourhood
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? neighbourhoodId = null,Object? firstVisitedAt = null,}) {
  return _then(_UserNeighbourhood(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,neighbourhoodId: null == neighbourhoodId ? _self.neighbourhoodId : neighbourhoodId // ignore: cast_nullable_to_non_nullable
as String,firstVisitedAt: null == firstVisitedAt ? _self.firstVisitedAt : firstVisitedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
