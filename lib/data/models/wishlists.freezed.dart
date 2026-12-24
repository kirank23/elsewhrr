// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wishlists.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Wishlist {

 String get userId; String get experienceId; DateTime get createdAt;
/// Create a copy of Wishlist
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WishlistCopyWith<Wishlist> get copyWith => _$WishlistCopyWithImpl<Wishlist>(this as Wishlist, _$identity);

  /// Serializes this Wishlist to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Wishlist;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Wishlist&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Wishlist;
  return Object.hash(runtimeType,_this.userId,_this.experienceId,_this.createdAt);
}

@override
String toString() {
  final _this = this as Wishlist;
  return 'Wishlist(userId: ${_this.userId}, experienceId: ${_this.experienceId}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $WishlistCopyWith<$Res>  {
  factory $WishlistCopyWith(Wishlist value, $Res Function(Wishlist) _then) = _$WishlistCopyWithImpl;
@useResult
$Res call({
 String userId, String experienceId, DateTime createdAt
});




}
/// @nodoc
class _$WishlistCopyWithImpl<$Res>
    implements $WishlistCopyWith<$Res> {
  _$WishlistCopyWithImpl(this._self, this._then);

  final Wishlist _self;
  final $Res Function(Wishlist) _then;

/// Create a copy of Wishlist
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? experienceId = null,Object? createdAt = null,}) {
  return _then(Wishlist(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Wishlist].
extension WishlistPatterns on Wishlist {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Wishlist value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Wishlist() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Wishlist value)  $default,){
final _that = this;
switch (_that) {
case _Wishlist():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Wishlist value)?  $default,){
final _that = this;
switch (_that) {
case _Wishlist() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String experienceId,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Wishlist() when $default != null:
return $default(_that.userId,_that.experienceId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String experienceId,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Wishlist():
return $default(_that.userId,_that.experienceId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String experienceId,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Wishlist() when $default != null:
return $default(_that.userId,_that.experienceId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Wishlist extends Wishlist {
  const _Wishlist({required this.userId, required this.experienceId, required this.createdAt}): super._();
  factory _Wishlist.fromJson(Map<String, dynamic> json) => _$WishlistFromJson(json);

@override final  String userId;
@override final  String experienceId;
@override final  DateTime createdAt;

/// Create a copy of Wishlist
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WishlistCopyWith<_Wishlist> get copyWith => __$WishlistCopyWithImpl<_Wishlist>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WishlistToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Wishlist&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,experienceId,createdAt);
}

@override
String toString() {
    return 'Wishlist(userId: $userId, experienceId: $experienceId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$WishlistCopyWith<$Res> implements $WishlistCopyWith<$Res> {
  factory _$WishlistCopyWith(_Wishlist value, $Res Function(_Wishlist) _then) = __$WishlistCopyWithImpl;
@override @useResult
$Res call({
 String userId, String experienceId, DateTime createdAt
});




}
/// @nodoc
class __$WishlistCopyWithImpl<$Res>
    implements _$WishlistCopyWith<$Res> {
  __$WishlistCopyWithImpl(this._self, this._then);

  final _Wishlist _self;
  final $Res Function(_Wishlist) _then;

/// Create a copy of Wishlist
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? experienceId = null,Object? createdAt = null,}) {
  return _then(_Wishlist(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
