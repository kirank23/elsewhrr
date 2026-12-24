// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'experience_versions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExperienceVersion {

 String get id; String get experienceId; int get version; Map<String, dynamic> get snapshot; String get changeKind; DateTime get createdAt;
/// Create a copy of ExperienceVersion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExperienceVersionCopyWith<ExperienceVersion> get copyWith => _$ExperienceVersionCopyWithImpl<ExperienceVersion>(this as ExperienceVersion, _$identity);

  /// Serializes this ExperienceVersion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExperienceVersion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExperienceVersion&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.snapshot, _this.snapshot)&&(identical(other.changeKind, _this.changeKind) || other.changeKind == _this.changeKind)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExperienceVersion;
  return Object.hash(runtimeType,_this.id,_this.experienceId,_this.version,const DeepCollectionEquality().hash(_this.snapshot),_this.changeKind,_this.createdAt);
}

@override
String toString() {
  final _this = this as ExperienceVersion;
  return 'ExperienceVersion(id: ${_this.id}, experienceId: ${_this.experienceId}, version: ${_this.version}, snapshot: ${_this.snapshot}, changeKind: ${_this.changeKind}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ExperienceVersionCopyWith<$Res>  {
  factory $ExperienceVersionCopyWith(ExperienceVersion value, $Res Function(ExperienceVersion) _then) = _$ExperienceVersionCopyWithImpl;
@useResult
$Res call({
 String id, String experienceId, int version, Map<String, dynamic> snapshot, String changeKind, DateTime createdAt
});




}
/// @nodoc
class _$ExperienceVersionCopyWithImpl<$Res>
    implements $ExperienceVersionCopyWith<$Res> {
  _$ExperienceVersionCopyWithImpl(this._self, this._then);

  final ExperienceVersion _self;
  final $Res Function(ExperienceVersion) _then;

/// Create a copy of ExperienceVersion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? experienceId = null,Object? version = null,Object? snapshot = null,Object? changeKind = null,Object? createdAt = null,}) {
  return _then(ExperienceVersion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,changeKind: null == changeKind ? _self.changeKind : changeKind // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ExperienceVersion].
extension ExperienceVersionPatterns on ExperienceVersion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExperienceVersion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExperienceVersion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExperienceVersion value)  $default,){
final _that = this;
switch (_that) {
case _ExperienceVersion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExperienceVersion value)?  $default,){
final _that = this;
switch (_that) {
case _ExperienceVersion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String experienceId,  int version,  Map<String, dynamic> snapshot,  String changeKind,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExperienceVersion() when $default != null:
return $default(_that.id,_that.experienceId,_that.version,_that.snapshot,_that.changeKind,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String experienceId,  int version,  Map<String, dynamic> snapshot,  String changeKind,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ExperienceVersion():
return $default(_that.id,_that.experienceId,_that.version,_that.snapshot,_that.changeKind,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String experienceId,  int version,  Map<String, dynamic> snapshot,  String changeKind,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ExperienceVersion() when $default != null:
return $default(_that.id,_that.experienceId,_that.version,_that.snapshot,_that.changeKind,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ExperienceVersion extends ExperienceVersion {
  const _ExperienceVersion({required this.id, required this.experienceId, required this.version, required  Map<String, dynamic> snapshot, required this.changeKind, required this.createdAt}): _snapshot = snapshot,super._();
  factory _ExperienceVersion.fromJson(Map<String, dynamic> json) => _$ExperienceVersionFromJson(json);

@override final  String id;
@override final  String experienceId;
@override final  int version;
 final  Map<String, dynamic> _snapshot;
@override Map<String, dynamic> get snapshot {
  if (_snapshot is EqualUnmodifiableMapView) return _snapshot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_snapshot);
}

@override final  String changeKind;
@override final  DateTime createdAt;

/// Create a copy of ExperienceVersion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExperienceVersionCopyWith<_ExperienceVersion> get copyWith => __$ExperienceVersionCopyWithImpl<_ExperienceVersion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExperienceVersionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExperienceVersion&&(identical(other.id, id) || other.id == id)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.snapshot, _snapshot)&&(identical(other.changeKind, changeKind) || other.changeKind == changeKind)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,experienceId,version,const DeepCollectionEquality().hash(_snapshot),changeKind,createdAt);
}

@override
String toString() {
    return 'ExperienceVersion(id: $id, experienceId: $experienceId, version: $version, snapshot: $snapshot, changeKind: $changeKind, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ExperienceVersionCopyWith<$Res> implements $ExperienceVersionCopyWith<$Res> {
  factory _$ExperienceVersionCopyWith(_ExperienceVersion value, $Res Function(_ExperienceVersion) _then) = __$ExperienceVersionCopyWithImpl;
@override @useResult
$Res call({
 String id, String experienceId, int version, Map<String, dynamic> snapshot, String changeKind, DateTime createdAt
});




}
/// @nodoc
class __$ExperienceVersionCopyWithImpl<$Res>
    implements _$ExperienceVersionCopyWith<$Res> {
  __$ExperienceVersionCopyWithImpl(this._self, this._then);

  final _ExperienceVersion _self;
  final $Res Function(_ExperienceVersion) _then;

/// Create a copy of ExperienceVersion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? experienceId = null,Object? version = null,Object? snapshot = null,Object? changeKind = null,Object? createdAt = null,}) {
  return _then(_ExperienceVersion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,snapshot: null == snapshot ? _self._snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,changeKind: null == changeKind ? _self.changeKind : changeKind // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
