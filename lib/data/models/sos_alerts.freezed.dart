// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sos_alerts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SosAlert {

 String get id; String get userId; String? get bookingId; double? get lat; double? get lng; int? get accuracyM; bool get notifyContacts; List<String> get contactIds; bool get notifyTeam; DateTime get shareUntil; SosStatus get status; String? get ticketId; DateTime get createdAt; DateTime get updatedAt; DateTime? get resolvedAt; String? get resolvedBy;
/// Create a copy of SosAlert
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SosAlertCopyWith<SosAlert> get copyWith => _$SosAlertCopyWithImpl<SosAlert>(this as SosAlert, _$identity);

  /// Serializes this SosAlert to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SosAlert;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SosAlert&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.accuracyM, _this.accuracyM) || other.accuracyM == _this.accuracyM)&&(identical(other.notifyContacts, _this.notifyContacts) || other.notifyContacts == _this.notifyContacts)&&const DeepCollectionEquality().equals(other.contactIds, _this.contactIds)&&(identical(other.notifyTeam, _this.notifyTeam) || other.notifyTeam == _this.notifyTeam)&&(identical(other.shareUntil, _this.shareUntil) || other.shareUntil == _this.shareUntil)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.ticketId, _this.ticketId) || other.ticketId == _this.ticketId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&(identical(other.resolvedBy, _this.resolvedBy) || other.resolvedBy == _this.resolvedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SosAlert;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.bookingId,_this.lat,_this.lng,_this.accuracyM,_this.notifyContacts,const DeepCollectionEquality().hash(_this.contactIds),_this.notifyTeam,_this.shareUntil,_this.status,_this.ticketId,_this.createdAt,_this.updatedAt,_this.resolvedAt,_this.resolvedBy);
}

@override
String toString() {
  final _this = this as SosAlert;
  return 'SosAlert(id: ${_this.id}, userId: ${_this.userId}, bookingId: ${_this.bookingId}, lat: ${_this.lat}, lng: ${_this.lng}, accuracyM: ${_this.accuracyM}, notifyContacts: ${_this.notifyContacts}, contactIds: ${_this.contactIds}, notifyTeam: ${_this.notifyTeam}, shareUntil: ${_this.shareUntil}, status: ${_this.status}, ticketId: ${_this.ticketId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, resolvedAt: ${_this.resolvedAt}, resolvedBy: ${_this.resolvedBy})';
}


}

