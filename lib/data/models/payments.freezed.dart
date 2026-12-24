// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payments.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Payment {

 String get id; String get bookingId; String? get shareId; String get gateway; String get gatewayOrderId; String? get gatewayPaymentId; PaymentMethodType? get method; int get amountPaise; PaymentStatus get status; String? get failureReason; DateTime get createdAt; DateTime? get capturedAt; int? get gatewayFeePaise; int? get gatewayTaxPaise;
/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCopyWith<Payment> get copyWith => _$PaymentCopyWithImpl<Payment>(this as Payment, _$identity);

  /// Serializes this Payment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Payment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.shareId, _this.shareId) || other.shareId == _this.shareId)&&(identical(other.gateway, _this.gateway) || other.gateway == _this.gateway)&&(identical(other.gatewayOrderId, _this.gatewayOrderId) || other.gatewayOrderId == _this.gatewayOrderId)&&(identical(other.gatewayPaymentId, _this.gatewayPaymentId) || other.gatewayPaymentId == _this.gatewayPaymentId)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.failureReason, _this.failureReason) || other.failureReason == _this.failureReason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.capturedAt, _this.capturedAt) || other.capturedAt == _this.capturedAt)&&(identical(other.gatewayFeePaise, _this.gatewayFeePaise) || other.gatewayFeePaise == _this.gatewayFeePaise)&&(identical(other.gatewayTaxPaise, _this.gatewayTaxPaise) || other.gatewayTaxPaise == _this.gatewayTaxPaise));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Payment;
  return Object.hash(runtimeType,_this.id,_this.bookingId,_this.shareId,_this.gateway,_this.gatewayOrderId,_this.gatewayPaymentId,_this.method,_this.amountPaise,_this.status,_this.failureReason,_this.createdAt,_this.capturedAt,_this.gatewayFeePaise,_this.gatewayTaxPaise);
}

@override
String toString() {
  final _this = this as Payment;
  return 'Payment(id: ${_this.id}, bookingId: ${_this.bookingId}, shareId: ${_this.shareId}, gateway: ${_this.gateway}, gatewayOrderId: ${_this.gatewayOrderId}, gatewayPaymentId: ${_this.gatewayPaymentId}, method: ${_this.method}, amountPaise: ${_this.amountPaise}, status: ${_this.status}, failureReason: ${_this.failureReason}, createdAt: ${_this.createdAt}, capturedAt: ${_this.capturedAt}, gatewayFeePaise: ${_this.gatewayFeePaise}, gatewayTaxPaise: ${_this.gatewayTaxPaise})';
}


}

