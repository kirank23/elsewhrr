// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_shares.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaymentShare {

 String get id; String get bookingId; String? get payerUserId; String get payerName; int get amountPaise; int get creditsUsedPaise; ShareStatus get status; String? get paymentLinkUrl; DateTime? get paidAt; DateTime? get reminderSentAt;
/// Create a copy of PaymentShare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentShareCopyWith<PaymentShare> get copyWith => _$PaymentShareCopyWithImpl<PaymentShare>(this as PaymentShare, _$identity);

  /// Serializes this PaymentShare to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaymentShare;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentShare&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.payerUserId, _this.payerUserId) || other.payerUserId == _this.payerUserId)&&(identical(other.payerName, _this.payerName) || other.payerName == _this.payerName)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.creditsUsedPaise, _this.creditsUsedPaise) || other.creditsUsedPaise == _this.creditsUsedPaise)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paymentLinkUrl, _this.paymentLinkUrl) || other.paymentLinkUrl == _this.paymentLinkUrl)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.reminderSentAt, _this.reminderSentAt) || other.reminderSentAt == _this.reminderSentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentShare;
  return Object.hash(runtimeType,_this.id,_this.bookingId,_this.payerUserId,_this.payerName,_this.amountPaise,_this.creditsUsedPaise,_this.status,_this.paymentLinkUrl,_this.paidAt,_this.reminderSentAt);
}

@override
String toString() {
  final _this = this as PaymentShare;
  return 'PaymentShare(id: ${_this.id}, bookingId: ${_this.bookingId}, payerUserId: ${_this.payerUserId}, payerName: ${_this.payerName}, amountPaise: ${_this.amountPaise}, creditsUsedPaise: ${_this.creditsUsedPaise}, status: ${_this.status}, paymentLinkUrl: ${_this.paymentLinkUrl}, paidAt: ${_this.paidAt}, reminderSentAt: ${_this.reminderSentAt})';
}


}

/// @nodoc
abstract mixin class $PaymentShareCopyWith<$Res>  {
  factory $PaymentShareCopyWith(PaymentShare value, $Res Function(PaymentShare) _then) = _$PaymentShareCopyWithImpl;
@useResult
$Res call({
 String id, String bookingId, String? payerUserId, String payerName, int amountPaise, int creditsUsedPaise, ShareStatus status, String? paymentLinkUrl, DateTime? paidAt, DateTime? reminderSentAt
});




}
/// @nodoc
class _$PaymentShareCopyWithImpl<$Res>
    implements $PaymentShareCopyWith<$Res> {
  _$PaymentShareCopyWithImpl(this._self, this._then);

  final PaymentShare _self;
  final $Res Function(PaymentShare) _then;

/// Create a copy of PaymentShare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingId = null,Object? payerUserId = freezed,Object? payerName = null,Object? amountPaise = null,Object? creditsUsedPaise = null,Object? status = null,Object? paymentLinkUrl = freezed,Object? paidAt = freezed,Object? reminderSentAt = freezed,}) {
  return _then(PaymentShare(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,payerUserId: freezed == payerUserId ? _self.payerUserId : payerUserId // ignore: cast_nullable_to_non_nullable
as String?,payerName: null == payerName ? _self.payerName : payerName // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,creditsUsedPaise: null == creditsUsedPaise ? _self.creditsUsedPaise : creditsUsedPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShareStatus,paymentLinkUrl: freezed == paymentLinkUrl ? _self.paymentLinkUrl : paymentLinkUrl // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderSentAt: freezed == reminderSentAt ? _self.reminderSentAt : reminderSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentShare].
extension PaymentSharePatterns on PaymentShare {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentShare value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentShare() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentShare value)  $default,){
final _that = this;
switch (_that) {
case _PaymentShare():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentShare value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentShare() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? payerUserId,  String payerName,  int amountPaise,  int creditsUsedPaise,  ShareStatus status,  String? paymentLinkUrl,  DateTime? paidAt,  DateTime? reminderSentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentShare() when $default != null:
return $default(_that.id,_that.bookingId,_that.payerUserId,_that.payerName,_that.amountPaise,_that.creditsUsedPaise,_that.status,_that.paymentLinkUrl,_that.paidAt,_that.reminderSentAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? payerUserId,  String payerName,  int amountPaise,  int creditsUsedPaise,  ShareStatus status,  String? paymentLinkUrl,  DateTime? paidAt,  DateTime? reminderSentAt)  $default,) {final _that = this;
switch (_that) {
case _PaymentShare():
return $default(_that.id,_that.bookingId,_that.payerUserId,_that.payerName,_that.amountPaise,_that.creditsUsedPaise,_that.status,_that.paymentLinkUrl,_that.paidAt,_that.reminderSentAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingId,  String? payerUserId,  String payerName,  int amountPaise,  int creditsUsedPaise,  ShareStatus status,  String? paymentLinkUrl,  DateTime? paidAt,  DateTime? reminderSentAt)?  $default,) {final _that = this;
switch (_that) {
case _PaymentShare() when $default != null:
return $default(_that.id,_that.bookingId,_that.payerUserId,_that.payerName,_that.amountPaise,_that.creditsUsedPaise,_that.status,_that.paymentLinkUrl,_that.paidAt,_that.reminderSentAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PaymentShare extends PaymentShare {
  const _PaymentShare({required this.id, required this.bookingId, this.payerUserId, required this.payerName, required this.amountPaise, this.creditsUsedPaise = 0, this.status = ShareStatus.pending, this.paymentLinkUrl, this.paidAt, this.reminderSentAt}): super._();
  factory _PaymentShare.fromJson(Map<String, dynamic> json) => _$PaymentShareFromJson(json);

@override final  String id;
@override final  String bookingId;
@override final  String? payerUserId;
@override final  String payerName;
@override final  int amountPaise;
@override@JsonKey() final  int creditsUsedPaise;
@override@JsonKey() final  ShareStatus status;
@override final  String? paymentLinkUrl;
@override final  DateTime? paidAt;
@override final  DateTime? reminderSentAt;

/// Create a copy of PaymentShare
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentShareCopyWith<_PaymentShare> get copyWith => __$PaymentShareCopyWithImpl<_PaymentShare>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentShareToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentShare&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.payerUserId, payerUserId) || other.payerUserId == payerUserId)&&(identical(other.payerName, payerName) || other.payerName == payerName)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.creditsUsedPaise, creditsUsedPaise) || other.creditsUsedPaise == creditsUsedPaise)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentLinkUrl, paymentLinkUrl) || other.paymentLinkUrl == paymentLinkUrl)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.reminderSentAt, reminderSentAt) || other.reminderSentAt == reminderSentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingId,payerUserId,payerName,amountPaise,creditsUsedPaise,status,paymentLinkUrl,paidAt,reminderSentAt);
}

