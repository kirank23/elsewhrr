// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'badges.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppBadge {

 String get id; String get slug; String get name; BadgeCategory get category; BadgeTier get tier; String? get cityId; String get description; bool get isHidden; DateTime? get availableFrom; DateTime? get availableTo;
/// Create a copy of AppBadge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppBadgeCopyWith<AppBadge> get copyWith => _$AppBadgeCopyWithImpl<AppBadge>(this as AppBadge, _$identity);

  /// Serializes this AppBadge to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppBadge;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppBadge&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.isHidden, _this.isHidden) || other.isHidden == _this.isHidden)&&(identical(other.availableFrom, _this.availableFrom) || other.availableFrom == _this.availableFrom)&&(identical(other.availableTo, _this.availableTo) || other.availableTo == _this.availableTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppBadge;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.name,_this.category,_this.tier,_this.cityId,_this.description,_this.isHidden,_this.availableFrom,_this.availableTo);
}

@override
String toString() {
  final _this = this as AppBadge;
  return 'AppBadge(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, category: ${_this.category}, tier: ${_this.tier}, cityId: ${_this.cityId}, description: ${_this.description}, isHidden: ${_this.isHidden}, availableFrom: ${_this.availableFrom}, availableTo: ${_this.availableTo})';
}


}

/// @nodoc
abstract mixin class $AppBadgeCopyWith<$Res>  {
  factory $AppBadgeCopyWith(AppBadge value, $Res Function(AppBadge) _then) = _$AppBadgeCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, BadgeCategory category, BadgeTier tier, String? cityId, String description, bool isHidden, DateTime? availableFrom, DateTime? availableTo
});




}
/// @nodoc
class _$AppBadgeCopyWithImpl<$Res>
    implements $AppBadgeCopyWith<$Res> {
  _$AppBadgeCopyWithImpl(this._self, this._then);

  final AppBadge _self;
  final $Res Function(AppBadge) _then;

/// Create a copy of AppBadge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = null,Object? tier = null,Object? cityId = freezed,Object? description = null,Object? isHidden = null,Object? availableFrom = freezed,Object? availableTo = freezed,}) {
  return _then(AppBadge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as BadgeCategory,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as BadgeTier,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isHidden: null == isHidden ? _self.isHidden : isHidden // ignore: cast_nullable_to_non_nullable
as bool,availableFrom: freezed == availableFrom ? _self.availableFrom : availableFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,availableTo: freezed == availableTo ? _self.availableTo : availableTo // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppBadge].
extension AppBadgePatterns on AppBadge {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppBadge value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppBadge() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppBadge value)  $default,){
final _that = this;
switch (_that) {
case _AppBadge():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppBadge value)?  $default,){
final _that = this;
switch (_that) {
case _AppBadge() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  BadgeCategory category,  BadgeTier tier,  String? cityId,  String description,  bool isHidden,  DateTime? availableFrom,  DateTime? availableTo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppBadge() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.tier,_that.cityId,_that.description,_that.isHidden,_that.availableFrom,_that.availableTo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  BadgeCategory category,  BadgeTier tier,  String? cityId,  String description,  bool isHidden,  DateTime? availableFrom,  DateTime? availableTo)  $default,) {final _that = this;
switch (_that) {
case _AppBadge():
return $default(_that.id,_that.slug,_that.name,_that.category,_that.tier,_that.cityId,_that.description,_that.isHidden,_that.availableFrom,_that.availableTo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  BadgeCategory category,  BadgeTier tier,  String? cityId,  String description,  bool isHidden,  DateTime? availableFrom,  DateTime? availableTo)?  $default,) {final _that = this;
switch (_that) {
case _AppBadge() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.tier,_that.cityId,_that.description,_that.isHidden,_that.availableFrom,_that.availableTo);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _AppBadge extends AppBadge {
  const _AppBadge({required this.id, required this.slug, required this.name, required this.category, required this.tier, this.cityId, required this.description, this.isHidden = false, this.availableFrom, this.availableTo}): super._();
  factory _AppBadge.fromJson(Map<String, dynamic> json) => _$AppBadgeFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  BadgeCategory category;
@override final  BadgeTier tier;
@override final  String? cityId;
@override final  String description;
@override@JsonKey() final  bool isHidden;
@override final  DateTime? availableFrom;
@override final  DateTime? availableTo;

/// Create a copy of AppBadge
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppBadgeCopyWith<_AppBadge> get copyWith => __$AppBadgeCopyWithImpl<_AppBadge>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppBadgeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppBadge&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.description, description) || other.description == description)&&(identical(other.isHidden, isHidden) || other.isHidden == isHidden)&&(identical(other.availableFrom, availableFrom) || other.availableFrom == availableFrom)&&(identical(other.availableTo, availableTo) || other.availableTo == availableTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,name,category,tier,cityId,description,isHidden,availableFrom,availableTo);
}

@override
String toString() {
    return 'AppBadge(id: $id, slug: $slug, name: $name, category: $category, tier: $tier, cityId: $cityId, description: $description, isHidden: $isHidden, availableFrom: $availableFrom, availableTo: $availableTo)';
}


}

/// @nodoc
abstract mixin class _$AppBadgeCopyWith<$Res> implements $AppBadgeCopyWith<$Res> {
  factory _$AppBadgeCopyWith(_AppBadge value, $Res Function(_AppBadge) _then) = __$AppBadgeCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, BadgeCategory category, BadgeTier tier, String? cityId, String description, bool isHidden, DateTime? availableFrom, DateTime? availableTo
});




}
/// @nodoc
class __$AppBadgeCopyWithImpl<$Res>
    implements _$AppBadgeCopyWith<$Res> {
  __$AppBadgeCopyWithImpl(this._self, this._then);

  final _AppBadge _self;
  final $Res Function(_AppBadge) _then;

/// Create a copy of AppBadge
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = null,Object? tier = null,Object? cityId = freezed,Object? description = null,Object? isHidden = null,Object? availableFrom = freezed,Object? availableTo = freezed,}) {
  return _then(_AppBadge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as BadgeCategory,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as BadgeTier,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isHidden: null == isHidden ? _self.isHidden : isHidden // ignore: cast_nullable_to_non_nullable
as bool,availableFrom: freezed == availableFrom ? _self.availableFrom : availableFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,availableTo: freezed == availableTo ? _self.availableTo : availableTo // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
