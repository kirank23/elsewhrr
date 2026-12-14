// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'deletion_requests.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeletionRequest {

 String get id; String get userId; DeletionStatus get status; String? get reason; DateTime get scheduledFor; DateTime get createdAt;
/// Create a copy of DeletionRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeletionRequestCopyWith<DeletionRequest> get copyWith => _$DeletionRequestCopyWithImpl<DeletionRequest>(this as DeletionRequest, _$identity);

  /// Serializes this DeletionRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeletionRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletionRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.scheduledFor, _this.scheduledFor) || other.scheduledFor == _this.scheduledFor)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeletionRequest;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.status,_this.reason,_this.scheduledFor,_this.createdAt);
}

@override
String toString() {
  final _this = this as DeletionRequest;
  return 'DeletionRequest(id: ${_this.id}, userId: ${_this.userId}, status: ${_this.status}, reason: ${_this.reason}, scheduledFor: ${_this.scheduledFor}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $DeletionRequestCopyWith<$Res>  {
  factory $DeletionRequestCopyWith(DeletionRequest value, $Res Function(DeletionRequest) _then) = _$DeletionRequestCopyWithImpl;
@useResult
$Res call({
 String id, String userId, DeletionStatus status, String? reason, DateTime scheduledFor, DateTime createdAt
});




}
/// @nodoc
class _$DeletionRequestCopyWithImpl<$Res>
    implements $DeletionRequestCopyWith<$Res> {
  _$DeletionRequestCopyWithImpl(this._self, this._then);

  final DeletionRequest _self;
  final $Res Function(DeletionRequest) _then;

/// Create a copy of DeletionRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? status = null,Object? reason = freezed,Object? scheduledFor = null,Object? createdAt = null,}) {
  return _then(DeletionRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DeletionStatus,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,scheduledFor: null == scheduledFor ? _self.scheduledFor : scheduledFor // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [DeletionRequest].
extension DeletionRequestPatterns on DeletionRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeletionRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeletionRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeletionRequest value)  $default,){
final _that = this;
switch (_that) {
case _DeletionRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeletionRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DeletionRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  DeletionStatus status,  String? reason,  DateTime scheduledFor,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeletionRequest() when $default != null:
return $default(_that.id,_that.userId,_that.status,_that.reason,_that.scheduledFor,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  DeletionStatus status,  String? reason,  DateTime scheduledFor,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _DeletionRequest():
return $default(_that.id,_that.userId,_that.status,_that.reason,_that.scheduledFor,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  DeletionStatus status,  String? reason,  DateTime scheduledFor,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _DeletionRequest() when $default != null:
return $default(_that.id,_that.userId,_that.status,_that.reason,_that.scheduledFor,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _DeletionRequest extends DeletionRequest {
  const _DeletionRequest({required this.id, required this.userId, this.status = DeletionStatus.scheduled, this.reason, required this.scheduledFor, required this.createdAt}): super._();
  factory _DeletionRequest.fromJson(Map<String, dynamic> json) => _$DeletionRequestFromJson(json);

@override final  String id;
@override final  String userId;
@override@JsonKey() final  DeletionStatus status;
@override final  String? reason;
@override final  DateTime scheduledFor;
@override final  DateTime createdAt;

/// Create a copy of DeletionRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletionRequestCopyWith<_DeletionRequest> get copyWith => __$DeletionRequestCopyWithImpl<_DeletionRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeletionRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletionRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.status, status) || other.status == status)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.scheduledFor, scheduledFor) || other.scheduledFor == scheduledFor)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,status,reason,scheduledFor,createdAt);
}

@override
String toString() {
    return 'DeletionRequest(id: $id, userId: $userId, status: $status, reason: $reason, scheduledFor: $scheduledFor, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$DeletionRequestCopyWith<$Res> implements $DeletionRequestCopyWith<$Res> {
  factory _$DeletionRequestCopyWith(_DeletionRequest value, $Res Function(_DeletionRequest) _then) = __$DeletionRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, DeletionStatus status, String? reason, DateTime scheduledFor, DateTime createdAt
});




}
/// @nodoc
class __$DeletionRequestCopyWithImpl<$Res>
    implements _$DeletionRequestCopyWith<$Res> {
  __$DeletionRequestCopyWithImpl(this._self, this._then);

  final _DeletionRequest _self;
  final $Res Function(_DeletionRequest) _then;

/// Create a copy of DeletionRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? status = null,Object? reason = freezed,Object? scheduledFor = null,Object? createdAt = null,}) {
  return _then(_DeletionRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DeletionStatus,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,scheduledFor: null == scheduledFor ? _self.scheduledFor : scheduledFor // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
