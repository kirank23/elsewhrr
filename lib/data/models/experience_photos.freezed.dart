// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'experience_photos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExperiencePhoto {

 String get id; String get experienceId; String get url; int get sortOrder; String? get alt;
/// Create a copy of ExperiencePhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExperiencePhotoCopyWith<ExperiencePhoto> get copyWith => _$ExperiencePhotoCopyWithImpl<ExperiencePhoto>(this as ExperiencePhoto, _$identity);

  /// Serializes this ExperiencePhoto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExperiencePhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExperiencePhoto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.alt, _this.alt) || other.alt == _this.alt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExperiencePhoto;
  return Object.hash(runtimeType,_this.id,_this.experienceId,_this.url,_this.sortOrder,_this.alt);
}

@override
String toString() {
  final _this = this as ExperiencePhoto;
  return 'ExperiencePhoto(id: ${_this.id}, experienceId: ${_this.experienceId}, url: ${_this.url}, sortOrder: ${_this.sortOrder}, alt: ${_this.alt})';
}


}

/// @nodoc
abstract mixin class $ExperiencePhotoCopyWith<$Res>  {
  factory $ExperiencePhotoCopyWith(ExperiencePhoto value, $Res Function(ExperiencePhoto) _then) = _$ExperiencePhotoCopyWithImpl;
@useResult
$Res call({
 String id, String experienceId, String url, int sortOrder, String? alt
});




}
/// @nodoc
class _$ExperiencePhotoCopyWithImpl<$Res>
    implements $ExperiencePhotoCopyWith<$Res> {
  _$ExperiencePhotoCopyWithImpl(this._self, this._then);

  final ExperiencePhoto _self;
  final $Res Function(ExperiencePhoto) _then;

/// Create a copy of ExperiencePhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? experienceId = null,Object? url = null,Object? sortOrder = null,Object? alt = freezed,}) {
  return _then(ExperiencePhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,alt: freezed == alt ? _self.alt : alt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExperiencePhoto].
extension ExperiencePhotoPatterns on ExperiencePhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExperiencePhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExperiencePhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExperiencePhoto value)  $default,){
final _that = this;
switch (_that) {
case _ExperiencePhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExperiencePhoto value)?  $default,){
final _that = this;
switch (_that) {
case _ExperiencePhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String experienceId,  String url,  int sortOrder,  String? alt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExperiencePhoto() when $default != null:
return $default(_that.id,_that.experienceId,_that.url,_that.sortOrder,_that.alt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String experienceId,  String url,  int sortOrder,  String? alt)  $default,) {final _that = this;
switch (_that) {
case _ExperiencePhoto():
return $default(_that.id,_that.experienceId,_that.url,_that.sortOrder,_that.alt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String experienceId,  String url,  int sortOrder,  String? alt)?  $default,) {final _that = this;
switch (_that) {
case _ExperiencePhoto() when $default != null:
return $default(_that.id,_that.experienceId,_that.url,_that.sortOrder,_that.alt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ExperiencePhoto extends ExperiencePhoto {
  const _ExperiencePhoto({required this.id, required this.experienceId, required this.url, this.sortOrder = 0, this.alt}): super._();
  factory _ExperiencePhoto.fromJson(Map<String, dynamic> json) => _$ExperiencePhotoFromJson(json);

@override final  String id;
@override final  String experienceId;
@override final  String url;
@override@JsonKey() final  int sortOrder;
@override final  String? alt;

/// Create a copy of ExperiencePhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExperiencePhotoCopyWith<_ExperiencePhoto> get copyWith => __$ExperiencePhotoCopyWithImpl<_ExperiencePhoto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExperiencePhotoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExperiencePhoto&&(identical(other.id, id) || other.id == id)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.url, url) || other.url == url)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.alt, alt) || other.alt == alt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,experienceId,url,sortOrder,alt);
}

@override
String toString() {
    return 'ExperiencePhoto(id: $id, experienceId: $experienceId, url: $url, sortOrder: $sortOrder, alt: $alt)';
}


}

/// @nodoc
abstract mixin class _$ExperiencePhotoCopyWith<$Res> implements $ExperiencePhotoCopyWith<$Res> {
  factory _$ExperiencePhotoCopyWith(_ExperiencePhoto value, $Res Function(_ExperiencePhoto) _then) = __$ExperiencePhotoCopyWithImpl;
@override @useResult
$Res call({
 String id, String experienceId, String url, int sortOrder, String? alt
});




}
/// @nodoc
class __$ExperiencePhotoCopyWithImpl<$Res>
    implements _$ExperiencePhotoCopyWith<$Res> {
  __$ExperiencePhotoCopyWithImpl(this._self, this._then);

  final _ExperiencePhoto _self;
  final $Res Function(_ExperiencePhoto) _then;

/// Create a copy of ExperiencePhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? experienceId = null,Object? url = null,Object? sortOrder = null,Object? alt = freezed,}) {
  return _then(_ExperiencePhoto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,alt: freezed == alt ? _self.alt : alt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
