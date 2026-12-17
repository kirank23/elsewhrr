// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'waitlist.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Waitlist {

 String get id; String get slotId; String get userId; int get seats; WaitlistStatus get status; DateTime? get notifiedAt; DateTime? get offerExpiresAt; DateTime get createdAt;
/// Create a copy of Waitlist
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitlistCopyWith<Waitlist> get copyWith => _$WaitlistCopyWithImpl<Waitlist>(this as Waitlist, _$identity);

  /// Serializes this Waitlist to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Waitlist;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Waitlist&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slotId, _this.slotId) || other.slotId == _this.slotId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.seats, _this.seats) || other.seats == _this.seats)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.notifiedAt, _this.notifiedAt) || other.notifiedAt == _this.notifiedAt)&&(identical(other.offerExpiresAt, _this.offerExpiresAt) || other.offerExpiresAt == _this.offerExpiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Waitlist;
  return Object.hash(runtimeType,_this.id,_this.slotId,_this.userId,_this.seats,_this.status,_this.notifiedAt,_this.offerExpiresAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as Waitlist;
  return 'Waitlist(id: ${_this.id}, slotId: ${_this.slotId}, userId: ${_this.userId}, seats: ${_this.seats}, status: ${_this.status}, notifiedAt: ${_this.notifiedAt}, offerExpiresAt: ${_this.offerExpiresAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $WaitlistCopyWith<$Res>  {
  factory $WaitlistCopyWith(Waitlist value, $Res Function(Waitlist) _then) = _$WaitlistCopyWithImpl;
@useResult
$Res call({
 String id, String slotId, String userId, int seats, WaitlistStatus status, DateTime? notifiedAt, DateTime? offerExpiresAt, DateTime createdAt
});




}
/// @nodoc
class _$WaitlistCopyWithImpl<$Res>
    implements $WaitlistCopyWith<$Res> {
  _$WaitlistCopyWithImpl(this._self, this._then);

  final Waitlist _self;
  final $Res Function(Waitlist) _then;

/// Create a copy of Waitlist
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slotId = null,Object? userId = null,Object? seats = null,Object? status = null,Object? notifiedAt = freezed,Object? offerExpiresAt = freezed,Object? createdAt = null,}) {
  return _then(Waitlist(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WaitlistStatus,notifiedAt: freezed == notifiedAt ? _self.notifiedAt : notifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,offerExpiresAt: freezed == offerExpiresAt ? _self.offerExpiresAt : offerExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Waitlist].
extension WaitlistPatterns on Waitlist {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Waitlist value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Waitlist() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Waitlist value)  $default,){
final _that = this;
switch (_that) {
case _Waitlist():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Waitlist value)?  $default,){
final _that = this;
switch (_that) {
case _Waitlist() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slotId,  String userId,  int seats,  WaitlistStatus status,  DateTime? notifiedAt,  DateTime? offerExpiresAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Waitlist() when $default != null:
return $default(_that.id,_that.slotId,_that.userId,_that.seats,_that.status,_that.notifiedAt,_that.offerExpiresAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slotId,  String userId,  int seats,  WaitlistStatus status,  DateTime? notifiedAt,  DateTime? offerExpiresAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Waitlist():
return $default(_that.id,_that.slotId,_that.userId,_that.seats,_that.status,_that.notifiedAt,_that.offerExpiresAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slotId,  String userId,  int seats,  WaitlistStatus status,  DateTime? notifiedAt,  DateTime? offerExpiresAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Waitlist() when $default != null:
return $default(_that.id,_that.slotId,_that.userId,_that.seats,_that.status,_that.notifiedAt,_that.offerExpiresAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Waitlist extends Waitlist {
  const _Waitlist({required this.id, required this.slotId, required this.userId, this.seats = 1, this.status = WaitlistStatus.waiting, this.notifiedAt, this.offerExpiresAt, required this.createdAt}): super._();
  factory _Waitlist.fromJson(Map<String, dynamic> json) => _$WaitlistFromJson(json);

@override final  String id;
@override final  String slotId;
@override final  String userId;
@override@JsonKey() final  int seats;
@override@JsonKey() final  WaitlistStatus status;
@override final  DateTime? notifiedAt;
@override final  DateTime? offerExpiresAt;
@override final  DateTime createdAt;

/// Create a copy of Waitlist
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitlistCopyWith<_Waitlist> get copyWith => __$WaitlistCopyWithImpl<_Waitlist>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WaitlistToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Waitlist&&(identical(other.id, id) || other.id == id)&&(identical(other.slotId, slotId) || other.slotId == slotId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.seats, seats) || other.seats == seats)&&(identical(other.status, status) || other.status == status)&&(identical(other.notifiedAt, notifiedAt) || other.notifiedAt == notifiedAt)&&(identical(other.offerExpiresAt, offerExpiresAt) || other.offerExpiresAt == offerExpiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slotId,userId,seats,status,notifiedAt,offerExpiresAt,createdAt);
}

@override
String toString() {
    return 'Waitlist(id: $id, slotId: $slotId, userId: $userId, seats: $seats, status: $status, notifiedAt: $notifiedAt, offerExpiresAt: $offerExpiresAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$WaitlistCopyWith<$Res> implements $WaitlistCopyWith<$Res> {
  factory _$WaitlistCopyWith(_Waitlist value, $Res Function(_Waitlist) _then) = __$WaitlistCopyWithImpl;
@override @useResult
$Res call({
 String id, String slotId, String userId, int seats, WaitlistStatus status, DateTime? notifiedAt, DateTime? offerExpiresAt, DateTime createdAt
});




}
/// @nodoc
class __$WaitlistCopyWithImpl<$Res>
    implements _$WaitlistCopyWith<$Res> {
  __$WaitlistCopyWithImpl(this._self, this._then);

  final _Waitlist _self;
  final $Res Function(_Waitlist) _then;

/// Create a copy of Waitlist
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slotId = null,Object? userId = null,Object? seats = null,Object? status = null,Object? notifiedAt = freezed,Object? offerExpiresAt = freezed,Object? createdAt = null,}) {
  return _then(_Waitlist(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WaitlistStatus,notifiedAt: freezed == notifiedAt ? _self.notifiedAt : notifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,offerExpiresAt: freezed == offerExpiresAt ? _self.offerExpiresAt : offerExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