/// @nodoc
abstract mixin class $SosAlertCopyWith<$Res>  {
  factory $SosAlertCopyWith(SosAlert value, $Res Function(SosAlert) _then) = _$SosAlertCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String? bookingId, double? lat, double? lng, int? accuracyM, bool notifyContacts, List<String> contactIds, bool notifyTeam, DateTime shareUntil, SosStatus status, String? ticketId, DateTime createdAt, DateTime updatedAt, DateTime? resolvedAt, String? resolvedBy
});




}
/// @nodoc
class _$SosAlertCopyWithImpl<$Res>
    implements $SosAlertCopyWith<$Res> {
  _$SosAlertCopyWithImpl(this._self, this._then);

  final SosAlert _self;
  final $Res Function(SosAlert) _then;

/// Create a copy of SosAlert
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? bookingId = freezed,Object? lat = freezed,Object? lng = freezed,Object? accuracyM = freezed,Object? notifyContacts = null,Object? contactIds = null,Object? notifyTeam = null,Object? shareUntil = null,Object? status = null,Object? ticketId = freezed,Object? createdAt = null,Object? updatedAt = null,Object? resolvedAt = freezed,Object? resolvedBy = freezed,}) {
  return _then(SosAlert(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,accuracyM: freezed == accuracyM ? _self.accuracyM : accuracyM // ignore: cast_nullable_to_non_nullable
as int?,notifyContacts: null == notifyContacts ? _self.notifyContacts : notifyContacts // ignore: cast_nullable_to_non_nullable
as bool,contactIds: null == contactIds ? _self.contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,notifyTeam: null == notifyTeam ? _self.notifyTeam : notifyTeam // ignore: cast_nullable_to_non_nullable
as bool,shareUntil: null == shareUntil ? _self.shareUntil : shareUntil // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SosStatus,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SosAlert].
extension SosAlertPatterns on SosAlert {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SosAlert value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SosAlert() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SosAlert value)  $default,){
final _that = this;
switch (_that) {
case _SosAlert():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SosAlert value)?  $default,){
final _that = this;
switch (_that) {
case _SosAlert() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String? bookingId,  double? lat,  double? lng,  int? accuracyM,  bool notifyContacts,  List<String> contactIds,  bool notifyTeam,  DateTime shareUntil,  SosStatus status,  String? ticketId,  DateTime createdAt,  DateTime updatedAt,  DateTime? resolvedAt,  String? resolvedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SosAlert() when $default != null:
return $default(_that.id,_that.userId,_that.bookingId,_that.lat,_that.lng,_that.accuracyM,_that.notifyContacts,_that.contactIds,_that.notifyTeam,_that.shareUntil,_that.status,_that.ticketId,_that.createdAt,_that.updatedAt,_that.resolvedAt,_that.resolvedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String? bookingId,  double? lat,  double? lng,  int? accuracyM,  bool notifyContacts,  List<String> contactIds,  bool notifyTeam,  DateTime shareUntil,  SosStatus status,  String? ticketId,  DateTime createdAt,  DateTime updatedAt,  DateTime? resolvedAt,  String? resolvedBy)  $default,) {final _that = this;
switch (_that) {
case _SosAlert():
return $default(_that.id,_that.userId,_that.bookingId,_that.lat,_that.lng,_that.accuracyM,_that.notifyContacts,_that.contactIds,_that.notifyTeam,_that.shareUntil,_that.status,_that.ticketId,_that.createdAt,_that.updatedAt,_that.resolvedAt,_that.resolvedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String? bookingId,  double? lat,  double? lng,  int? accuracyM,  bool notifyContacts,  List<String> contactIds,  bool notifyTeam,  DateTime shareUntil,  SosStatus status,  String? ticketId,  DateTime createdAt,  DateTime updatedAt,  DateTime? resolvedAt,  String? resolvedBy)?  $default,) {final _that = this;
switch (_that) {
case _SosAlert() when $default != null:
return $default(_that.id,_that.userId,_that.bookingId,_that.lat,_that.lng,_that.accuracyM,_that.notifyContacts,_that.contactIds,_that.notifyTeam,_that.shareUntil,_that.status,_that.ticketId,_that.createdAt,_that.updatedAt,_that.resolvedAt,_that.resolvedBy);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _SosAlert extends SosAlert {
  const _SosAlert({required this.id, required this.userId, this.bookingId, this.lat, this.lng, this.accuracyM, this.notifyContacts = true,  List<String> contactIds = const <String>[], this.notifyTeam = true, required this.shareUntil, this.status = SosStatus.open, this.ticketId, required this.createdAt, required this.updatedAt, this.resolvedAt, this.resolvedBy}): _contactIds = contactIds,super._();
  factory _SosAlert.fromJson(Map<String, dynamic> json) => _$SosAlertFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String? bookingId;
@override final  double? lat;
@override final  double? lng;
@override final  int? accuracyM;
@override@JsonKey() final  bool notifyContacts;
 final  List<String> _contactIds;
@override@JsonKey() List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}

@override@JsonKey() final  bool notifyTeam;
@override final  DateTime shareUntil;
@override@JsonKey() final  SosStatus status;
@override final  String? ticketId;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? resolvedAt;
@override final  String? resolvedBy;

/// Create a copy of SosAlert
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SosAlertCopyWith<_SosAlert> get copyWith => __$SosAlertCopyWithImpl<_SosAlert>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SosAlertToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SosAlert&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.accuracyM, accuracyM) || other.accuracyM == accuracyM)&&(identical(other.notifyContacts, notifyContacts) || other.notifyContacts == notifyContacts)&&const DeepCollectionEquality().equals(other.contactIds, _contactIds)&&(identical(other.notifyTeam, notifyTeam) || other.notifyTeam == notifyTeam)&&(identical(other.shareUntil, shareUntil) || other.shareUntil == shareUntil)&&(identical(other.status, status) || other.status == status)&&(identical(other.ticketId, ticketId) || other.ticketId == ticketId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,bookingId,lat,lng,accuracyM,notifyContacts,const DeepCollectionEquality().hash(_contactIds),notifyTeam,shareUntil,status,ticketId,createdAt,updatedAt,resolvedAt,resolvedBy);
}

@override
String toString() {
    return 'SosAlert(id: $id, userId: $userId, bookingId: $bookingId, lat: $lat, lng: $lng, accuracyM: $accuracyM, notifyContacts: $notifyContacts, contactIds: $contactIds, notifyTeam: $notifyTeam, shareUntil: $shareUntil, status: $status, ticketId: $ticketId, createdAt: $createdAt, updatedAt: $updatedAt, resolvedAt: $resolvedAt, resolvedBy: $resolvedBy)';
}


}

/// @nodoc
abstract mixin class _$SosAlertCopyWith<$Res> implements $SosAlertCopyWith<$Res> {
  factory _$SosAlertCopyWith(_SosAlert value, $Res Function(_SosAlert) _then) = __$SosAlertCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String? bookingId, double? lat, double? lng, int? accuracyM, bool notifyContacts, List<String> contactIds, bool notifyTeam, DateTime shareUntil, SosStatus status, String? ticketId, DateTime createdAt, DateTime updatedAt, DateTime? resolvedAt, String? resolvedBy
});




}
/// @nodoc
class __$SosAlertCopyWithImpl<$Res>
    implements _$SosAlertCopyWith<$Res> {
  __$SosAlertCopyWithImpl(this._self, this._then);

  final _SosAlert _self;
  final $Res Function(_SosAlert) _then;

/// Create a copy of SosAlert
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? bookingId = freezed,Object? lat = freezed,Object? lng = freezed,Object? accuracyM = freezed,Object? notifyContacts = null,Object? contactIds = null,Object? notifyTeam = null,Object? shareUntil = null,Object? status = null,Object? ticketId = freezed,Object? createdAt = null,Object? updatedAt = null,Object? resolvedAt = freezed,Object? resolvedBy = freezed,}) {
  return _then(_SosAlert(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,accuracyM: freezed == accuracyM ? _self.accuracyM : accuracyM // ignore: cast_nullable_to_non_nullable
as int?,notifyContacts: null == notifyContacts ? _self.notifyContacts : notifyContacts // ignore: cast_nullable_to_non_nullable
as bool,contactIds: null == contactIds ? _self._contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,notifyTeam: null == notifyTeam ? _self.notifyTeam : notifyTeam // ignore: cast_nullable_to_non_nullable
as bool,shareUntil: null == shareUntil ? _self.shareUntil : shareUntil // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SosStatus,ticketId: freezed == ticketId ? _self.ticketId : ticketId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
