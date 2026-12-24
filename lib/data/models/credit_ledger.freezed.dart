// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'credit_ledger.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreditLedger {

 String get id; String get userId; int get amountPaise; CreditReason get reason; String? get bookingId; String? get note; DateTime? get expiresAt; DateTime get createdAt;
/// Create a copy of CreditLedger
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreditLedgerCopyWith<CreditLedger> get copyWith => _$CreditLedgerCopyWithImpl<CreditLedger>(this as CreditLedger, _$identity);

  /// Serializes this CreditLedger to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreditLedger;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreditLedger&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreditLedger;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.amountPaise,_this.reason,_this.bookingId,_this.note,_this.expiresAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as CreditLedger;
  return 'CreditLedger(id: ${_this.id}, userId: ${_this.userId}, amountPaise: ${_this.amountPaise}, reason: ${_this.reason}, bookingId: ${_this.bookingId}, note: ${_this.note}, expiresAt: ${_this.expiresAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CreditLedgerCopyWith<$Res>  {
  factory $CreditLedgerCopyWith(CreditLedger value, $Res Function(CreditLedger) _then) = _$CreditLedgerCopyWithImpl;
@useResult
$Res call({
 String id, String userId, int amountPaise, CreditReason reason, String? bookingId, String? note, DateTime? expiresAt, DateTime createdAt
});




}
/// @nodoc
class _$CreditLedgerCopyWithImpl<$Res>
    implements $CreditLedgerCopyWith<$Res> {
  _$CreditLedgerCopyWithImpl(this._self, this._then);

  final CreditLedger _self;
  final $Res Function(CreditLedger) _then;

/// Create a copy of CreditLedger
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? amountPaise = null,Object? reason = null,Object? bookingId = freezed,Object? note = freezed,Object? expiresAt = freezed,Object? createdAt = null,}) {
  return _then(CreditLedger(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CreditReason,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CreditLedger].
extension CreditLedgerPatterns on CreditLedger {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreditLedger value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreditLedger() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreditLedger value)  $default,){
final _that = this;
switch (_that) {
case _CreditLedger():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreditLedger value)?  $default,){
final _that = this;
switch (_that) {
case _CreditLedger() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  int amountPaise,  CreditReason reason,  String? bookingId,  String? note,  DateTime? expiresAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreditLedger() when $default != null:
return $default(_that.id,_that.userId,_that.amountPaise,_that.reason,_that.bookingId,_that.note,_that.expiresAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  int amountPaise,  CreditReason reason,  String? bookingId,  String? note,  DateTime? expiresAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CreditLedger():
return $default(_that.id,_that.userId,_that.amountPaise,_that.reason,_that.bookingId,_that.note,_that.expiresAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  int amountPaise,  CreditReason reason,  String? bookingId,  String? note,  DateTime? expiresAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CreditLedger() when $default != null:
return $default(_that.id,_that.userId,_that.amountPaise,_that.reason,_that.bookingId,_that.note,_that.expiresAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CreditLedger extends CreditLedger {
  const _CreditLedger({required this.id, required this.userId, required this.amountPaise, required this.reason, this.bookingId, this.note, this.expiresAt, required this.createdAt}): super._();
  factory _CreditLedger.fromJson(Map<String, dynamic> json) => _$CreditLedgerFromJson(json);

@override final  String id;
@override final  String userId;
@override final  int amountPaise;
@override final  CreditReason reason;
@override final  String? bookingId;
@override final  String? note;
@override final  DateTime? expiresAt;
@override final  DateTime createdAt;

/// Create a copy of CreditLedger
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreditLedgerCopyWith<_CreditLedger> get copyWith => __$CreditLedgerCopyWithImpl<_CreditLedger>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreditLedgerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreditLedger&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.note, note) || other.note == note)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,amountPaise,reason,bookingId,note,expiresAt,createdAt);
}

@override
String toString() {
    return 'CreditLedger(id: $id, userId: $userId, amountPaise: $amountPaise, reason: $reason, bookingId: $bookingId, note: $note, expiresAt: $expiresAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CreditLedgerCopyWith<$Res> implements $CreditLedgerCopyWith<$Res> {
  factory _$CreditLedgerCopyWith(_CreditLedger value, $Res Function(_CreditLedger) _then) = __$CreditLedgerCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, int amountPaise, CreditReason reason, String? bookingId, String? note, DateTime? expiresAt, DateTime createdAt
});




}
/// @nodoc
class __$CreditLedgerCopyWithImpl<$Res>
    implements _$CreditLedgerCopyWith<$Res> {
  __$CreditLedgerCopyWithImpl(this._self, this._then);

  final _CreditLedger _self;
  final $Res Function(_CreditLedger) _then;

/// Create a copy of CreditLedger
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? amountPaise = null,Object? reason = null,Object? bookingId = freezed,Object? note = freezed,Object? expiresAt = freezed,Object? createdAt = null,}) {
  return _then(_CreditLedger(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as CreditReason,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
