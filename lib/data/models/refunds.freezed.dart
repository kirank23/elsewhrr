// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'refunds.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Refund {

 String get id; String get bookingId; String? get paymentId; int get amountPaise; int get creditsReturnedPaise; String get reason; RefundStatus get status; String? get gatewayRefundId; DateTime get createdAt; DateTime? get processedAt;
/// Create a copy of Refund
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefundCopyWith<Refund> get copyWith => _$RefundCopyWithImpl<Refund>(this as Refund, _$identity);

  /// Serializes this Refund to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Refund;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Refund&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.paymentId, _this.paymentId) || other.paymentId == _this.paymentId)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.creditsReturnedPaise, _this.creditsReturnedPaise) || other.creditsReturnedPaise == _this.creditsReturnedPaise)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.gatewayRefundId, _this.gatewayRefundId) || other.gatewayRefundId == _this.gatewayRefundId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.processedAt, _this.processedAt) || other.processedAt == _this.processedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Refund;
  return Object.hash(runtimeType,_this.id,_this.bookingId,_this.paymentId,_this.amountPaise,_this.creditsReturnedPaise,_this.reason,_this.status,_this.gatewayRefundId,_this.createdAt,_this.processedAt);
}

@override
String toString() {
  final _this = this as Refund;
  return 'Refund(id: ${_this.id}, bookingId: ${_this.bookingId}, paymentId: ${_this.paymentId}, amountPaise: ${_this.amountPaise}, creditsReturnedPaise: ${_this.creditsReturnedPaise}, reason: ${_this.reason}, status: ${_this.status}, gatewayRefundId: ${_this.gatewayRefundId}, createdAt: ${_this.createdAt}, processedAt: ${_this.processedAt})';
}


}

