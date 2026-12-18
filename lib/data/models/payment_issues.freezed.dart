// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_issues.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaymentIssue {

 String get id; PaymentIssueKind get kind; String? get bookingId; String? get refundId; String get title; int get amountPaise; String get detail; DateTime? get respondBy; PaymentIssueStatus get status; String? get resolution; String? get resolvedBy; DateTime? get resolvedAt; DateTime get createdAt;
/// Create a copy of PaymentIssue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentIssueCopyWith<PaymentIssue> get copyWith => _$PaymentIssueCopyWithImpl<PaymentIssue>(this as PaymentIssue, _$identity);

  /// Serializes this PaymentIssue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaymentIssue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentIssue&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.refundId, _this.refundId) || other.refundId == _this.refundId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.detail, _this.detail) || other.detail == _this.detail)&&(identical(other.respondBy, _this.respondBy) || other.respondBy == _this.respondBy)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.resolution, _this.resolution) || other.resolution == _this.resolution)&&(identical(other.resolvedBy, _this.resolvedBy) || other.resolvedBy == _this.resolvedBy)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentIssue;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.bookingId,_this.refundId,_this.title,_this.amountPaise,_this.detail,_this.respondBy,_this.status,_this.resolution,_this.resolvedBy,_this.resolvedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as PaymentIssue;
  return 'PaymentIssue(id: ${_this.id}, kind: ${_this.kind}, bookingId: ${_this.bookingId}, refundId: ${_this.refundId}, title: ${_this.title}, amountPaise: ${_this.amountPaise}, detail: ${_this.detail}, respondBy: ${_this.respondBy}, status: ${_this.status}, resolution: ${_this.resolution}, resolvedBy: ${_this.resolvedBy}, resolvedAt: ${_this.resolvedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PaymentIssueCopyWith<$Res>  {
  factory $PaymentIssueCopyWith(PaymentIssue value, $Res Function(PaymentIssue) _then) = _$PaymentIssueCopyWithImpl;
