// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'squads.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Squad {

 String get id; String get name; String get ownerId; String? get emoji; DateTime get createdAt;
/// Create a copy of Squad
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SquadCopyWith<Squad> get copyWith => _$SquadCopyWithImpl<Squad>(this as Squad, _$identity);

  /// Serializes this Squad to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Squad;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Squad&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Squad;
  return Object.hash(runtimeType,_this.id,_this.name,_this.ownerId,_this.emoji,_this.createdAt);
}

@override
String toString() {
  final _this = this as Squad;
  return 'Squad(id: ${_this.id}, name: ${_this.name}, ownerId: ${_this.ownerId}, emoji: ${_this.emoji}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $SquadCopyWith<$Res>  {
  factory $SquadCopyWith(Squad value, $Res Function(Squad) _then) = _$SquadCopyWithImpl;
@useResult
$Res call({
 String id, String name, String ownerId, String? emoji, DateTime createdAt
});




}
/// @nodoc
class _$SquadCopyWithImpl<$Res>
    implements $SquadCopyWith<$Res> {
  _$SquadCopyWithImpl(this._self, this._then);

  final Squad _self;
  final $Res Function(Squad) _then;

/// Create a copy of Squad
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ownerId = null,Object? emoji = freezed,Object? createdAt = null,}) {
  return _then(Squad(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Squad].
extension SquadPatterns on Squad {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Squad value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Squad() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Squad value)  $default,){
final _that = this;
switch (_that) {
case _Squad():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Squad value)?  $default,){
final _that = this;
switch (_that) {
case _Squad() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String ownerId,  String? emoji,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Squad() when $default != null:
return $default(_that.id,_that.name,_that.ownerId,_that.emoji,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String ownerId,  String? emoji,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Squad():
return $default(_that.id,_that.name,_that.ownerId,_that.emoji,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String ownerId,  String? emoji,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Squad() when $default != null:
return $default(_that.id,_that.name,_that.ownerId,_that.emoji,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Squad extends Squad {
  const _Squad({required this.id, required this.name, required this.ownerId, this.emoji, required this.createdAt}): super._();
  factory _Squad.fromJson(Map<String, dynamic> json) => _$SquadFromJson(json);

@override final  String id;
@override final  String name;
@override final  String ownerId;
@override final  String? emoji;
@override final  DateTime createdAt;

/// Create a copy of Squad
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SquadCopyWith<_Squad> get copyWith => __$SquadCopyWithImpl<_Squad>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SquadToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Squad&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,ownerId,emoji,createdAt);
}

@override
String toString() {
    return 'Squad(id: $id, name: $name, ownerId: $ownerId, emoji: $emoji, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$SquadCopyWith<$Res> implements $SquadCopyWith<$Res> {
  factory _$SquadCopyWith(_Squad value, $Res Function(_Squad) _then) = __$SquadCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String ownerId, String? emoji, DateTime createdAt
});




}
/// @nodoc
class __$SquadCopyWithImpl<$Res>
    implements _$SquadCopyWith<$Res> {
  __$SquadCopyWithImpl(this._self, this._then);

  final _Squad _self;
  final $Res Function(_Squad) _then;

/// Create a copy of Squad
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ownerId = null,Object? emoji = freezed,Object? createdAt = null,}) {
  return _then(_Squad(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
