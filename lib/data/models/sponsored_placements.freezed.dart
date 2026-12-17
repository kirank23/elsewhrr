// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sponsored_placements.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SponsoredPlacement {

 String get id; String get experienceId; String get cityId; List<String> get rails; String get label; DateTime get startsAt; DateTime get endsAt; int? get dailyCap; int? get pricePaise; bool get isActive; String? get createdBy; DateTime get createdAt;
/// Create a copy of SponsoredPlacement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SponsoredPlacementCopyWith<SponsoredPlacement> get copyWith => _$SponsoredPlacementCopyWithImpl<SponsoredPlacement>(this as SponsoredPlacement, _$identity);

  /// Serializes this SponsoredPlacement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SponsoredPlacement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SponsoredPlacement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&const DeepCollectionEquality().equals(other.rails, _this.rails)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.dailyCap, _this.dailyCap) || other.dailyCap == _this.dailyCap)&&(identical(other.pricePaise, _this.pricePaise) || other.pricePaise == _this.pricePaise)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SponsoredPlacement;
  return Object.hash(runtimeType,_this.id,_this.experienceId,_this.cityId,const DeepCollectionEquality().hash(_this.rails),_this.label,_this.startsAt,_this.endsAt,_this.dailyCap,_this.pricePaise,_this.isActive,_this.createdBy,_this.createdAt);
}

