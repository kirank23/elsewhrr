// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bookings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Booking {

 String get id; String get code; String get userId; String get slotId; String get experienceId; String get hostId; int get guests; int get seatPricePaise; bool get isDeal; int get subtotalPaise; String? get promoCodeId; int get promoDiscountPaise; FundedBy? get promoFundedBy; int get totalPaise; int get creditsUsedPaise; int get commissionBasePaise; int get commissionRateBps; CommissionScope get commissionRule; String get commissionVersionId; int get commissionPaise; int get hostSharePaise; int get cancellationHours; bool get allowCancellation; bool get allowDateChange; bool get whatsappReminder; bool get viaHostLink; bool get isSplit; DateTime? get holdExpiresAt; BookingStatus get status; DateTime? get cancelledAt; String? get cancelReason; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingCopyWith<Booking> get copyWith => _$BookingCopyWithImpl<Booking>(this as Booking, _$identity);

  /// Serializes this Booking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Booking;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Booking&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.slotId, _this.slotId) || other.slotId == _this.slotId)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.guests, _this.guests) || other.guests == _this.guests)&&(identical(other.seatPricePaise, _this.seatPricePaise) || other.seatPricePaise == _this.seatPricePaise)&&(identical(other.isDeal, _this.isDeal) || other.isDeal == _this.isDeal)&&(identical(other.subtotalPaise, _this.subtotalPaise) || other.subtotalPaise == _this.subtotalPaise)&&(identical(other.promoCodeId, _this.promoCodeId) || other.promoCodeId == _this.promoCodeId)&&(identical(other.promoDiscountPaise, _this.promoDiscountPaise) || other.promoDiscountPaise == _this.promoDiscountPaise)&&(identical(other.promoFundedBy, _this.promoFundedBy) || other.promoFundedBy == _this.promoFundedBy)&&(identical(other.totalPaise, _this.totalPaise) || other.totalPaise == _this.totalPaise)&&(identical(other.creditsUsedPaise, _this.creditsUsedPaise) || other.creditsUsedPaise == _this.creditsUsedPaise)&&(identical(other.commissionBasePaise, _this.commissionBasePaise) || other.commissionBasePaise == _this.commissionBasePaise)&&(identical(other.commissionRateBps, _this.commissionRateBps) || other.commissionRateBps == _this.commissionRateBps)&&(identical(other.commissionRule, _this.commissionRule) || other.commissionRule == _this.commissionRule)&&(identical(other.commissionVersionId, _this.commissionVersionId) || other.commissionVersionId == _this.commissionVersionId)&&(identical(other.commissionPaise, _this.commissionPaise) || other.commissionPaise == _this.commissionPaise)&&(identical(other.hostSharePaise, _this.hostSharePaise) || other.hostSharePaise == _this.hostSharePaise)&&(identical(other.cancellationHours, _this.cancellationHours) || other.cancellationHours == _this.cancellationHours)&&(identical(other.allowCancellation, _this.allowCancellation) || other.allowCancellation == _this.allowCancellation)&&(identical(other.allowDateChange, _this.allowDateChange) || other.allowDateChange == _this.allowDateChange)&&(identical(other.whatsappReminder, _this.whatsappReminder) || other.whatsappReminder == _this.whatsappReminder)&&(identical(other.viaHostLink, _this.viaHostLink) || other.viaHostLink == _this.viaHostLink)&&(identical(other.isSplit, _this.isSplit) || other.isSplit == _this.isSplit)&&(identical(other.holdExpiresAt, _this.holdExpiresAt) || other.holdExpiresAt == _this.holdExpiresAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.cancelledAt, _this.cancelledAt) || other.cancelledAt == _this.cancelledAt)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Booking;
  return Object.hashAll([runtimeType,_this.id,_this.code,_this.userId,_this.slotId,_this.experienceId,_this.hostId,_this.guests,_this.seatPricePaise,_this.isDeal,_this.subtotalPaise,_this.promoCodeId,_this.promoDiscountPaise,_this.promoFundedBy,_this.totalPaise,_this.creditsUsedPaise,_this.commissionBasePaise,_this.commissionRateBps,_this.commissionRule,_this.commissionVersionId,_this.commissionPaise,_this.hostSharePaise,_this.cancellationHours,_this.allowCancellation,_this.allowDateChange,_this.whatsappReminder,_this.viaHostLink,_this.isSplit,_this.holdExpiresAt,_this.status,_this.cancelledAt,_this.cancelReason,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as Booking;
  return 'Booking(id: ${_this.id}, code: ${_this.code}, userId: ${_this.userId}, slotId: ${_this.slotId}, experienceId: ${_this.experienceId}, hostId: ${_this.hostId}, guests: ${_this.guests}, seatPricePaise: ${_this.seatPricePaise}, isDeal: ${_this.isDeal}, subtotalPaise: ${_this.subtotalPaise}, promoCodeId: ${_this.promoCodeId}, promoDiscountPaise: ${_this.promoDiscountPaise}, promoFundedBy: ${_this.promoFundedBy}, totalPaise: ${_this.totalPaise}, creditsUsedPaise: ${_this.creditsUsedPaise}, commissionBasePaise: ${_this.commissionBasePaise}, commissionRateBps: ${_this.commissionRateBps}, commissionRule: ${_this.commissionRule}, commissionVersionId: ${_this.commissionVersionId}, commissionPaise: ${_this.commissionPaise}, hostSharePaise: ${_this.hostSharePaise}, cancellationHours: ${_this.cancellationHours}, allowCancellation: ${_this.allowCancellation}, allowDateChange: ${_this.allowDateChange}, whatsappReminder: ${_this.whatsappReminder}, viaHostLink: ${_this.viaHostLink}, isSplit: ${_this.isSplit}, holdExpiresAt: ${_this.holdExpiresAt}, status: ${_this.status}, cancelledAt: ${_this.cancelledAt}, cancelReason: ${_this.cancelReason}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $BookingCopyWith<$Res>  {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) _then) = _$BookingCopyWithImpl;
@useResult
$Res call({
 String id, String code, String userId, String slotId, String experienceId, String hostId, int guests, int seatPricePaise, bool isDeal, int subtotalPaise, String? promoCodeId, int promoDiscountPaise, FundedBy? promoFundedBy, int totalPaise, int creditsUsedPaise, int commissionBasePaise, int commissionRateBps, CommissionScope commissionRule, String commissionVersionId, int commissionPaise, int hostSharePaise, int cancellationHours, bool allowCancellation, bool allowDateChange, bool whatsappReminder, bool viaHostLink, bool isSplit, DateTime? holdExpiresAt, BookingStatus status, DateTime? cancelledAt, String? cancelReason, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$BookingCopyWithImpl<$Res>
    implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._self, this._then);

  final Booking _self;
  final $Res Function(Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? userId = null,Object? slotId = null,Object? experienceId = null,Object? hostId = null,Object? guests = null,Object? seatPricePaise = null,Object? isDeal = null,Object? subtotalPaise = null,Object? promoCodeId = freezed,Object? promoDiscountPaise = null,Object? promoFundedBy = freezed,Object? totalPaise = null,Object? creditsUsedPaise = null,Object? commissionBasePaise = null,Object? commissionRateBps = null,Object? commissionRule = null,Object? commissionVersionId = null,Object? commissionPaise = null,Object? hostSharePaise = null,Object? cancellationHours = null,Object? allowCancellation = null,Object? allowDateChange = null,Object? whatsappReminder = null,Object? viaHostLink = null,Object? isSplit = null,Object? holdExpiresAt = freezed,Object? status = null,Object? cancelledAt = freezed,Object? cancelReason = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,guests: null == guests ? _self.guests : guests // ignore: cast_nullable_to_non_nullable
as int,seatPricePaise: null == seatPricePaise ? _self.seatPricePaise : seatPricePaise // ignore: cast_nullable_to_non_nullable
as int,isDeal: null == isDeal ? _self.isDeal : isDeal // ignore: cast_nullable_to_non_nullable
as bool,subtotalPaise: null == subtotalPaise ? _self.subtotalPaise : subtotalPaise // ignore: cast_nullable_to_non_nullable
as int,promoCodeId: freezed == promoCodeId ? _self.promoCodeId : promoCodeId // ignore: cast_nullable_to_non_nullable
as String?,promoDiscountPaise: null == promoDiscountPaise ? _self.promoDiscountPaise : promoDiscountPaise // ignore: cast_nullable_to_non_nullable
as int,promoFundedBy: freezed == promoFundedBy ? _self.promoFundedBy : promoFundedBy // ignore: cast_nullable_to_non_nullable
as FundedBy?,totalPaise: null == totalPaise ? _self.totalPaise : totalPaise // ignore: cast_nullable_to_non_nullable
as int,creditsUsedPaise: null == creditsUsedPaise ? _self.creditsUsedPaise : creditsUsedPaise // ignore: cast_nullable_to_non_nullable
as int,commissionBasePaise: null == commissionBasePaise ? _self.commissionBasePaise : commissionBasePaise // ignore: cast_nullable_to_non_nullable
as int,commissionRateBps: null == commissionRateBps ? _self.commissionRateBps : commissionRateBps // ignore: cast_nullable_to_non_nullable
as int,commissionRule: null == commissionRule ? _self.commissionRule : commissionRule // ignore: cast_nullable_to_non_nullable
as CommissionScope,commissionVersionId: null == commissionVersionId ? _self.commissionVersionId : commissionVersionId // ignore: cast_nullable_to_non_nullable
as String,commissionPaise: null == commissionPaise ? _self.commissionPaise : commissionPaise // ignore: cast_nullable_to_non_nullable
as int,hostSharePaise: null == hostSharePaise ? _self.hostSharePaise : hostSharePaise // ignore: cast_nullable_to_non_nullable
as int,cancellationHours: null == cancellationHours ? _self.cancellationHours : cancellationHours // ignore: cast_nullable_to_non_nullable
as int,allowCancellation: null == allowCancellation ? _self.allowCancellation : allowCancellation // ignore: cast_nullable_to_non_nullable
as bool,allowDateChange: null == allowDateChange ? _self.allowDateChange : allowDateChange // ignore: cast_nullable_to_non_nullable
as bool,whatsappReminder: null == whatsappReminder ? _self.whatsappReminder : whatsappReminder // ignore: cast_nullable_to_non_nullable
as bool,viaHostLink: null == viaHostLink ? _self.viaHostLink : viaHostLink // ignore: cast_nullable_to_non_nullable
as bool,isSplit: null == isSplit ? _self.isSplit : isSplit // ignore: cast_nullable_to_non_nullable
as bool,holdExpiresAt: freezed == holdExpiresAt ? _self.holdExpiresAt : holdExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Booking].
extension BookingPatterns on Booking {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Booking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Booking value)  $default,){
final _that = this;
switch (_that) {
case _Booking():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Booking value)?  $default,){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String userId,  String slotId,  String experienceId,  String hostId,  int guests,  int seatPricePaise,  bool isDeal,  int subtotalPaise,  String? promoCodeId,  int promoDiscountPaise,  FundedBy? promoFundedBy,  int totalPaise,  int creditsUsedPaise,  int commissionBasePaise,  int commissionRateBps,  CommissionScope commissionRule,  String commissionVersionId,  int commissionPaise,  int hostSharePaise,  int cancellationHours,  bool allowCancellation,  bool allowDateChange,  bool whatsappReminder,  bool viaHostLink,  bool isSplit,  DateTime? holdExpiresAt,  BookingStatus status,  DateTime? cancelledAt,  String? cancelReason,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.code,_that.userId,_that.slotId,_that.experienceId,_that.hostId,_that.guests,_that.seatPricePaise,_that.isDeal,_that.subtotalPaise,_that.promoCodeId,_that.promoDiscountPaise,_that.promoFundedBy,_that.totalPaise,_that.creditsUsedPaise,_that.commissionBasePaise,_that.commissionRateBps,_that.commissionRule,_that.commissionVersionId,_that.commissionPaise,_that.hostSharePaise,_that.cancellationHours,_that.allowCancellation,_that.allowDateChange,_that.whatsappReminder,_that.viaHostLink,_that.isSplit,_that.holdExpiresAt,_that.status,_that.cancelledAt,_that.cancelReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String userId,  String slotId,  String experienceId,  String hostId,  int guests,  int seatPricePaise,  bool isDeal,  int subtotalPaise,  String? promoCodeId,  int promoDiscountPaise,  FundedBy? promoFundedBy,  int totalPaise,  int creditsUsedPaise,  int commissionBasePaise,  int commissionRateBps,  CommissionScope commissionRule,  String commissionVersionId,  int commissionPaise,  int hostSharePaise,  int cancellationHours,  bool allowCancellation,  bool allowDateChange,  bool whatsappReminder,  bool viaHostLink,  bool isSplit,  DateTime? holdExpiresAt,  BookingStatus status,  DateTime? cancelledAt,  String? cancelReason,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Booking():
return $default(_that.id,_that.code,_that.userId,_that.slotId,_that.experienceId,_that.hostId,_that.guests,_that.seatPricePaise,_that.isDeal,_that.subtotalPaise,_that.promoCodeId,_that.promoDiscountPaise,_that.promoFundedBy,_that.totalPaise,_that.creditsUsedPaise,_that.commissionBasePaise,_that.commissionRateBps,_that.commissionRule,_that.commissionVersionId,_that.commissionPaise,_that.hostSharePaise,_that.cancellationHours,_that.allowCancellation,_that.allowDateChange,_that.whatsappReminder,_that.viaHostLink,_that.isSplit,_that.holdExpiresAt,_that.status,_that.cancelledAt,_that.cancelReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String userId,  String slotId,  String experienceId,  String hostId,  int guests,  int seatPricePaise,  bool isDeal,  int subtotalPaise,  String? promoCodeId,  int promoDiscountPaise,  FundedBy? promoFundedBy,  int totalPaise,  int creditsUsedPaise,  int commissionBasePaise,  int commissionRateBps,  CommissionScope commissionRule,  String commissionVersionId,  int commissionPaise,  int hostSharePaise,  int cancellationHours,  bool allowCancellation,  bool allowDateChange,  bool whatsappReminder,  bool viaHostLink,  bool isSplit,  DateTime? holdExpiresAt,  BookingStatus status,  DateTime? cancelledAt,  String? cancelReason,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.code,_that.userId,_that.slotId,_that.experienceId,_that.hostId,_that.guests,_that.seatPricePaise,_that.isDeal,_that.subtotalPaise,_that.promoCodeId,_that.promoDiscountPaise,_that.promoFundedBy,_that.totalPaise,_that.creditsUsedPaise,_that.commissionBasePaise,_that.commissionRateBps,_that.commissionRule,_that.commissionVersionId,_that.commissionPaise,_that.hostSharePaise,_that.cancellationHours,_that.allowCancellation,_that.allowDateChange,_that.whatsappReminder,_that.viaHostLink,_that.isSplit,_that.holdExpiresAt,_that.status,_that.cancelledAt,_that.cancelReason,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Booking extends Booking {
  const _Booking({required this.id, required this.code, required this.userId, required this.slotId, required this.experienceId, required this.hostId, required this.guests, required this.seatPricePaise, this.isDeal = false, required this.subtotalPaise, this.promoCodeId, this.promoDiscountPaise = 0, this.promoFundedBy, required this.totalPaise, this.creditsUsedPaise = 0, required this.commissionBasePaise, required this.commissionRateBps, required this.commissionRule, required this.commissionVersionId, required this.commissionPaise, required this.hostSharePaise, this.cancellationHours = 24, this.allowCancellation = true, this.allowDateChange = true, this.whatsappReminder = false, this.viaHostLink = false, this.isSplit = false, this.holdExpiresAt, this.status = BookingStatus.pendingPayment, this.cancelledAt, this.cancelReason, required this.createdAt, required this.updatedAt}): super._();
  factory _Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);

@override final  String id;
@override final  String code;
@override final  String userId;
@override final  String slotId;
@override final  String experienceId;
@override final  String hostId;
@override final  int guests;
@override final  int seatPricePaise;
@override@JsonKey() final  bool isDeal;
@override final  int subtotalPaise;
@override final  String? promoCodeId;
@override@JsonKey() final  int promoDiscountPaise;
@override final  FundedBy? promoFundedBy;
@override final  int totalPaise;
@override@JsonKey() final  int creditsUsedPaise;
@override final  int commissionBasePaise;
@override final  int commissionRateBps;
@override final  CommissionScope commissionRule;
@override final  String commissionVersionId;
@override final  int commissionPaise;
@override final  int hostSharePaise;
@override@JsonKey() final  int cancellationHours;
@override@JsonKey() final  bool allowCancellation;
@override@JsonKey() final  bool allowDateChange;
@override@JsonKey() final  bool whatsappReminder;
@override@JsonKey() final  bool viaHostLink;
@override@JsonKey() final  bool isSplit;
@override final  DateTime? holdExpiresAt;
@override@JsonKey() final  BookingStatus status;
@override final  DateTime? cancelledAt;
@override final  String? cancelReason;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingCopyWith<_Booking> get copyWith => __$BookingCopyWithImpl<_Booking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Booking&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.slotId, slotId) || other.slotId == slotId)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.guests, guests) || other.guests == guests)&&(identical(other.seatPricePaise, seatPricePaise) || other.seatPricePaise == seatPricePaise)&&(identical(other.isDeal, isDeal) || other.isDeal == isDeal)&&(identical(other.subtotalPaise, subtotalPaise) || other.subtotalPaise == subtotalPaise)&&(identical(other.promoCodeId, promoCodeId) || other.promoCodeId == promoCodeId)&&(identical(other.promoDiscountPaise, promoDiscountPaise) || other.promoDiscountPaise == promoDiscountPaise)&&(identical(other.promoFundedBy, promoFundedBy) || other.promoFundedBy == promoFundedBy)&&(identical(other.totalPaise, totalPaise) || other.totalPaise == totalPaise)&&(identical(other.creditsUsedPaise, creditsUsedPaise) || other.creditsUsedPaise == creditsUsedPaise)&&(identical(other.commissionBasePaise, commissionBasePaise) || other.commissionBasePaise == commissionBasePaise)&&(identical(other.commissionRateBps, commissionRateBps) || other.commissionRateBps == commissionRateBps)&&(identical(other.commissionRule, commissionRule) || other.commissionRule == commissionRule)&&(identical(other.commissionVersionId, commissionVersionId) || other.commissionVersionId == commissionVersionId)&&(identical(other.commissionPaise, commissionPaise) || other.commissionPaise == commissionPaise)&&(identical(other.hostSharePaise, hostSharePaise) || other.hostSharePaise == hostSharePaise)&&(identical(other.cancellationHours, cancellationHours) || other.cancellationHours == cancellationHours)&&(identical(other.allowCancellation, allowCancellation) || other.allowCancellation == allowCancellation)&&(identical(other.allowDateChange, allowDateChange) || other.allowDateChange == allowDateChange)&&(identical(other.whatsappReminder, whatsappReminder) || other.whatsappReminder == whatsappReminder)&&(identical(other.viaHostLink, viaHostLink) || other.viaHostLink == viaHostLink)&&(identical(other.isSplit, isSplit) || other.isSplit == isSplit)&&(identical(other.holdExpiresAt, holdExpiresAt) || other.holdExpiresAt == holdExpiresAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,code,userId,slotId,experienceId,hostId,guests,seatPricePaise,isDeal,subtotalPaise,promoCodeId,promoDiscountPaise,promoFundedBy,totalPaise,creditsUsedPaise,commissionBasePaise,commissionRateBps,commissionRule,commissionVersionId,commissionPaise,hostSharePaise,cancellationHours,allowCancellation,allowDateChange,whatsappReminder,viaHostLink,isSplit,holdExpiresAt,status,cancelledAt,cancelReason,createdAt,updatedAt]);
}

