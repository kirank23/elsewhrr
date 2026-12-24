// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'area_quests.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AreaQuestRow {

 String get id; String get areaId; AreaQuestKind get kind; String get title; String get meta; String? get experienceId; double? get lat; double? get lng; int get radiusM; List<int>? get seasonMonths; int get sortOrder; bool get isLive;
/// Create a copy of AreaQuestRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AreaQuestRowCopyWith<AreaQuestRow> get copyWith => _$AreaQuestRowCopyWithImpl<AreaQuestRow>(this as AreaQuestRow, _$identity);

  /// Serializes this AreaQuestRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AreaQuestRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AreaQuestRow&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.areaId, _this.areaId) || other.areaId == _this.areaId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.meta, _this.meta) || other.meta == _this.meta)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM)&&const DeepCollectionEquality().equals(other.seasonMonths, _this.seasonMonths)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.isLive, _this.isLive) || other.isLive == _this.isLive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AreaQuestRow;
  return Object.hash(runtimeType,_this.id,_this.areaId,_this.kind,_this.title,_this.meta,_this.experienceId,_this.lat,_this.lng,_this.radiusM,const DeepCollectionEquality().hash(_this.seasonMonths),_this.sortOrder,_this.isLive);
}

@override
String toString() {
  final _this = this as AreaQuestRow;
  return 'AreaQuestRow(id: ${_this.id}, areaId: ${_this.areaId}, kind: ${_this.kind}, title: ${_this.title}, meta: ${_this.meta}, experienceId: ${_this.experienceId}, lat: ${_this.lat}, lng: ${_this.lng}, radiusM: ${_this.radiusM}, seasonMonths: ${_this.seasonMonths}, sortOrder: ${_this.sortOrder}, isLive: ${_this.isLive})';
}


}

