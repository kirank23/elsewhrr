// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'neighbourhoods.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Neighbourhood {

 String get id; String get cityId; String get name; List<List<double>> get polygon;
/// Create a copy of Neighbourhood
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NeighbourhoodCopyWith<Neighbourhood> get copyWith => _$NeighbourhoodCopyWithImpl<Neighbourhood>(this as Neighbourhood, _$identity);

  /// Serializes this Neighbourhood to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Neighbourhood;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Neighbourhood&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.polygon, _this.polygon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Neighbourhood;
  return Object.hash(runtimeType,_this.id,_this.cityId,_this.name,const DeepCollectionEquality().hash(_this.polygon));
}

@override
String toString() {
  final _this = this as Neighbourhood;
  return 'Neighbourhood(id: ${_this.id}, cityId: ${_this.cityId}, name: ${_this.name}, polygon: ${_this.polygon})';
}


}

/// @nodoc
abstract mixin class $NeighbourhoodCopyWith<$Res>  {
  factory $NeighbourhoodCopyWith(Neighbourhood value, $Res Function(Neighbourhood) _then) = _$NeighbourhoodCopyWithImpl;
@useResult
$Res call({
 String id, String cityId, String name, List<List<double>> polygon
});




}
/// @nodoc
class _$NeighbourhoodCopyWithImpl<$Res>
    implements $NeighbourhoodCopyWith<$Res> {
  _$NeighbourhoodCopyWithImpl(this._self, this._then);

  final Neighbourhood _self;
  final $Res Function(Neighbourhood) _then;

/// Create a copy of Neighbourhood
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? cityId = null,Object? name = null,Object? polygon = null,}) {
  return _then(Neighbourhood(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,polygon: null == polygon ? _self.polygon : polygon // ignore: cast_nullable_to_non_nullable
as List<List<double>>,
  ));
}

}


/// Adds pattern-matching-related methods to [Neighbourhood].
extension NeighbourhoodPatterns on Neighbourhood {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Neighbourhood value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Neighbourhood() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Neighbourhood value)  $default,){
final _that = this;
switch (_that) {
case _Neighbourhood():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Neighbourhood value)?  $default,){
final _that = this;
switch (_that) {
case _Neighbourhood() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String cityId,  String name,  List<List<double>> polygon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Neighbourhood() when $default != null:
return $default(_that.id,_that.cityId,_that.name,_that.polygon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String cityId,  String name,  List<List<double>> polygon)  $default,) {final _that = this;
switch (_that) {
case _Neighbourhood():
return $default(_that.id,_that.cityId,_that.name,_that.polygon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String cityId,  String name,  List<List<double>> polygon)?  $default,) {final _that = this;
switch (_that) {
case _Neighbourhood() when $default != null:
return $default(_that.id,_that.cityId,_that.name,_that.polygon);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Neighbourhood extends Neighbourhood {
  const _Neighbourhood({required this.id, required this.cityId, required this.name, required  List<List<double>> polygon}): _polygon = polygon,super._();
  factory _Neighbourhood.fromJson(Map<String, dynamic> json) => _$NeighbourhoodFromJson(json);

@override final  String id;
@override final  String cityId;
@override final  String name;
 final  List<List<double>> _polygon;
@override List<List<double>> get polygon {
  if (_polygon is EqualUnmodifiableListView) return _polygon;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_polygon);
}


/// Create a copy of Neighbourhood
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NeighbourhoodCopyWith<_Neighbourhood> get copyWith => __$NeighbourhoodCopyWithImpl<_Neighbourhood>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NeighbourhoodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Neighbourhood&&(identical(other.id, id) || other.id == id)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.polygon, _polygon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,cityId,name,const DeepCollectionEquality().hash(_polygon));
}

@override
String toString() {
    return 'Neighbourhood(id: $id, cityId: $cityId, name: $name, polygon: $polygon)';
}


}

/// @nodoc
abstract mixin class _$NeighbourhoodCopyWith<$Res> implements $NeighbourhoodCopyWith<$Res> {
  factory _$NeighbourhoodCopyWith(_Neighbourhood value, $Res Function(_Neighbourhood) _then) = __$NeighbourhoodCopyWithImpl;
@override @useResult
$Res call({
 String id, String cityId, String name, List<List<double>> polygon
});




}
/// @nodoc
class __$NeighbourhoodCopyWithImpl<$Res>
    implements _$NeighbourhoodCopyWith<$Res> {
  __$NeighbourhoodCopyWithImpl(this._self, this._then);

  final _Neighbourhood _self;
  final $Res Function(_Neighbourhood) _then;

/// Create a copy of Neighbourhood
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? cityId = null,Object? name = null,Object? polygon = null,}) {
  return _then(_Neighbourhood(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,polygon: null == polygon ? _self._polygon : polygon // ignore: cast_nullable_to_non_nullable
as List<List<double>>,
  ));
}


}

// dart format on
