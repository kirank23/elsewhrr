// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'great_guest_awards.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GreatGuestAward {

 String get id; String get bookingGuestId; String get hostId; DateTime get createdAt;
/// Create a copy of GreatGuestAward
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GreatGuestAwardCopyWith<GreatGuestAward> get copyWith => _$GreatGuestAwardCopyWithImpl<GreatGuestAward>(this as GreatGuestAward, _$identity);

  /// Serializes this GreatGuestAward to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GreatGuestAward;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GreatGuestAward&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingGuestId, _this.bookingGuestId) || other.bookingGuestId == _this.bookingGuestId)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GreatGuestAward;
  return Object.hash(runtimeType,_this.id,_this.bookingGuestId,_this.hostId,_this.createdAt);
}

@override
String toString() {
  final _this = this as GreatGuestAward;
  return 'GreatGuestAward(id: ${_this.id}, bookingGuestId: ${_this.bookingGuestId}, hostId: ${_this.hostId}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $GreatGuestAwardCopyWith<$Res>  {
  factory $GreatGuestAwardCopyWith(GreatGuestAward value, $Res Function(GreatGuestAward) _then) = _$GreatGuestAwardCopyWithImpl;
@useResult
$Res call({
 String id, String bookingGuestId, String hostId, DateTime createdAt
});




}
/// @nodoc
class _$GreatGuestAwardCopyWithImpl<$Res>
    implements $GreatGuestAwardCopyWith<$Res> {
  _$GreatGuestAwardCopyWithImpl(this._self, this._then);

  final GreatGuestAward _self;
  final $Res Function(GreatGuestAward) _then;

/// Create a copy of GreatGuestAward
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingGuestId = null,Object? hostId = null,Object? createdAt = null,}) {
  return _then(GreatGuestAward(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingGuestId: null == bookingGuestId ? _self.bookingGuestId : bookingGuestId // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [GreatGuestAward].
extension GreatGuestAwardPatterns on GreatGuestAward {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GreatGuestAward value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GreatGuestAward() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GreatGuestAward value)  $default,){
final _that = this;
switch (_that) {
case _GreatGuestAward():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GreatGuestAward value)?  $default,){
final _that = this;
switch (_that) {
case _GreatGuestAward() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingGuestId,  String hostId,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GreatGuestAward() when $default != null:
return $default(_that.id,_that.bookingGuestId,_that.hostId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingGuestId,  String hostId,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _GreatGuestAward():
return $default(_that.id,_that.bookingGuestId,_that.hostId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingGuestId,  String hostId,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _GreatGuestAward() when $default != null:
return $default(_that.id,_that.bookingGuestId,_that.hostId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _GreatGuestAward extends GreatGuestAward {
  const _GreatGuestAward({required this.id, required this.bookingGuestId, required this.hostId, required this.createdAt}): super._();
  factory _GreatGuestAward.fromJson(Map<String, dynamic> json) => _$GreatGuestAwardFromJson(json);

@override final  String id;
@override final  String bookingGuestId;
@override final  String hostId;
@override final  DateTime createdAt;

/// Create a copy of GreatGuestAward
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GreatGuestAwardCopyWith<_GreatGuestAward> get copyWith => __$GreatGuestAwardCopyWithImpl<_GreatGuestAward>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GreatGuestAwardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GreatGuestAward&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingGuestId, bookingGuestId) || other.bookingGuestId == bookingGuestId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingGuestId,hostId,createdAt);
}

@override
String toString() {
    return 'GreatGuestAward(id: $id, bookingGuestId: $bookingGuestId, hostId: $hostId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$GreatGuestAwardCopyWith<$Res> implements $GreatGuestAwardCopyWith<$Res> {
  factory _$GreatGuestAwardCopyWith(_GreatGuestAward value, $Res Function(_GreatGuestAward) _then) = __$GreatGuestAwardCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingGuestId, String hostId, DateTime createdAt
});




}
/// @nodoc
class __$GreatGuestAwardCopyWithImpl<$Res>
    implements _$GreatGuestAwardCopyWith<$Res> {
  __$GreatGuestAwardCopyWithImpl(this._self, this._then);

  final _GreatGuestAward _self;
  final $Res Function(_GreatGuestAward) _then;

/// Create a copy of GreatGuestAward
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingGuestId = null,Object? hostId = null,Object? createdAt = null,}) {
  return _then(_GreatGuestAward(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingGuestId: null == bookingGuestId ? _self.bookingGuestId : bookingGuestId // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
