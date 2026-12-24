// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commission_notices.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CommissionNotice {

 String get id; String get ruleId; String get hostId; int get oldRateBps; int get newRateBps; DateTime get effectiveFrom; DateTime? get notifiedAt; DateTime? get cancelledAt;
/// Create a copy of CommissionNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionNoticeCopyWith<CommissionNotice> get copyWith => _$CommissionNoticeCopyWithImpl<CommissionNotice>(this as CommissionNotice, _$identity);

  /// Serializes this CommissionNotice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommissionNotice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionNotice&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.ruleId, _this.ruleId) || other.ruleId == _this.ruleId)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.oldRateBps, _this.oldRateBps) || other.oldRateBps == _this.oldRateBps)&&(identical(other.newRateBps, _this.newRateBps) || other.newRateBps == _this.newRateBps)&&(identical(other.effectiveFrom, _this.effectiveFrom) || other.effectiveFrom == _this.effectiveFrom)&&(identical(other.notifiedAt, _this.notifiedAt) || other.notifiedAt == _this.notifiedAt)&&(identical(other.cancelledAt, _this.cancelledAt) || other.cancelledAt == _this.cancelledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommissionNotice;
  return Object.hash(runtimeType,_this.id,_this.ruleId,_this.hostId,_this.oldRateBps,_this.newRateBps,_this.effectiveFrom,_this.notifiedAt,_this.cancelledAt);
}

@override
String toString() {
  final _this = this as CommissionNotice;
  return 'CommissionNotice(id: ${_this.id}, ruleId: ${_this.ruleId}, hostId: ${_this.hostId}, oldRateBps: ${_this.oldRateBps}, newRateBps: ${_this.newRateBps}, effectiveFrom: ${_this.effectiveFrom}, notifiedAt: ${_this.notifiedAt}, cancelledAt: ${_this.cancelledAt})';
}


}