/// @nodoc
abstract mixin class $AreaQuestRowCopyWith<$Res>  {
  factory $AreaQuestRowCopyWith(AreaQuestRow value, $Res Function(AreaQuestRow) _then) = _$AreaQuestRowCopyWithImpl;
@useResult
$Res call({
 String id, String areaId, AreaQuestKind kind, String title, String meta, String? experienceId, double? lat, double? lng, int radiusM, List<int>? seasonMonths, int sortOrder, bool isLive
});




}
/// @nodoc
class _$AreaQuestRowCopyWithImpl<$Res>
    implements $AreaQuestRowCopyWith<$Res> {
  _$AreaQuestRowCopyWithImpl(this._self, this._then);

  final AreaQuestRow _self;
  final $Res Function(AreaQuestRow) _then;

/// Create a copy of AreaQuestRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? areaId = null,Object? kind = null,Object? title = null,Object? meta = null,Object? experienceId = freezed,Object? lat = freezed,Object? lng = freezed,Object? radiusM = null,Object? seasonMonths = freezed,Object? sortOrder = null,Object? isLive = null,}) {
  return _then(AreaQuestRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,areaId: null == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AreaQuestKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as String,experienceId: freezed == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as int,seasonMonths: freezed == seasonMonths ? _self.seasonMonths : seasonMonths // ignore: cast_nullable_to_non_nullable
as List<int>?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AreaQuestRow].
extension AreaQuestRowPatterns on AreaQuestRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AreaQuestRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AreaQuestRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AreaQuestRow value)  $default,){
final _that = this;
switch (_that) {
case _AreaQuestRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AreaQuestRow value)?  $default,){
final _that = this;
switch (_that) {
case _AreaQuestRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String areaId,  AreaQuestKind kind,  String title,  String meta,  String? experienceId,  double? lat,  double? lng,  int radiusM,  List<int>? seasonMonths,  int sortOrder,  bool isLive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AreaQuestRow() when $default != null:
return $default(_that.id,_that.areaId,_that.kind,_that.title,_that.meta,_that.experienceId,_that.lat,_that.lng,_that.radiusM,_that.seasonMonths,_that.sortOrder,_that.isLive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String areaId,  AreaQuestKind kind,  String title,  String meta,  String? experienceId,  double? lat,  double? lng,  int radiusM,  List<int>? seasonMonths,  int sortOrder,  bool isLive)  $default,) {final _that = this;
switch (_that) {
case _AreaQuestRow():
return $default(_that.id,_that.areaId,_that.kind,_that.title,_that.meta,_that.experienceId,_that.lat,_that.lng,_that.radiusM,_that.seasonMonths,_that.sortOrder,_that.isLive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String areaId,  AreaQuestKind kind,  String title,  String meta,  String? experienceId,  double? lat,  double? lng,  int radiusM,  List<int>? seasonMonths,  int sortOrder,  bool isLive)?  $default,) {final _that = this;
switch (_that) {
case _AreaQuestRow() when $default != null:
return $default(_that.id,_that.areaId,_that.kind,_that.title,_that.meta,_that.experienceId,_that.lat,_that.lng,_that.radiusM,_that.seasonMonths,_that.sortOrder,_that.isLive);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _AreaQuestRow extends AreaQuestRow {
  const _AreaQuestRow({required this.id, required this.areaId, required this.kind, required this.title, this.meta = '', this.experienceId, this.lat, this.lng, this.radiusM = 150,  List<int>? seasonMonths, required this.sortOrder, this.isLive = true}): _seasonMonths = seasonMonths,super._();
  factory _AreaQuestRow.fromJson(Map<String, dynamic> json) => _$AreaQuestRowFromJson(json);

@override final  String id;
@override final  String areaId;
@override final  AreaQuestKind kind;
@override final  String title;
@override@JsonKey() final  String meta;
@override final  String? experienceId;
@override final  double? lat;
@override final  double? lng;
@override@JsonKey() final  int radiusM;
 final  List<int>? _seasonMonths;
@override List<int>? get seasonMonths {
  final value = _seasonMonths;
  if (value == null) return null;
  if (_seasonMonths is EqualUnmodifiableListView) return _seasonMonths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int sortOrder;
@override@JsonKey() final  bool isLive;

/// Create a copy of AreaQuestRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AreaQuestRowCopyWith<_AreaQuestRow> get copyWith => __$AreaQuestRowCopyWithImpl<_AreaQuestRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AreaQuestRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AreaQuestRow&&(identical(other.id, id) || other.id == id)&&(identical(other.areaId, areaId) || other.areaId == areaId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.meta, meta) || other.meta == meta)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.radiusM, radiusM) || other.radiusM == radiusM)&&const DeepCollectionEquality().equals(other.seasonMonths, _seasonMonths)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isLive, isLive) || other.isLive == isLive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,areaId,kind,title,meta,experienceId,lat,lng,radiusM,const DeepCollectionEquality().hash(_seasonMonths),sortOrder,isLive);
}

@override
String toString() {
    return 'AreaQuestRow(id: $id, areaId: $areaId, kind: $kind, title: $title, meta: $meta, experienceId: $experienceId, lat: $lat, lng: $lng, radiusM: $radiusM, seasonMonths: $seasonMonths, sortOrder: $sortOrder, isLive: $isLive)';
}


}

/// @nodoc
abstract mixin class _$AreaQuestRowCopyWith<$Res> implements $AreaQuestRowCopyWith<$Res> {
  factory _$AreaQuestRowCopyWith(_AreaQuestRow value, $Res Function(_AreaQuestRow) _then) = __$AreaQuestRowCopyWithImpl;
@override @useResult
$Res call({
 String id, String areaId, AreaQuestKind kind, String title, String meta, String? experienceId, double? lat, double? lng, int radiusM, List<int>? seasonMonths, int sortOrder, bool isLive
});




}
/// @nodoc
class __$AreaQuestRowCopyWithImpl<$Res>
    implements _$AreaQuestRowCopyWith<$Res> {
  __$AreaQuestRowCopyWithImpl(this._self, this._then);

  final _AreaQuestRow _self;
  final $Res Function(_AreaQuestRow) _then;

/// Create a copy of AreaQuestRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? areaId = null,Object? kind = null,Object? title = null,Object? meta = null,Object? experienceId = freezed,Object? lat = freezed,Object? lng = freezed,Object? radiusM = null,Object? seasonMonths = freezed,Object? sortOrder = null,Object? isLive = null,}) {
  return _then(_AreaQuestRow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,areaId: null == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AreaQuestKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as String,experienceId: freezed == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as int,seasonMonths: freezed == seasonMonths ? _self._seasonMonths : seasonMonths // ignore: cast_nullable_to_non_nullable
as List<int>?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isLive: null == isLive ? _self.isLive : isLive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
