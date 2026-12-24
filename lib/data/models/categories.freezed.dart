// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'categories.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExperienceCategory {

 String get id; String get name; String get icon; int get minPricePaise; int get sortOrder;
/// Create a copy of ExperienceCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExperienceCategoryCopyWith<ExperienceCategory> get copyWith => _$ExperienceCategoryCopyWithImpl<ExperienceCategory>(this as ExperienceCategory, _$identity);

  /// Serializes this ExperienceCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExperienceCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExperienceCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.minPricePaise, _this.minPricePaise) || other.minPricePaise == _this.minPricePaise)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExperienceCategory;
  return Object.hash(runtimeType,_this.id,_this.name,_this.icon,_this.minPricePaise,_this.sortOrder);
}

@override
String toString() {
  final _this = this as ExperienceCategory;
  return 'ExperienceCategory(id: ${_this.id}, name: ${_this.name}, icon: ${_this.icon}, minPricePaise: ${_this.minPricePaise}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $ExperienceCategoryCopyWith<$Res>  {
  factory $ExperienceCategoryCopyWith(ExperienceCategory value, $Res Function(ExperienceCategory) _then) = _$ExperienceCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String icon, int minPricePaise, int sortOrder
});




}
/// @nodoc
class _$ExperienceCategoryCopyWithImpl<$Res>
    implements $ExperienceCategoryCopyWith<$Res> {
  _$ExperienceCategoryCopyWithImpl(this._self, this._then);

  final ExperienceCategory _self;
  final $Res Function(ExperienceCategory) _then;

/// Create a copy of ExperienceCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? minPricePaise = null,Object? sortOrder = null,}) {
  return _then(ExperienceCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,minPricePaise: null == minPricePaise ? _self.minPricePaise : minPricePaise // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ExperienceCategory].
extension ExperienceCategoryPatterns on ExperienceCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExperienceCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExperienceCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExperienceCategory value)  $default,){
final _that = this;
switch (_that) {
case _ExperienceCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExperienceCategory value)?  $default,){
final _that = this;
switch (_that) {
case _ExperienceCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  int minPricePaise,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExperienceCategory() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.minPricePaise,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String icon,  int minPricePaise,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _ExperienceCategory():
return $default(_that.id,_that.name,_that.icon,_that.minPricePaise,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String icon,  int minPricePaise,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _ExperienceCategory() when $default != null:
return $default(_that.id,_that.name,_that.icon,_that.minPricePaise,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ExperienceCategory extends ExperienceCategory {
  const _ExperienceCategory({required this.id, required this.name, required this.icon, this.minPricePaise = 0, this.sortOrder = 0}): super._();
  factory _ExperienceCategory.fromJson(Map<String, dynamic> json) => _$ExperienceCategoryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String icon;
@override@JsonKey() final  int minPricePaise;
@override@JsonKey() final  int sortOrder;

/// Create a copy of ExperienceCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExperienceCategoryCopyWith<_ExperienceCategory> get copyWith => __$ExperienceCategoryCopyWithImpl<_ExperienceCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExperienceCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExperienceCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.minPricePaise, minPricePaise) || other.minPricePaise == minPricePaise)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,icon,minPricePaise,sortOrder);
}

@override
String toString() {
    return 'ExperienceCategory(id: $id, name: $name, icon: $icon, minPricePaise: $minPricePaise, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$ExperienceCategoryCopyWith<$Res> implements $ExperienceCategoryCopyWith<$Res> {
  factory _$ExperienceCategoryCopyWith(_ExperienceCategory value, $Res Function(_ExperienceCategory) _then) = __$ExperienceCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String icon, int minPricePaise, int sortOrder
});




}
/// @nodoc
class __$ExperienceCategoryCopyWithImpl<$Res>
    implements _$ExperienceCategoryCopyWith<$Res> {
  __$ExperienceCategoryCopyWithImpl(this._self, this._then);

  final _ExperienceCategory _self;
  final $Res Function(_ExperienceCategory) _then;

/// Create a copy of ExperienceCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? icon = null,Object? minPricePaise = null,Object? sortOrder = null,}) {
  return _then(_ExperienceCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,minPricePaise: null == minPricePaise ? _self.minPricePaise : minPricePaise // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