/// @nodoc
abstract mixin class $CommissionNoticeCopyWith<$Res>  {
  factory $CommissionNoticeCopyWith(CommissionNotice value, $Res Function(CommissionNotice) _then) = _$CommissionNoticeCopyWithImpl;
@useResult
$Res call({
 String id, String ruleId, String hostId, int oldRateBps, int newRateBps, DateTime effectiveFrom, DateTime? notifiedAt, DateTime? cancelledAt
});




}
/// @nodoc
class _$CommissionNoticeCopyWithImpl<$Res>
    implements $CommissionNoticeCopyWith<$Res> {
  _$CommissionNoticeCopyWithImpl(this._self, this._then);

  final CommissionNotice _self;
  final $Res Function(CommissionNotice) _then;

/// Create a copy of CommissionNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ruleId = null,Object? hostId = null,Object? oldRateBps = null,Object? newRateBps = null,Object? effectiveFrom = null,Object? notifiedAt = freezed,Object? cancelledAt = freezed,}) {
  return _then(CommissionNotice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ruleId: null == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,oldRateBps: null == oldRateBps ? _self.oldRateBps : oldRateBps // ignore: cast_nullable_to_non_nullable
as int,newRateBps: null == newRateBps ? _self.newRateBps : newRateBps // ignore: cast_nullable_to_non_nullable
as int,effectiveFrom: null == effectiveFrom ? _self.effectiveFrom : effectiveFrom // ignore: cast_nullable_to_non_nullable
as DateTime,notifiedAt: freezed == notifiedAt ? _self.notifiedAt : notifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CommissionNotice].
extension CommissionNoticePatterns on CommissionNotice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionNotice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionNotice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionNotice value)  $default,){
final _that = this;
switch (_that) {
case _CommissionNotice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionNotice value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionNotice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ruleId,  String hostId,  int oldRateBps,  int newRateBps,  DateTime effectiveFrom,  DateTime? notifiedAt,  DateTime? cancelledAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionNotice() when $default != null:
return $default(_that.id,_that.ruleId,_that.hostId,_that.oldRateBps,_that.newRateBps,_that.effectiveFrom,_that.notifiedAt,_that.cancelledAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ruleId,  String hostId,  int oldRateBps,  int newRateBps,  DateTime effectiveFrom,  DateTime? notifiedAt,  DateTime? cancelledAt)  $default,) {final _that = this;
switch (_that) {
case _CommissionNotice():
return $default(_that.id,_that.ruleId,_that.hostId,_that.oldRateBps,_that.newRateBps,_that.effectiveFrom,_that.notifiedAt,_that.cancelledAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ruleId,  String hostId,  int oldRateBps,  int newRateBps,  DateTime effectiveFrom,  DateTime? notifiedAt,  DateTime? cancelledAt)?  $default,) {final _that = this;
switch (_that) {
case _CommissionNotice() when $default != null:
return $default(_that.id,_that.ruleId,_that.hostId,_that.oldRateBps,_that.newRateBps,_that.effectiveFrom,_that.notifiedAt,_that.cancelledAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CommissionNotice extends CommissionNotice {
  const _CommissionNotice({required this.id, required this.ruleId, required this.hostId, required this.oldRateBps, required this.newRateBps, required this.effectiveFrom, this.notifiedAt, this.cancelledAt}): super._();
  factory _CommissionNotice.fromJson(Map<String, dynamic> json) => _$CommissionNoticeFromJson(json);

@override final  String id;
@override final  String ruleId;
@override final  String hostId;
@override final  int oldRateBps;
@override final  int newRateBps;
@override final  DateTime effectiveFrom;
@override final  DateTime? notifiedAt;
@override final  DateTime? cancelledAt;

/// Create a copy of CommissionNotice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionNoticeCopyWith<_CommissionNotice> get copyWith => __$CommissionNoticeCopyWithImpl<_CommissionNotice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommissionNoticeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionNotice&&(identical(other.id, id) || other.id == id)&&(identical(other.ruleId, ruleId) || other.ruleId == ruleId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.oldRateBps, oldRateBps) || other.oldRateBps == oldRateBps)&&(identical(other.newRateBps, newRateBps) || other.newRateBps == newRateBps)&&(identical(other.effectiveFrom, effectiveFrom) || other.effectiveFrom == effectiveFrom)&&(identical(other.notifiedAt, notifiedAt) || other.notifiedAt == notifiedAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,ruleId,hostId,oldRateBps,newRateBps,effectiveFrom,notifiedAt,cancelledAt);
}

@override
String toString() {
    return 'CommissionNotice(id: $id, ruleId: $ruleId, hostId: $hostId, oldRateBps: $oldRateBps, newRateBps: $newRateBps, effectiveFrom: $effectiveFrom, notifiedAt: $notifiedAt, cancelledAt: $cancelledAt)';
}


}

/// @nodoc
abstract mixin class _$CommissionNoticeCopyWith<$Res> implements $CommissionNoticeCopyWith<$Res> {
  factory _$CommissionNoticeCopyWith(_CommissionNotice value, $Res Function(_CommissionNotice) _then) = __$CommissionNoticeCopyWithImpl;
@override @useResult
$Res call({
 String id, String ruleId, String hostId, int oldRateBps, int newRateBps, DateTime effectiveFrom, DateTime? notifiedAt, DateTime? cancelledAt
});




}
/// @nodoc
class __$CommissionNoticeCopyWithImpl<$Res>
    implements _$CommissionNoticeCopyWith<$Res> {
  __$CommissionNoticeCopyWithImpl(this._self, this._then);

  final _CommissionNotice _self;
  final $Res Function(_CommissionNotice) _then;

/// Create a copy of CommissionNotice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ruleId = null,Object? hostId = null,Object? oldRateBps = null,Object? newRateBps = null,Object? effectiveFrom = null,Object? notifiedAt = freezed,Object? cancelledAt = freezed,}) {
  return _then(_CommissionNotice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ruleId: null == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,oldRateBps: null == oldRateBps ? _self.oldRateBps : oldRateBps // ignore: cast_nullable_to_non_nullable
as int,newRateBps: null == newRateBps ? _self.newRateBps : newRateBps // ignore: cast_nullable_to_non_nullable
as int,effectiveFrom: null == effectiveFrom ? _self.effectiveFrom : effectiveFrom // ignore: cast_nullable_to_non_nullable
as DateTime,notifiedAt: freezed == notifiedAt ? _self.notifiedAt : notifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
