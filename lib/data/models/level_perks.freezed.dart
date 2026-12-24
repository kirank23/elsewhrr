// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_perks.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LevelPerk {

 String get id; int get levelId; String get title; String get description;
/// Create a copy of LevelPerk
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelPerkCopyWith<LevelPerk> get copyWith => _$LevelPerkCopyWithImpl<LevelPerk>(this as LevelPerk, _$identity);

  /// Serializes this LevelPerk to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelPerk;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelPerk&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.levelId, _this.levelId) || other.levelId == _this.levelId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelPerk;
  return Object.hash(runtimeType,_this.id,_this.levelId,_this.title,_this.description);
}

@override
String toString() {
  final _this = this as LevelPerk;
  return 'LevelPerk(id: ${_this.id}, levelId: ${_this.levelId}, title: ${_this.title}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $LevelPerkCopyWith<$Res>  {
  factory $LevelPerkCopyWith(LevelPerk value, $Res Function(LevelPerk) _then) = _$LevelPerkCopyWithImpl;
@useResult
$Res call({
 String id, int levelId, String title, String description
});




}
/// @nodoc
class _$LevelPerkCopyWithImpl<$Res>
    implements $LevelPerkCopyWith<$Res> {
  _$LevelPerkCopyWithImpl(this._self, this._then);

  final LevelPerk _self;
  final $Res Function(LevelPerk) _then;

/// Create a copy of LevelPerk
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? levelId = null,Object? title = null,Object? description = null,}) {
  return _then(LevelPerk(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelPerk].
extension LevelPerkPatterns on LevelPerk {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelPerk value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelPerk() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelPerk value)  $default,){
final _that = this;
switch (_that) {
case _LevelPerk():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelPerk value)?  $default,){
final _that = this;
switch (_that) {
case _LevelPerk() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int levelId,  String title,  String description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelPerk() when $default != null:
return $default(_that.id,_that.levelId,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int levelId,  String title,  String description)  $default,) {final _that = this;
switch (_that) {
case _LevelPerk():
return $default(_that.id,_that.levelId,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int levelId,  String title,  String description)?  $default,) {final _that = this;
switch (_that) {
case _LevelPerk() when $default != null:
return $default(_that.id,_that.levelId,_that.title,_that.description);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _LevelPerk extends LevelPerk {
  const _LevelPerk({required this.id, required this.levelId, required this.title, required this.description}): super._();
  factory _LevelPerk.fromJson(Map<String, dynamic> json) => _$LevelPerkFromJson(json);

@override final  String id;
@override final  int levelId;
@override final  String title;
@override final  String description;

/// Create a copy of LevelPerk
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelPerkCopyWith<_LevelPerk> get copyWith => __$LevelPerkCopyWithImpl<_LevelPerk>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelPerkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelPerk&&(identical(other.id, id) || other.id == id)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,levelId,title,description);
}

@override
String toString() {
    return 'LevelPerk(id: $id, levelId: $levelId, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class _$LevelPerkCopyWith<$Res> implements $LevelPerkCopyWith<$Res> {
  factory _$LevelPerkCopyWith(_LevelPerk value, $Res Function(_LevelPerk) _then) = __$LevelPerkCopyWithImpl;
@override @useResult
$Res call({
 String id, int levelId, String title, String description
});




}
/// @nodoc
class __$LevelPerkCopyWithImpl<$Res>
    implements _$LevelPerkCopyWith<$Res> {
  __$LevelPerkCopyWithImpl(this._self, this._then);

  final _LevelPerk _self;
  final $Res Function(_LevelPerk) _then;

/// Create a copy of LevelPerk
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? levelId = null,Object? title = null,Object? description = null,}) {
  return _then(_LevelPerk(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
