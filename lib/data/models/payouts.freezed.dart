// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payouts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Payout {

 String get id; String get hostId; String get bookingId; int get amountPaise; PayoutStatus get status; DateTime get releaseAt; String? get gatewayTransferId; DateTime? get paidAt; List<String> get approvedBy;
/// Create a copy of Payout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayoutCopyWith<Payout> get copyWith => _$PayoutCopyWithImpl<Payout>(this as Payout, _$identity);

  /// Serializes this Payout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Payout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payout&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.releaseAt, _this.releaseAt) || other.releaseAt == _this.releaseAt)&&(identical(other.gatewayTransferId, _this.gatewayTransferId) || other.gatewayTransferId == _this.gatewayTransferId)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&const DeepCollectionEquality().equals(other.approvedBy, _this.approvedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Payout;
  return Object.hash(runtimeType,_this.id,_this.hostId,_this.bookingId,_this.amountPaise,_this.status,_this.releaseAt,_this.gatewayTransferId,_this.paidAt,const DeepCollectionEquality().hash(_this.approvedBy));
}

@override
String toString() {
  final _this = this as Payout;
  return 'Payout(id: ${_this.id}, hostId: ${_this.hostId}, bookingId: ${_this.bookingId}, amountPaise: ${_this.amountPaise}, status: ${_this.status}, releaseAt: ${_this.releaseAt}, gatewayTransferId: ${_this.gatewayTransferId}, paidAt: ${_this.paidAt}, approvedBy: ${_this.approvedBy})';
}


}

/// @nodoc
abstract mixin class $PayoutCopyWith<$Res>  {
  factory $PayoutCopyWith(Payout value, $Res Function(Payout) _then) = _$PayoutCopyWithImpl;
@useResult
$Res call({
 String id, String hostId, String bookingId, int amountPaise, PayoutStatus status, DateTime releaseAt, String? gatewayTransferId, DateTime? paidAt, List<String> approvedBy
});




}
/// @nodoc
class _$PayoutCopyWithImpl<$Res>
    implements $PayoutCopyWith<$Res> {
  _$PayoutCopyWithImpl(this._self, this._then);

  final Payout _self;
  final $Res Function(Payout) _then;

/// Create a copy of Payout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? hostId = null,Object? bookingId = null,Object? amountPaise = null,Object? status = null,Object? releaseAt = null,Object? gatewayTransferId = freezed,Object? paidAt = freezed,Object? approvedBy = null,}) {
  return _then(Payout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayoutStatus,releaseAt: null == releaseAt ? _self.releaseAt : releaseAt // ignore: cast_nullable_to_non_nullable
as DateTime,gatewayTransferId: freezed == gatewayTransferId ? _self.gatewayTransferId : gatewayTransferId // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedBy: null == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Payout].
extension PayoutPatterns on Payout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payout value)  $default,){
final _that = this;
switch (_that) {
case _Payout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payout value)?  $default,){
final _that = this;
switch (_that) {
case _Payout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String hostId,  String bookingId,  int amountPaise,  PayoutStatus status,  DateTime releaseAt,  String? gatewayTransferId,  DateTime? paidAt,  List<String> approvedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payout() when $default != null:
return $default(_that.id,_that.hostId,_that.bookingId,_that.amountPaise,_that.status,_that.releaseAt,_that.gatewayTransferId,_that.paidAt,_that.approvedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String hostId,  String bookingId,  int amountPaise,  PayoutStatus status,  DateTime releaseAt,  String? gatewayTransferId,  DateTime? paidAt,  List<String> approvedBy)  $default,) {final _that = this;
switch (_that) {
case _Payout():
return $default(_that.id,_that.hostId,_that.bookingId,_that.amountPaise,_that.status,_that.releaseAt,_that.gatewayTransferId,_that.paidAt,_that.approvedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String hostId,  String bookingId,  int amountPaise,  PayoutStatus status,  DateTime releaseAt,  String? gatewayTransferId,  DateTime? paidAt,  List<String> approvedBy)?  $default,) {final _that = this;
switch (_that) {
case _Payout() when $default != null:
return $default(_that.id,_that.hostId,_that.bookingId,_that.amountPaise,_that.status,_that.releaseAt,_that.gatewayTransferId,_that.paidAt,_that.approvedBy);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Payout extends Payout {
  const _Payout({required this.id, required this.hostId, required this.bookingId, required this.amountPaise, this.status = PayoutStatus.onHold, required this.releaseAt, this.gatewayTransferId, this.paidAt,  List<String> approvedBy = const <String>[]}): _approvedBy = approvedBy,super._();
  factory _Payout.fromJson(Map<String, dynamic> json) => _$PayoutFromJson(json);

@override final  String id;
@override final  String hostId;
@override final  String bookingId;
@override final  int amountPaise;
@override@JsonKey() final  PayoutStatus status;
@override final  DateTime releaseAt;
@override final  String? gatewayTransferId;
@override final  DateTime? paidAt;
 final  List<String> _approvedBy;
@override@JsonKey() List<String> get approvedBy {
  if (_approvedBy is EqualUnmodifiableListView) return _approvedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_approvedBy);
}


/// Create a copy of Payout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayoutCopyWith<_Payout> get copyWith => __$PayoutCopyWithImpl<_Payout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payout&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.status, status) || other.status == status)&&(identical(other.releaseAt, releaseAt) || other.releaseAt == releaseAt)&&(identical(other.gatewayTransferId, gatewayTransferId) || other.gatewayTransferId == gatewayTransferId)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&const DeepCollectionEquality().equals(other.approvedBy, _approvedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,hostId,bookingId,amountPaise,status,releaseAt,gatewayTransferId,paidAt,const DeepCollectionEquality().hash(_approvedBy));
}

@override
String toString() {
    return 'Payout(id: $id, hostId: $hostId, bookingId: $bookingId, amountPaise: $amountPaise, status: $status, releaseAt: $releaseAt, gatewayTransferId: $gatewayTransferId, paidAt: $paidAt, approvedBy: $approvedBy)';
}


}

/// @nodoc
abstract mixin class _$PayoutCopyWith<$Res> implements $PayoutCopyWith<$Res> {
  factory _$PayoutCopyWith(_Payout value, $Res Function(_Payout) _then) = __$PayoutCopyWithImpl;
@override @useResult
$Res call({
 String id, String hostId, String bookingId, int amountPaise, PayoutStatus status, DateTime releaseAt, String? gatewayTransferId, DateTime? paidAt, List<String> approvedBy
});




}
/// @nodoc
class __$PayoutCopyWithImpl<$Res>
    implements _$PayoutCopyWith<$Res> {
  __$PayoutCopyWithImpl(this._self, this._then);

  final _Payout _self;
  final $Res Function(_Payout) _then;

/// Create a copy of Payout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hostId = null,Object? bookingId = null,Object? amountPaise = null,Object? status = null,Object? releaseAt = null,Object? gatewayTransferId = freezed,Object? paidAt = freezed,Object? approvedBy = null,}) {
  return _then(_Payout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PayoutStatus,releaseAt: null == releaseAt ? _self.releaseAt : releaseAt // ignore: cast_nullable_to_non_nullable
as DateTime,gatewayTransferId: freezed == gatewayTransferId ? _self.gatewayTransferId : gatewayTransferId // ignore: cast_nullable_to_non_nullable
as String?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvedBy: null == approvedBy ? _self._approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