/// @nodoc
abstract mixin class $PaymentCopyWith<$Res>  {
  factory $PaymentCopyWith(Payment value, $Res Function(Payment) _then) = _$PaymentCopyWithImpl;
@useResult
$Res call({
 String id, String bookingId, String? shareId, String gateway, String gatewayOrderId, String? gatewayPaymentId, PaymentMethodType? method, int amountPaise, PaymentStatus status, String? failureReason, DateTime createdAt, DateTime? capturedAt, int? gatewayFeePaise, int? gatewayTaxPaise
});




}
/// @nodoc
class _$PaymentCopyWithImpl<$Res>
    implements $PaymentCopyWith<$Res> {
  _$PaymentCopyWithImpl(this._self, this._then);

  final Payment _self;
  final $Res Function(Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingId = null,Object? shareId = freezed,Object? gateway = null,Object? gatewayOrderId = null,Object? gatewayPaymentId = freezed,Object? method = freezed,Object? amountPaise = null,Object? status = null,Object? failureReason = freezed,Object? createdAt = null,Object? capturedAt = freezed,Object? gatewayFeePaise = freezed,Object? gatewayTaxPaise = freezed,}) {
  return _then(Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,shareId: freezed == shareId ? _self.shareId : shareId // ignore: cast_nullable_to_non_nullable
as String?,gateway: null == gateway ? _self.gateway : gateway // ignore: cast_nullable_to_non_nullable
as String,gatewayOrderId: null == gatewayOrderId ? _self.gatewayOrderId : gatewayOrderId // ignore: cast_nullable_to_non_nullable
as String,gatewayPaymentId: freezed == gatewayPaymentId ? _self.gatewayPaymentId : gatewayPaymentId // ignore: cast_nullable_to_non_nullable
as String?,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethodType?,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentStatus,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,capturedAt: freezed == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,gatewayFeePaise: freezed == gatewayFeePaise ? _self.gatewayFeePaise : gatewayFeePaise // ignore: cast_nullable_to_non_nullable
as int?,gatewayTaxPaise: freezed == gatewayTaxPaise ? _self.gatewayTaxPaise : gatewayTaxPaise // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Payment].
extension PaymentPatterns on Payment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payment value)  $default,){
final _that = this;
switch (_that) {
case _Payment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payment value)?  $default,){
final _that = this;
switch (_that) {
case _Payment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? shareId,  String gateway,  String gatewayOrderId,  String? gatewayPaymentId,  PaymentMethodType? method,  int amountPaise,  PaymentStatus status,  String? failureReason,  DateTime createdAt,  DateTime? capturedAt,  int? gatewayFeePaise,  int? gatewayTaxPaise)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.bookingId,_that.shareId,_that.gateway,_that.gatewayOrderId,_that.gatewayPaymentId,_that.method,_that.amountPaise,_that.status,_that.failureReason,_that.createdAt,_that.capturedAt,_that.gatewayFeePaise,_that.gatewayTaxPaise);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? shareId,  String gateway,  String gatewayOrderId,  String? gatewayPaymentId,  PaymentMethodType? method,  int amountPaise,  PaymentStatus status,  String? failureReason,  DateTime createdAt,  DateTime? capturedAt,  int? gatewayFeePaise,  int? gatewayTaxPaise)  $default,) {final _that = this;
switch (_that) {
case _Payment():
return $default(_that.id,_that.bookingId,_that.shareId,_that.gateway,_that.gatewayOrderId,_that.gatewayPaymentId,_that.method,_that.amountPaise,_that.status,_that.failureReason,_that.createdAt,_that.capturedAt,_that.gatewayFeePaise,_that.gatewayTaxPaise);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingId,  String? shareId,  String gateway,  String gatewayOrderId,  String? gatewayPaymentId,  PaymentMethodType? method,  int amountPaise,  PaymentStatus status,  String? failureReason,  DateTime createdAt,  DateTime? capturedAt,  int? gatewayFeePaise,  int? gatewayTaxPaise)?  $default,) {final _that = this;
switch (_that) {
case _Payment() when $default != null:
return $default(_that.id,_that.bookingId,_that.shareId,_that.gateway,_that.gatewayOrderId,_that.gatewayPaymentId,_that.method,_that.amountPaise,_that.status,_that.failureReason,_that.createdAt,_that.capturedAt,_that.gatewayFeePaise,_that.gatewayTaxPaise);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Payment extends Payment {
  const _Payment({required this.id, required this.bookingId, this.shareId, this.gateway = 'razorpay', required this.gatewayOrderId, this.gatewayPaymentId, this.method, required this.amountPaise, this.status = PaymentStatus.created, this.failureReason, required this.createdAt, this.capturedAt, this.gatewayFeePaise, this.gatewayTaxPaise}): super._();
  factory _Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);

@override final  String id;
@override final  String bookingId;
@override final  String? shareId;
@override@JsonKey() final  String gateway;
@override final  String gatewayOrderId;
@override final  String? gatewayPaymentId;
@override final  PaymentMethodType? method;
@override final  int amountPaise;
@override@JsonKey() final  PaymentStatus status;
@override final  String? failureReason;
@override final  DateTime createdAt;
@override final  DateTime? capturedAt;
@override final  int? gatewayFeePaise;
@override final  int? gatewayTaxPaise;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentCopyWith<_Payment> get copyWith => __$PaymentCopyWithImpl<_Payment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payment&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.shareId, shareId) || other.shareId == shareId)&&(identical(other.gateway, gateway) || other.gateway == gateway)&&(identical(other.gatewayOrderId, gatewayOrderId) || other.gatewayOrderId == gatewayOrderId)&&(identical(other.gatewayPaymentId, gatewayPaymentId) || other.gatewayPaymentId == gatewayPaymentId)&&(identical(other.method, method) || other.method == method)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.status, status) || other.status == status)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.capturedAt, capturedAt) || other.capturedAt == capturedAt)&&(identical(other.gatewayFeePaise, gatewayFeePaise) || other.gatewayFeePaise == gatewayFeePaise)&&(identical(other.gatewayTaxPaise, gatewayTaxPaise) || other.gatewayTaxPaise == gatewayTaxPaise));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingId,shareId,gateway,gatewayOrderId,gatewayPaymentId,method,amountPaise,status,failureReason,createdAt,capturedAt,gatewayFeePaise,gatewayTaxPaise);
}