/// @nodoc
abstract mixin class $RefundCopyWith<$Res>  {
  factory $RefundCopyWith(Refund value, $Res Function(Refund) _then) = _$RefundCopyWithImpl;
@useResult
$Res call({
 String id, String bookingId, String? paymentId, int amountPaise, int creditsReturnedPaise, String reason, RefundStatus status, String? gatewayRefundId, DateTime createdAt, DateTime? processedAt
});




}
/// @nodoc
class _$RefundCopyWithImpl<$Res>
    implements $RefundCopyWith<$Res> {
  _$RefundCopyWithImpl(this._self, this._then);

  final Refund _self;
  final $Res Function(Refund) _then;

/// Create a copy of Refund
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingId = null,Object? paymentId = freezed,Object? amountPaise = null,Object? creditsReturnedPaise = null,Object? reason = null,Object? status = null,Object? gatewayRefundId = freezed,Object? createdAt = null,Object? processedAt = freezed,}) {
  return _then(Refund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,paymentId: freezed == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as String?,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,creditsReturnedPaise: null == creditsReturnedPaise ? _self.creditsReturnedPaise : creditsReturnedPaise // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RefundStatus,gatewayRefundId: freezed == gatewayRefundId ? _self.gatewayRefundId : gatewayRefundId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,processedAt: freezed == processedAt ? _self.processedAt : processedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Refund].
extension RefundPatterns on Refund {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Refund value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Refund() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Refund value)  $default,){
final _that = this;
switch (_that) {
case _Refund():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Refund value)?  $default,){
final _that = this;
switch (_that) {
case _Refund() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? paymentId,  int amountPaise,  int creditsReturnedPaise,  String reason,  RefundStatus status,  String? gatewayRefundId,  DateTime createdAt,  DateTime? processedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Refund() when $default != null:
return $default(_that.id,_that.bookingId,_that.paymentId,_that.amountPaise,_that.creditsReturnedPaise,_that.reason,_that.status,_that.gatewayRefundId,_that.createdAt,_that.processedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? paymentId,  int amountPaise,  int creditsReturnedPaise,  String reason,  RefundStatus status,  String? gatewayRefundId,  DateTime createdAt,  DateTime? processedAt)  $default,) {final _that = this;
switch (_that) {
case _Refund():
return $default(_that.id,_that.bookingId,_that.paymentId,_that.amountPaise,_that.creditsReturnedPaise,_that.reason,_that.status,_that.gatewayRefundId,_that.createdAt,_that.processedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingId,  String? paymentId,  int amountPaise,  int creditsReturnedPaise,  String reason,  RefundStatus status,  String? gatewayRefundId,  DateTime createdAt,  DateTime? processedAt)?  $default,) {final _that = this;
switch (_that) {
case _Refund() when $default != null:
return $default(_that.id,_that.bookingId,_that.paymentId,_that.amountPaise,_that.creditsReturnedPaise,_that.reason,_that.status,_that.gatewayRefundId,_that.createdAt,_that.processedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Refund extends Refund {
  const _Refund({required this.id, required this.bookingId, this.paymentId, required this.amountPaise, this.creditsReturnedPaise = 0, required this.reason, this.status = RefundStatus.pending, this.gatewayRefundId, required this.createdAt, this.processedAt}): super._();
  factory _Refund.fromJson(Map<String, dynamic> json) => _$RefundFromJson(json);

@override final  String id;
@override final  String bookingId;
@override final  String? paymentId;
@override final  int amountPaise;
@override@JsonKey() final  int creditsReturnedPaise;
@override final  String reason;
@override@JsonKey() final  RefundStatus status;
@override final  String? gatewayRefundId;
@override final  DateTime createdAt;
@override final  DateTime? processedAt;

/// Create a copy of Refund
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefundCopyWith<_Refund> get copyWith => __$RefundCopyWithImpl<_Refund>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RefundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refund&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.creditsReturnedPaise, creditsReturnedPaise) || other.creditsReturnedPaise == creditsReturnedPaise)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.status, status) || other.status == status)&&(identical(other.gatewayRefundId, gatewayRefundId) || other.gatewayRefundId == gatewayRefundId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.processedAt, processedAt) || other.processedAt == processedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingId,paymentId,amountPaise,creditsReturnedPaise,reason,status,gatewayRefundId,createdAt,processedAt);
}

@override
String toString() {
    return 'Refund(id: $id, bookingId: $bookingId, paymentId: $paymentId, amountPaise: $amountPaise, creditsReturnedPaise: $creditsReturnedPaise, reason: $reason, status: $status, gatewayRefundId: $gatewayRefundId, createdAt: $createdAt, processedAt: $processedAt)';
}


}

/// @nodoc
abstract mixin class _$RefundCopyWith<$Res> implements $RefundCopyWith<$Res> {
  factory _$RefundCopyWith(_Refund value, $Res Function(_Refund) _then) = __$RefundCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingId, String? paymentId, int amountPaise, int creditsReturnedPaise, String reason, RefundStatus status, String? gatewayRefundId, DateTime createdAt, DateTime? processedAt
});




}
/// @nodoc
class __$RefundCopyWithImpl<$Res>
    implements _$RefundCopyWith<$Res> {
  __$RefundCopyWithImpl(this._self, this._then);

  final _Refund _self;
  final $Res Function(_Refund) _then;

/// Create a copy of Refund
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingId = null,Object? paymentId = freezed,Object? amountPaise = null,Object? creditsReturnedPaise = null,Object? reason = null,Object? status = null,Object? gatewayRefundId = freezed,Object? createdAt = null,Object? processedAt = freezed,}) {
  return _then(_Refund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,paymentId: freezed == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as String?,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,creditsReturnedPaise: null == creditsReturnedPaise ? _self.creditsReturnedPaise : creditsReturnedPaise // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RefundStatus,gatewayRefundId: freezed == gatewayRefundId ? _self.gatewayRefundId : gatewayRefundId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,processedAt: freezed == processedAt ? _self.processedAt : processedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
