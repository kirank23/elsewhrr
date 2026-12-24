// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_changes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookingChange {

 String get id; String get bookingId; String get fromSlotId; String get toSlotId; int get priceDiffPaise; String? get changedBy; bool get byHost; String? get paymentId; DateTime? get holdExpiresAt; DateTime? get appliedAt; DateTime get createdAt;
/// Create a copy of BookingChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingChangeCopyWith<BookingChange> get copyWith => _$BookingChangeCopyWithImpl<BookingChange>(this as BookingChange, _$identity);

  /// Serializes this BookingChange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookingChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingChange&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.fromSlotId, _this.fromSlotId) || other.fromSlotId == _this.fromSlotId)&&(identical(other.toSlotId, _this.toSlotId) || other.toSlotId == _this.toSlotId)&&(identical(other.priceDiffPaise, _this.priceDiffPaise) || other.priceDiffPaise == _this.priceDiffPaise)&&(identical(other.changedBy, _this.changedBy) || other.changedBy == _this.changedBy)&&(identical(other.byHost, _this.byHost) || other.byHost == _this.byHost)&&(identical(other.paymentId, _this.paymentId) || other.paymentId == _this.paymentId)&&(identical(other.holdExpiresAt, _this.holdExpiresAt) || other.holdExpiresAt == _this.holdExpiresAt)&&(identical(other.appliedAt, _this.appliedAt) || other.appliedAt == _this.appliedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookingChange;
  return Object.hash(runtimeType,_this.id,_this.bookingId,_this.fromSlotId,_this.toSlotId,_this.priceDiffPaise,_this.changedBy,_this.byHost,_this.paymentId,_this.holdExpiresAt,_this.appliedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as BookingChange;
  return 'BookingChange(id: ${_this.id}, bookingId: ${_this.bookingId}, fromSlotId: ${_this.fromSlotId}, toSlotId: ${_this.toSlotId}, priceDiffPaise: ${_this.priceDiffPaise}, changedBy: ${_this.changedBy}, byHost: ${_this.byHost}, paymentId: ${_this.paymentId}, holdExpiresAt: ${_this.holdExpiresAt}, appliedAt: ${_this.appliedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $BookingChangeCopyWith<$Res>  {
  factory $BookingChangeCopyWith(BookingChange value, $Res Function(BookingChange) _then) = _$BookingChangeCopyWithImpl;
@useResult
$Res call({
 String id, String bookingId, String fromSlotId, String toSlotId, int priceDiffPaise, String? changedBy, bool byHost, String? paymentId, DateTime? holdExpiresAt, DateTime? appliedAt, DateTime createdAt
});




}
/// @nodoc
class _$BookingChangeCopyWithImpl<$Res>
    implements $BookingChangeCopyWith<$Res> {
  _$BookingChangeCopyWithImpl(this._self, this._then);

  final BookingChange _self;
  final $Res Function(BookingChange) _then;

/// Create a copy of BookingChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingId = null,Object? fromSlotId = null,Object? toSlotId = null,Object? priceDiffPaise = null,Object? changedBy = freezed,Object? byHost = null,Object? paymentId = freezed,Object? holdExpiresAt = freezed,Object? appliedAt = freezed,Object? createdAt = null,}) {
  return _then(BookingChange(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,fromSlotId: null == fromSlotId ? _self.fromSlotId : fromSlotId // ignore: cast_nullable_to_non_nullable
as String,toSlotId: null == toSlotId ? _self.toSlotId : toSlotId // ignore: cast_nullable_to_non_nullable
as String,priceDiffPaise: null == priceDiffPaise ? _self.priceDiffPaise : priceDiffPaise // ignore: cast_nullable_to_non_nullable
as int,changedBy: freezed == changedBy ? _self.changedBy : changedBy // ignore: cast_nullable_to_non_nullable
as String?,byHost: null == byHost ? _self.byHost : byHost // ignore: cast_nullable_to_non_nullable
as bool,paymentId: freezed == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as String?,holdExpiresAt: freezed == holdExpiresAt ? _self.holdExpiresAt : holdExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,appliedAt: freezed == appliedAt ? _self.appliedAt : appliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingChange].
extension BookingChangePatterns on BookingChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingChange value)  $default,){
final _that = this;
switch (_that) {
case _BookingChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingChange value)?  $default,){
final _that = this;
switch (_that) {
case _BookingChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingId,  String fromSlotId,  String toSlotId,  int priceDiffPaise,  String? changedBy,  bool byHost,  String? paymentId,  DateTime? holdExpiresAt,  DateTime? appliedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingChange() when $default != null:
return $default(_that.id,_that.bookingId,_that.fromSlotId,_that.toSlotId,_that.priceDiffPaise,_that.changedBy,_that.byHost,_that.paymentId,_that.holdExpiresAt,_that.appliedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingId,  String fromSlotId,  String toSlotId,  int priceDiffPaise,  String? changedBy,  bool byHost,  String? paymentId,  DateTime? holdExpiresAt,  DateTime? appliedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _BookingChange():
return $default(_that.id,_that.bookingId,_that.fromSlotId,_that.toSlotId,_that.priceDiffPaise,_that.changedBy,_that.byHost,_that.paymentId,_that.holdExpiresAt,_that.appliedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingId,  String fromSlotId,  String toSlotId,  int priceDiffPaise,  String? changedBy,  bool byHost,  String? paymentId,  DateTime? holdExpiresAt,  DateTime? appliedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _BookingChange() when $default != null:
return $default(_that.id,_that.bookingId,_that.fromSlotId,_that.toSlotId,_that.priceDiffPaise,_that.changedBy,_that.byHost,_that.paymentId,_that.holdExpiresAt,_that.appliedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _BookingChange extends BookingChange {
  const _BookingChange({required this.id, required this.bookingId, required this.fromSlotId, required this.toSlotId, required this.priceDiffPaise, this.changedBy, this.byHost = false, this.paymentId, this.holdExpiresAt, this.appliedAt, required this.createdAt}): super._();
  factory _BookingChange.fromJson(Map<String, dynamic> json) => _$BookingChangeFromJson(json);

@override final  String id;
@override final  String bookingId;
@override final  String fromSlotId;
@override final  String toSlotId;
@override final  int priceDiffPaise;
@override final  String? changedBy;
@override@JsonKey() final  bool byHost;
@override final  String? paymentId;
@override final  DateTime? holdExpiresAt;
@override final  DateTime? appliedAt;
@override final  DateTime createdAt;

/// Create a copy of BookingChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingChangeCopyWith<_BookingChange> get copyWith => __$BookingChangeCopyWithImpl<_BookingChange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingChangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingChange&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.fromSlotId, fromSlotId) || other.fromSlotId == fromSlotId)&&(identical(other.toSlotId, toSlotId) || other.toSlotId == toSlotId)&&(identical(other.priceDiffPaise, priceDiffPaise) || other.priceDiffPaise == priceDiffPaise)&&(identical(other.changedBy, changedBy) || other.changedBy == changedBy)&&(identical(other.byHost, byHost) || other.byHost == byHost)&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.holdExpiresAt, holdExpiresAt) || other.holdExpiresAt == holdExpiresAt)&&(identical(other.appliedAt, appliedAt) || other.appliedAt == appliedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingId,fromSlotId,toSlotId,priceDiffPaise,changedBy,byHost,paymentId,holdExpiresAt,appliedAt,createdAt);
}

@override
String toString() {
    return 'BookingChange(id: $id, bookingId: $bookingId, fromSlotId: $fromSlotId, toSlotId: $toSlotId, priceDiffPaise: $priceDiffPaise, changedBy: $changedBy, byHost: $byHost, paymentId: $paymentId, holdExpiresAt: $holdExpiresAt, appliedAt: $appliedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$BookingChangeCopyWith<$Res> implements $BookingChangeCopyWith<$Res> {
  factory _$BookingChangeCopyWith(_BookingChange value, $Res Function(_BookingChange) _then) = __$BookingChangeCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingId, String fromSlotId, String toSlotId, int priceDiffPaise, String? changedBy, bool byHost, String? paymentId, DateTime? holdExpiresAt, DateTime? appliedAt, DateTime createdAt
});




}
/// @nodoc
class __$BookingChangeCopyWithImpl<$Res>
    implements _$BookingChangeCopyWith<$Res> {
  __$BookingChangeCopyWithImpl(this._self, this._then);

  final _BookingChange _self;
  final $Res Function(_BookingChange) _then;

/// Create a copy of BookingChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingId = null,Object? fromSlotId = null,Object? toSlotId = null,Object? priceDiffPaise = null,Object? changedBy = freezed,Object? byHost = null,Object? paymentId = freezed,Object? holdExpiresAt = freezed,Object? appliedAt = freezed,Object? createdAt = null,}) {
  return _then(_BookingChange(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,fromSlotId: null == fromSlotId ? _self.fromSlotId : fromSlotId // ignore: cast_nullable_to_non_nullable
as String,toSlotId: null == toSlotId ? _self.toSlotId : toSlotId // ignore: cast_nullable_to_non_nullable
as String,priceDiffPaise: null == priceDiffPaise ? _self.priceDiffPaise : priceDiffPaise // ignore: cast_nullable_to_non_nullable
as int,changedBy: freezed == changedBy ? _self.changedBy : changedBy // ignore: cast_nullable_to_non_nullable
as String?,byHost: null == byHost ? _self.byHost : byHost // ignore: cast_nullable_to_non_nullable
as bool,paymentId: freezed == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as String?,holdExpiresAt: freezed == holdExpiresAt ? _self.holdExpiresAt : holdExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,appliedAt: freezed == appliedAt ? _self.appliedAt : appliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
