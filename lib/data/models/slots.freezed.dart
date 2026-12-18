// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'slots.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Slot {

 String get id; String get experienceId; DateTime get startsAt; DateTime get endsAt; int get capacity; int get seatsBooked; int get seatsHeld; SlotStatus get status; String? get repeatRule; DateTime? get cancelledAt; String? get cancelReason; bool get cancellationExcused; HostLiveStatus? get hostStatus; DateTime? get hostStatusAt; DateTime get createdAt;
/// Create a copy of Slot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SlotCopyWith<Slot> get copyWith => _$SlotCopyWithImpl<Slot>(this as Slot, _$identity);

  /// Serializes this Slot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Slot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Slot&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity)&&(identical(other.seatsBooked, _this.seatsBooked) || other.seatsBooked == _this.seatsBooked)&&(identical(other.seatsHeld, _this.seatsHeld) || other.seatsHeld == _this.seatsHeld)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.repeatRule, _this.repeatRule) || other.repeatRule == _this.repeatRule)&&(identical(other.cancelledAt, _this.cancelledAt) || other.cancelledAt == _this.cancelledAt)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.cancellationExcused, _this.cancellationExcused) || other.cancellationExcused == _this.cancellationExcused)&&(identical(other.hostStatus, _this.hostStatus) || other.hostStatus == _this.hostStatus)&&(identical(other.hostStatusAt, _this.hostStatusAt) || other.hostStatusAt == _this.hostStatusAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Slot;
  return Object.hash(runtimeType,_this.id,_this.experienceId,_this.startsAt,_this.endsAt,_this.capacity,_this.seatsBooked,_this.seatsHeld,_this.status,_this.repeatRule,_this.cancelledAt,_this.cancelReason,_this.cancellationExcused,_this.hostStatus,_this.hostStatusAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as Slot;
  return 'Slot(id: ${_this.id}, experienceId: ${_this.experienceId}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, capacity: ${_this.capacity}, seatsBooked: ${_this.seatsBooked}, seatsHeld: ${_this.seatsHeld}, status: ${_this.status}, repeatRule: ${_this.repeatRule}, cancelledAt: ${_this.cancelledAt}, cancelReason: ${_this.cancelReason}, cancellationExcused: ${_this.cancellationExcused}, hostStatus: ${_this.hostStatus}, hostStatusAt: ${_this.hostStatusAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $SlotCopyWith<$Res>  {
  factory $SlotCopyWith(Slot value, $Res Function(Slot) _then) = _$SlotCopyWithImpl;
@useResult
$Res call({
 String id, String experienceId, DateTime startsAt, DateTime endsAt, int capacity, int seatsBooked, int seatsHeld, SlotStatus status, String? repeatRule, DateTime? cancelledAt, String? cancelReason, bool cancellationExcused, HostLiveStatus? hostStatus, DateTime? hostStatusAt, DateTime createdAt
});




}
/// @nodoc
class _$SlotCopyWithImpl<$Res>
    implements $SlotCopyWith<$Res> {
  _$SlotCopyWithImpl(this._self, this._then);

  final Slot _self;
  final $Res Function(Slot) _then;

/// Create a copy of Slot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? experienceId = null,Object? startsAt = null,Object? endsAt = null,Object? capacity = null,Object? seatsBooked = null,Object? seatsHeld = null,Object? status = null,Object? repeatRule = freezed,Object? cancelledAt = freezed,Object? cancelReason = freezed,Object? cancellationExcused = null,Object? hostStatus = freezed,Object? hostStatusAt = freezed,Object? createdAt = null,}) {
  return _then(Slot(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,seatsBooked: null == seatsBooked ? _self.seatsBooked : seatsBooked // ignore: cast_nullable_to_non_nullable
as int,seatsHeld: null == seatsHeld ? _self.seatsHeld : seatsHeld // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SlotStatus,repeatRule: freezed == repeatRule ? _self.repeatRule : repeatRule // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,cancellationExcused: null == cancellationExcused ? _self.cancellationExcused : cancellationExcused // ignore: cast_nullable_to_non_nullable
as bool,hostStatus: freezed == hostStatus ? _self.hostStatus : hostStatus // ignore: cast_nullable_to_non_nullable
as HostLiveStatus?,hostStatusAt: freezed == hostStatusAt ? _self.hostStatusAt : hostStatusAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Slot].
extension SlotPatterns on Slot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Slot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Slot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Slot value)  $default,){
final _that = this;
switch (_that) {
case _Slot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Slot value)?  $default,){
final _that = this;
switch (_that) {
case _Slot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String experienceId,  DateTime startsAt,  DateTime endsAt,  int capacity,  int seatsBooked,  int seatsHeld,  SlotStatus status,  String? repeatRule,  DateTime? cancelledAt,  String? cancelReason,  bool cancellationExcused,  HostLiveStatus? hostStatus,  DateTime? hostStatusAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Slot() when $default != null:
return $default(_that.id,_that.experienceId,_that.startsAt,_that.endsAt,_that.capacity,_that.seatsBooked,_that.seatsHeld,_that.status,_that.repeatRule,_that.cancelledAt,_that.cancelReason,_that.cancellationExcused,_that.hostStatus,_that.hostStatusAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String experienceId,  DateTime startsAt,  DateTime endsAt,  int capacity,  int seatsBooked,  int seatsHeld,  SlotStatus status,  String? repeatRule,  DateTime? cancelledAt,  String? cancelReason,  bool cancellationExcused,  HostLiveStatus? hostStatus,  DateTime? hostStatusAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Slot():
return $default(_that.id,_that.experienceId,_that.startsAt,_that.endsAt,_that.capacity,_that.seatsBooked,_that.seatsHeld,_that.status,_that.repeatRule,_that.cancelledAt,_that.cancelReason,_that.cancellationExcused,_that.hostStatus,_that.hostStatusAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String experienceId,  DateTime startsAt,  DateTime endsAt,  int capacity,  int seatsBooked,  int seatsHeld,  SlotStatus status,  String? repeatRule,  DateTime? cancelledAt,  String? cancelReason,  bool cancellationExcused,  HostLiveStatus? hostStatus,  DateTime? hostStatusAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Slot() when $default != null:
return $default(_that.id,_that.experienceId,_that.startsAt,_that.endsAt,_that.capacity,_that.seatsBooked,_that.seatsHeld,_that.status,_that.repeatRule,_that.cancelledAt,_that.cancelReason,_that.cancellationExcused,_that.hostStatus,_that.hostStatusAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Slot extends Slot {
  const _Slot({required this.id, required this.experienceId, required this.startsAt, required this.endsAt, required this.capacity, this.seatsBooked = 0, this.seatsHeld = 0, this.status = SlotStatus.open, this.repeatRule, this.cancelledAt, this.cancelReason, this.cancellationExcused = false, this.hostStatus, this.hostStatusAt, required this.createdAt}): super._();
  factory _Slot.fromJson(Map<String, dynamic> json) => _$SlotFromJson(json);

@override final  String id;
@override final  String experienceId;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  int capacity;
@override@JsonKey() final  int seatsBooked;
@override@JsonKey() final  int seatsHeld;
@override@JsonKey() final  SlotStatus status;
@override final  String? repeatRule;
@override final  DateTime? cancelledAt;
@override final  String? cancelReason;
@override@JsonKey() final  bool cancellationExcused;
@override final  HostLiveStatus? hostStatus;
@override final  DateTime? hostStatusAt;
@override final  DateTime createdAt;

/// Create a copy of Slot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SlotCopyWith<_Slot> get copyWith => __$SlotCopyWithImpl<_Slot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SlotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Slot&&(identical(other.id, id) || other.id == id)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.seatsBooked, seatsBooked) || other.seatsBooked == seatsBooked)&&(identical(other.seatsHeld, seatsHeld) || other.seatsHeld == seatsHeld)&&(identical(other.status, status) || other.status == status)&&(identical(other.repeatRule, repeatRule) || other.repeatRule == repeatRule)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.cancellationExcused, cancellationExcused) || other.cancellationExcused == cancellationExcused)&&(identical(other.hostStatus, hostStatus) || other.hostStatus == hostStatus)&&(identical(other.hostStatusAt, hostStatusAt) || other.hostStatusAt == hostStatusAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,experienceId,startsAt,endsAt,capacity,seatsBooked,seatsHeld,status,repeatRule,cancelledAt,cancelReason,cancellationExcused,hostStatus,hostStatusAt,createdAt);
}

@override
String toString() {
    return 'Slot(id: $id, experienceId: $experienceId, startsAt: $startsAt, endsAt: $endsAt, capacity: $capacity, seatsBooked: $seatsBooked, seatsHeld: $seatsHeld, status: $status, repeatRule: $repeatRule, cancelledAt: $cancelledAt, cancelReason: $cancelReason, cancellationExcused: $cancellationExcused, hostStatus: $hostStatus, hostStatusAt: $hostStatusAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$SlotCopyWith<$Res> implements $SlotCopyWith<$Res> {
  factory _$SlotCopyWith(_Slot value, $Res Function(_Slot) _then) = __$SlotCopyWithImpl;
@override @useResult
$Res call({
 String id, String experienceId, DateTime startsAt, DateTime endsAt, int capacity, int seatsBooked, int seatsHeld, SlotStatus status, String? repeatRule, DateTime? cancelledAt, String? cancelReason, bool cancellationExcused, HostLiveStatus? hostStatus, DateTime? hostStatusAt, DateTime createdAt
});




}
/// @nodoc
class __$SlotCopyWithImpl<$Res>
    implements _$SlotCopyWith<$Res> {
  __$SlotCopyWithImpl(this._self, this._then);

  final _Slot _self;
  final $Res Function(_Slot) _then;

/// Create a copy of Slot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? experienceId = null,Object? startsAt = null,Object? endsAt = null,Object? capacity = null,Object? seatsBooked = null,Object? seatsHeld = null,Object? status = null,Object? repeatRule = freezed,Object? cancelledAt = freezed,Object? cancelReason = freezed,Object? cancellationExcused = null,Object? hostStatus = freezed,Object? hostStatusAt = freezed,Object? createdAt = null,}) {
  return _then(_Slot(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,seatsBooked: null == seatsBooked ? _self.seatsBooked : seatsBooked // ignore: cast_nullable_to_non_nullable
as int,seatsHeld: null == seatsHeld ? _self.seatsHeld : seatsHeld // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SlotStatus,repeatRule: freezed == repeatRule ? _self.repeatRule : repeatRule // ignore: cast_nullable_to_non_nullable
as String?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,cancellationExcused: null == cancellationExcused ? _self.cancellationExcused : cancellationExcused // ignore: cast_nullable_to_non_nullable
as bool,hostStatus: freezed == hostStatus ? _self.hostStatus : hostStatus // ignore: cast_nullable_to_non_nullable
as HostLiveStatus?,hostStatusAt: freezed == hostStatusAt ? _self.hostStatusAt : hostStatusAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