@override
String toString() {
    return 'Booking(id: $id, code: $code, userId: $userId, slotId: $slotId, experienceId: $experienceId, hostId: $hostId, guests: $guests, seatPricePaise: $seatPricePaise, isDeal: $isDeal, subtotalPaise: $subtotalPaise, promoCodeId: $promoCodeId, promoDiscountPaise: $promoDiscountPaise, promoFundedBy: $promoFundedBy, totalPaise: $totalPaise, creditsUsedPaise: $creditsUsedPaise, commissionBasePaise: $commissionBasePaise, commissionRateBps: $commissionRateBps, commissionRule: $commissionRule, commissionVersionId: $commissionVersionId, commissionPaise: $commissionPaise, hostSharePaise: $hostSharePaise, cancellationHours: $cancellationHours, allowCancellation: $allowCancellation, allowDateChange: $allowDateChange, whatsappReminder: $whatsappReminder, viaHostLink: $viaHostLink, isSplit: $isSplit, holdExpiresAt: $holdExpiresAt, status: $status, cancelledAt: $cancelledAt, cancelReason: $cancelReason, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$BookingCopyWith<$Res> implements $BookingCopyWith<$Res> {
  factory _$BookingCopyWith(_Booking value, $Res Function(_Booking) _then) = __$BookingCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String userId, String slotId, String experienceId, String hostId, int guests, int seatPricePaise, bool isDeal, int subtotalPaise, String? promoCodeId, int promoDiscountPaise, FundedBy? promoFundedBy, int totalPaise, int creditsUsedPaise, int commissionBasePaise, int commissionRateBps, CommissionScope commissionRule, String commissionVersionId, int commissionPaise, int hostSharePaise, int cancellationHours, bool allowCancellation, bool allowDateChange, bool whatsappReminder, bool viaHostLink, bool isSplit, DateTime? holdExpiresAt, BookingStatus status, DateTime? cancelledAt, String? cancelReason, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$BookingCopyWithImpl<$Res>
    implements _$BookingCopyWith<$Res> {
  __$BookingCopyWithImpl(this._self, this._then);

  final _Booking _self;
  final $Res Function(_Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? userId = null,Object? slotId = null,Object? experienceId = null,Object? hostId = null,Object? guests = null,Object? seatPricePaise = null,Object? isDeal = null,Object? subtotalPaise = null,Object? promoCodeId = freezed,Object? promoDiscountPaise = null,Object? promoFundedBy = freezed,Object? totalPaise = null,Object? creditsUsedPaise = null,Object? commissionBasePaise = null,Object? commissionRateBps = null,Object? commissionRule = null,Object? commissionVersionId = null,Object? commissionPaise = null,Object? hostSharePaise = null,Object? cancellationHours = null,Object? allowCancellation = null,Object? allowDateChange = null,Object? whatsappReminder = null,Object? viaHostLink = null,Object? isSplit = null,Object? holdExpiresAt = freezed,Object? status = null,Object? cancelledAt = freezed,Object? cancelReason = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,guests: null == guests ? _self.guests : guests // ignore: cast_nullable_to_non_nullable
as int,seatPricePaise: null == seatPricePaise ? _self.seatPricePaise : seatPricePaise // ignore: cast_nullable_to_non_nullable
as int,isDeal: null == isDeal ? _self.isDeal : isDeal // ignore: cast_nullable_to_non_nullable
as bool,subtotalPaise: null == subtotalPaise ? _self.subtotalPaise : subtotalPaise // ignore: cast_nullable_to_non_nullable
as int,promoCodeId: freezed == promoCodeId ? _self.promoCodeId : promoCodeId // ignore: cast_nullable_to_non_nullable
as String?,promoDiscountPaise: null == promoDiscountPaise ? _self.promoDiscountPaise : promoDiscountPaise // ignore: cast_nullable_to_non_nullable
as int,promoFundedBy: freezed == promoFundedBy ? _self.promoFundedBy : promoFundedBy // ignore: cast_nullable_to_non_nullable
as FundedBy?,totalPaise: null == totalPaise ? _self.totalPaise : totalPaise // ignore: cast_nullable_to_non_nullable
as int,creditsUsedPaise: null == creditsUsedPaise ? _self.creditsUsedPaise : creditsUsedPaise // ignore: cast_nullable_to_non_nullable
as int,commissionBasePaise: null == commissionBasePaise ? _self.commissionBasePaise : commissionBasePaise // ignore: cast_nullable_to_non_nullable
as int,commissionRateBps: null == commissionRateBps ? _self.commissionRateBps : commissionRateBps // ignore: cast_nullable_to_non_nullable
as int,commissionRule: null == commissionRule ? _self.commissionRule : commissionRule // ignore: cast_nullable_to_non_nullable
as CommissionScope,commissionVersionId: null == commissionVersionId ? _self.commissionVersionId : commissionVersionId // ignore: cast_nullable_to_non_nullable
as String,commissionPaise: null == commissionPaise ? _self.commissionPaise : commissionPaise // ignore: cast_nullable_to_non_nullable
as int,hostSharePaise: null == hostSharePaise ? _self.hostSharePaise : hostSharePaise // ignore: cast_nullable_to_non_nullable
as int,cancellationHours: null == cancellationHours ? _self.cancellationHours : cancellationHours // ignore: cast_nullable_to_non_nullable
as int,allowCancellation: null == allowCancellation ? _self.allowCancellation : allowCancellation // ignore: cast_nullable_to_non_nullable
as bool,allowDateChange: null == allowDateChange ? _self.allowDateChange : allowDateChange // ignore: cast_nullable_to_non_nullable
as bool,whatsappReminder: null == whatsappReminder ? _self.whatsappReminder : whatsappReminder // ignore: cast_nullable_to_non_nullable
as bool,viaHostLink: null == viaHostLink ? _self.viaHostLink : viaHostLink // ignore: cast_nullable_to_non_nullable
as bool,isSplit: null == isSplit ? _self.isSplit : isSplit // ignore: cast_nullable_to_non_nullable
as bool,holdExpiresAt: freezed == holdExpiresAt ? _self.holdExpiresAt : holdExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