@override
String toString() {
  final _this = this as SponsoredPlacement;
  return 'SponsoredPlacement(id: ${_this.id}, experienceId: ${_this.experienceId}, cityId: ${_this.cityId}, rails: ${_this.rails}, label: ${_this.label}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, dailyCap: ${_this.dailyCap}, pricePaise: ${_this.pricePaise}, isActive: ${_this.isActive}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $SponsoredPlacementCopyWith<$Res>  {
  factory $SponsoredPlacementCopyWith(SponsoredPlacement value, $Res Function(SponsoredPlacement) _then) = _$SponsoredPlacementCopyWithImpl;
@useResult
$Res call({
 String id, String experienceId, String cityId, List<String> rails, String label, DateTime startsAt, DateTime endsAt, int? dailyCap, int? pricePaise, bool isActive, String? createdBy, DateTime createdAt
});




}
/// @nodoc
class _$SponsoredPlacementCopyWithImpl<$Res>
    implements $SponsoredPlacementCopyWith<$Res> {
  _$SponsoredPlacementCopyWithImpl(this._self, this._then);

  final SponsoredPlacement _self;
  final $Res Function(SponsoredPlacement) _then;

/// Create a copy of SponsoredPlacement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? experienceId = null,Object? cityId = null,Object? rails = null,Object? label = null,Object? startsAt = null,Object? endsAt = null,Object? dailyCap = freezed,Object? pricePaise = freezed,Object? isActive = null,Object? createdBy = freezed,Object? createdAt = null,}) {
  return _then(SponsoredPlacement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,rails: null == rails ? _self.rails : rails // ignore: cast_nullable_to_non_nullable
as List<String>,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,dailyCap: freezed == dailyCap ? _self.dailyCap : dailyCap // ignore: cast_nullable_to_non_nullable
as int?,pricePaise: freezed == pricePaise ? _self.pricePaise : pricePaise // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [SponsoredPlacement].
extension SponsoredPlacementPatterns on SponsoredPlacement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SponsoredPlacement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SponsoredPlacement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SponsoredPlacement value)  $default,){
final _that = this;
switch (_that) {
case _SponsoredPlacement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SponsoredPlacement value)?  $default,){
final _that = this;
switch (_that) {
case _SponsoredPlacement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String experienceId,  String cityId,  List<String> rails,  String label,  DateTime startsAt,  DateTime endsAt,  int? dailyCap,  int? pricePaise,  bool isActive,  String? createdBy,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SponsoredPlacement() when $default != null:
return $default(_that.id,_that.experienceId,_that.cityId,_that.rails,_that.label,_that.startsAt,_that.endsAt,_that.dailyCap,_that.pricePaise,_that.isActive,_that.createdBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String experienceId,  String cityId,  List<String> rails,  String label,  DateTime startsAt,  DateTime endsAt,  int? dailyCap,  int? pricePaise,  bool isActive,  String? createdBy,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _SponsoredPlacement():
return $default(_that.id,_that.experienceId,_that.cityId,_that.rails,_that.label,_that.startsAt,_that.endsAt,_that.dailyCap,_that.pricePaise,_that.isActive,_that.createdBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String experienceId,  String cityId,  List<String> rails,  String label,  DateTime startsAt,  DateTime endsAt,  int? dailyCap,  int? pricePaise,  bool isActive,  String? createdBy,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _SponsoredPlacement() when $default != null:
return $default(_that.id,_that.experienceId,_that.cityId,_that.rails,_that.label,_that.startsAt,_that.endsAt,_that.dailyCap,_that.pricePaise,_that.isActive,_that.createdBy,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _SponsoredPlacement extends SponsoredPlacement {
  const _SponsoredPlacement({required this.id, required this.experienceId, required this.cityId,  List<String> rails = const <String>[], this.label = 'Sponsored', required this.startsAt, required this.endsAt, this.dailyCap, this.pricePaise, this.isActive = true, this.createdBy, required this.createdAt}): _rails = rails,super._();
  factory _SponsoredPlacement.fromJson(Map<String, dynamic> json) => _$SponsoredPlacementFromJson(json);

@override final  String id;
@override final  String experienceId;
@override final  String cityId;
 final  List<String> _rails;
@override@JsonKey() List<String> get rails {
  if (_rails is EqualUnmodifiableListView) return _rails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rails);
}

@override@JsonKey() final  String label;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  int? dailyCap;
@override final  int? pricePaise;
@override@JsonKey() final  bool isActive;
@override final  String? createdBy;
@override final  DateTime createdAt;

/// Create a copy of SponsoredPlacement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SponsoredPlacementCopyWith<_SponsoredPlacement> get copyWith => __$SponsoredPlacementCopyWithImpl<_SponsoredPlacement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SponsoredPlacementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SponsoredPlacement&&(identical(other.id, id) || other.id == id)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&const DeepCollectionEquality().equals(other.rails, _rails)&&(identical(other.label, label) || other.label == label)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.dailyCap, dailyCap) || other.dailyCap == dailyCap)&&(identical(other.pricePaise, pricePaise) || other.pricePaise == pricePaise)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,experienceId,cityId,const DeepCollectionEquality().hash(_rails),label,startsAt,endsAt,dailyCap,pricePaise,isActive,createdBy,createdAt);
}

@override
String toString() {
    return 'SponsoredPlacement(id: $id, experienceId: $experienceId, cityId: $cityId, rails: $rails, label: $label, startsAt: $startsAt, endsAt: $endsAt, dailyCap: $dailyCap, pricePaise: $pricePaise, isActive: $isActive, createdBy: $createdBy, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$SponsoredPlacementCopyWith<$Res> implements $SponsoredPlacementCopyWith<$Res> {
  factory _$SponsoredPlacementCopyWith(_SponsoredPlacement value, $Res Function(_SponsoredPlacement) _then) = __$SponsoredPlacementCopyWithImpl;
@override @useResult
$Res call({
 String id, String experienceId, String cityId, List<String> rails, String label, DateTime startsAt, DateTime endsAt, int? dailyCap, int? pricePaise, bool isActive, String? createdBy, DateTime createdAt
});




}
/// @nodoc
class __$SponsoredPlacementCopyWithImpl<$Res>
    implements _$SponsoredPlacementCopyWith<$Res> {
  __$SponsoredPlacementCopyWithImpl(this._self, this._then);

  final _SponsoredPlacement _self;
  final $Res Function(_SponsoredPlacement) _then;

/// Create a copy of SponsoredPlacement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? experienceId = null,Object? cityId = null,Object? rails = null,Object? label = null,Object? startsAt = null,Object? endsAt = null,Object? dailyCap = freezed,Object? pricePaise = freezed,Object? isActive = null,Object? createdBy = freezed,Object? createdAt = null,}) {
  return _then(_SponsoredPlacement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,rails: null == rails ? _self._rails : rails // ignore: cast_nullable_to_non_nullable
as List<String>,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,dailyCap: freezed == dailyCap ? _self.dailyCap : dailyCap // ignore: cast_nullable_to_non_nullable
as int?,pricePaise: freezed == pricePaise ? _self.pricePaise : pricePaise // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