@override
String toString() {
    return 'Payment(id: $id, bookingId: $bookingId, shareId: $shareId, gateway: $gateway, gatewayOrderId: $gatewayOrderId, gatewayPaymentId: $gatewayPaymentId, method: $method, amountPaise: $amountPaise, status: $status, failureReason: $failureReason, createdAt: $createdAt, capturedAt: $capturedAt, gatewayFeePaise: $gatewayFeePaise, gatewayTaxPaise: $gatewayTaxPaise)';
}


}

/// @nodoc
abstract mixin class _$PaymentCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory _$PaymentCopyWith(_Payment value, $Res Function(_Payment) _then) = __$PaymentCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingId, String? shareId, String gateway, String gatewayOrderId, String? gatewayPaymentId, PaymentMethodType? method, int amountPaise, PaymentStatus status, String? failureReason, DateTime createdAt, DateTime? capturedAt, int? gatewayFeePaise, int? gatewayTaxPaise
});




}
/// @nodoc
class __$PaymentCopyWithImpl<$Res>
    implements _$PaymentCopyWith<$Res> {
  __$PaymentCopyWithImpl(this._self, this._then);

  final _Payment _self;
  final $Res Function(_Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingId = null,Object? shareId = freezed,Object? gateway = null,Object? gatewayOrderId = null,Object? gatewayPaymentId = freezed,Object? method = freezed,Object? amountPaise = null,Object? status = null,Object? failureReason = freezed,Object? createdAt = null,Object? capturedAt = freezed,Object? gatewayFeePaise = freezed,Object? gatewayTaxPaise = freezed,}) {
  return _then(_Payment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,shareId: freezed == shareId ? _self.shareId : shareId // ignore: cast_nullable_to_non_nullable
as String?,gateway: null == gateway ? _self.gateway : gateway // ignore: cast_nullable_to_non_nullable
as String,gatewayOrderId: null == gatewayOrderId ? _self.gatewayOrderId : gatewayOrderId // ignore: cast_nullable_to_non_nullable
as String,gatewayPaymentId: freezed == gatewayPaymentId ? _self.gatewayPaymentId : gatewayPaymentId // ignore: cast_nullable_to_non_nullable
as String?,method: freezed == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethodType?,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentStatus,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,capturedAt: freezed == capturedAt ? _self.capturedAt : capturedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,gatewayFeePaise: freezed == gatewayFeePaise ? _self.gatewayFeePaise : gatewayFeePaise // ignore: cast_nullable_to_non_nullable
as int?,gatewayTaxPaise: freezed == gatewayTaxPaise ? _self.gatewayTaxPaise : gatewayTaxPaise // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