@override
String toString() {
    return 'PaymentShare(id: $id, bookingId: $bookingId, payerUserId: $payerUserId, payerName: $payerName, amountPaise: $amountPaise, creditsUsedPaise: $creditsUsedPaise, status: $status, paymentLinkUrl: $paymentLinkUrl, paidAt: $paidAt, reminderSentAt: $reminderSentAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentShareCopyWith<$Res> implements $PaymentShareCopyWith<$Res> {
  factory _$PaymentShareCopyWith(_PaymentShare value, $Res Function(_PaymentShare) _then) = __$PaymentShareCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingId, String? payerUserId, String payerName, int amountPaise, int creditsUsedPaise, ShareStatus status, String? paymentLinkUrl, DateTime? paidAt, DateTime? reminderSentAt
});




}
/// @nodoc
class __$PaymentShareCopyWithImpl<$Res>
    implements _$PaymentShareCopyWith<$Res> {
  __$PaymentShareCopyWithImpl(this._self, this._then);

  final _PaymentShare _self;
  final $Res Function(_PaymentShare) _then;

/// Create a copy of PaymentShare
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingId = null,Object? payerUserId = freezed,Object? payerName = null,Object? amountPaise = null,Object? creditsUsedPaise = null,Object? status = null,Object? paymentLinkUrl = freezed,Object? paidAt = freezed,Object? reminderSentAt = freezed,}) {
  return _then(_PaymentShare(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,payerUserId: freezed == payerUserId ? _self.payerUserId : payerUserId // ignore: cast_nullable_to_non_nullable
as String?,payerName: null == payerName ? _self.payerName : payerName // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,creditsUsedPaise: null == creditsUsedPaise ? _self.creditsUsedPaise : creditsUsedPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShareStatus,paymentLinkUrl: freezed == paymentLinkUrl ? _self.paymentLinkUrl : paymentLinkUrl // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderSentAt: freezed == reminderSentAt ? _self.reminderSentAt : reminderSentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