@useResult
$Res call({
 String id, PaymentIssueKind kind, String? bookingId, String? refundId, String title, int amountPaise, String detail, DateTime? respondBy, PaymentIssueStatus status, String? resolution, String? resolvedBy, DateTime? resolvedAt, DateTime createdAt
});




}
/// @nodoc
class _$PaymentIssueCopyWithImpl<$Res>
    implements $PaymentIssueCopyWith<$Res> {
  _$PaymentIssueCopyWithImpl(this._self, this._then);

  final PaymentIssue _self;
  final $Res Function(PaymentIssue) _then;

/// Create a copy of PaymentIssue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? bookingId = freezed,Object? refundId = freezed,Object? title = null,Object? amountPaise = null,Object? detail = null,Object? respondBy = freezed,Object? status = null,Object? resolution = freezed,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? createdAt = null,}) {
  return _then(PaymentIssue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PaymentIssueKind,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,refundId: freezed == refundId ? _self.refundId : refundId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,respondBy: freezed == respondBy ? _self.respondBy : respondBy // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentIssueStatus,resolution: freezed == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentIssue].
extension PaymentIssuePatterns on PaymentIssue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentIssue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentIssue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentIssue value)  $default,){
final _that = this;
switch (_that) {
case _PaymentIssue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentIssue value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentIssue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PaymentIssueKind kind,  String? bookingId,  String? refundId,  String title,  int amountPaise,  String detail,  DateTime? respondBy,  PaymentIssueStatus status,  String? resolution,  String? resolvedBy,  DateTime? resolvedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentIssue() when $default != null:
return $default(_that.id,_that.kind,_that.bookingId,_that.refundId,_that.title,_that.amountPaise,_that.detail,_that.respondBy,_that.status,_that.resolution,_that.resolvedBy,_that.resolvedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PaymentIssueKind kind,  String? bookingId,  String? refundId,  String title,  int amountPaise,  String detail,  DateTime? respondBy,  PaymentIssueStatus status,  String? resolution,  String? resolvedBy,  DateTime? resolvedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PaymentIssue():
return $default(_that.id,_that.kind,_that.bookingId,_that.refundId,_that.title,_that.amountPaise,_that.detail,_that.respondBy,_that.status,_that.resolution,_that.resolvedBy,_that.resolvedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PaymentIssueKind kind,  String? bookingId,  String? refundId,  String title,  int amountPaise,  String detail,  DateTime? respondBy,  PaymentIssueStatus status,  String? resolution,  String? resolvedBy,  DateTime? resolvedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PaymentIssue() when $default != null:
return $default(_that.id,_that.kind,_that.bookingId,_that.refundId,_that.title,_that.amountPaise,_that.detail,_that.respondBy,_that.status,_that.resolution,_that.resolvedBy,_that.resolvedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PaymentIssue extends PaymentIssue {
  const _PaymentIssue({required this.id, required this.kind, this.bookingId, this.refundId, required this.title, required this.amountPaise, required this.detail, this.respondBy, this.status = PaymentIssueStatus.open, this.resolution, this.resolvedBy, this.resolvedAt, required this.createdAt}): super._();
  factory _PaymentIssue.fromJson(Map<String, dynamic> json) => _$PaymentIssueFromJson(json);

@override final  String id;
@override final  PaymentIssueKind kind;
@override final  String? bookingId;
@override final  String? refundId;
@override final  String title;
@override final  int amountPaise;
@override final  String detail;
@override final  DateTime? respondBy;
@override@JsonKey() final  PaymentIssueStatus status;
@override final  String? resolution;
@override final  String? resolvedBy;
@override final  DateTime? resolvedAt;
@override final  DateTime createdAt;

/// Create a copy of PaymentIssue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentIssueCopyWith<_PaymentIssue> get copyWith => __$PaymentIssueCopyWithImpl<_PaymentIssue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentIssueToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentIssue&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.refundId, refundId) || other.refundId == refundId)&&(identical(other.title, title) || other.title == title)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.respondBy, respondBy) || other.respondBy == respondBy)&&(identical(other.status, status) || other.status == status)&&(identical(other.resolution, resolution) || other.resolution == resolution)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,bookingId,refundId,title,amountPaise,detail,respondBy,status,resolution,resolvedBy,resolvedAt,createdAt);
}

@override
String toString() {
    return 'PaymentIssue(id: $id, kind: $kind, bookingId: $bookingId, refundId: $refundId, title: $title, amountPaise: $amountPaise, detail: $detail, respondBy: $respondBy, status: $status, resolution: $resolution, resolvedBy: $resolvedBy, resolvedAt: $resolvedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentIssueCopyWith<$Res> implements $PaymentIssueCopyWith<$Res> {
  factory _$PaymentIssueCopyWith(_PaymentIssue value, $Res Function(_PaymentIssue) _then) = __$PaymentIssueCopyWithImpl;
@override @useResult
$Res call({
 String id, PaymentIssueKind kind, String? bookingId, String? refundId, String title, int amountPaise, String detail, DateTime? respondBy, PaymentIssueStatus status, String? resolution, String? resolvedBy, DateTime? resolvedAt, DateTime createdAt
});




}
/// @nodoc
class __$PaymentIssueCopyWithImpl<$Res>
    implements _$PaymentIssueCopyWith<$Res> {
  __$PaymentIssueCopyWithImpl(this._self, this._then);

  final _PaymentIssue _self;
  final $Res Function(_PaymentIssue) _then;

/// Create a copy of PaymentIssue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? bookingId = freezed,Object? refundId = freezed,Object? title = null,Object? amountPaise = null,Object? detail = null,Object? respondBy = freezed,Object? status = null,Object? resolution = freezed,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? createdAt = null,}) {
  return _then(_PaymentIssue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PaymentIssueKind,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,refundId: freezed == refundId ? _self.refundId : refundId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,respondBy: freezed == respondBy ? _self.respondBy : respondBy // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentIssueStatus,resolution: freezed == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as String?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
