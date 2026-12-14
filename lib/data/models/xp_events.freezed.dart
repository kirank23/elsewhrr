// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'xp_events.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$XpEvent {

 String get id; String get userId; XpSource get source; int get amount; String? get refId; DateTime get createdAt;
/// Create a copy of XpEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$XpEventCopyWith<XpEvent> get copyWith => _$XpEventCopyWithImpl<XpEvent>(this as XpEvent, _$identity);

  /// Serializes this XpEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as XpEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is XpEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.refId, _this.refId) || other.refId == _this.refId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as XpEvent;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.source,_this.amount,_this.refId,_this.createdAt);
}

@override
String toString() {
  final _this = this as XpEvent;
  return 'XpEvent(id: ${_this.id}, userId: ${_this.userId}, source: ${_this.source}, amount: ${_this.amount}, refId: ${_this.refId}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $XpEventCopyWith<$Res>  {
  factory $XpEventCopyWith(XpEvent value, $Res Function(XpEvent) _then) = _$XpEventCopyWithImpl;
@useResult
$Res call({
 String id, String userId, XpSource source, int amount, String? refId, DateTime createdAt
});




}
/// @nodoc
class _$XpEventCopyWithImpl<$Res>
    implements $XpEventCopyWith<$Res> {
  _$XpEventCopyWithImpl(this._self, this._then);

  final XpEvent _self;
  final $Res Function(XpEvent) _then;

/// Create a copy of XpEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? source = null,Object? amount = null,Object? refId = freezed,Object? createdAt = null,}) {
  return _then(XpEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as XpSource,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,refId: freezed == refId ? _self.refId : refId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [XpEvent].
extension XpEventPatterns on XpEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _XpEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _XpEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _XpEvent value)  $default,){
final _that = this;
switch (_that) {
case _XpEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _XpEvent value)?  $default,){
final _that = this;
switch (_that) {
case _XpEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  XpSource source,  int amount,  String? refId,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _XpEvent() when $default != null:
return $default(_that.id,_that.userId,_that.source,_that.amount,_that.refId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  XpSource source,  int amount,  String? refId,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _XpEvent():
return $default(_that.id,_that.userId,_that.source,_that.amount,_that.refId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  XpSource source,  int amount,  String? refId,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _XpEvent() when $default != null:
return $default(_that.id,_that.userId,_that.source,_that.amount,_that.refId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _XpEvent extends XpEvent {
  const _XpEvent({required this.id, required this.userId, required this.source, required this.amount, this.refId, required this.createdAt}): super._();
  factory _XpEvent.fromJson(Map<String, dynamic> json) => _$XpEventFromJson(json);

@override final  String id;
@override final  String userId;
@override final  XpSource source;
@override final  int amount;
@override final  String? refId;
@override final  DateTime createdAt;

/// Create a copy of XpEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$XpEventCopyWith<_XpEvent> get copyWith => __$XpEventCopyWithImpl<_XpEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$XpEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _XpEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.source, source) || other.source == source)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.refId, refId) || other.refId == refId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,source,amount,refId,createdAt);
}

@override
String toString() {
    return 'XpEvent(id: $id, userId: $userId, source: $source, amount: $amount, refId: $refId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$XpEventCopyWith<$Res> implements $XpEventCopyWith<$Res> {
  factory _$XpEventCopyWith(_XpEvent value, $Res Function(_XpEvent) _then) = __$XpEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, XpSource source, int amount, String? refId, DateTime createdAt
});




}
/// @nodoc
class __$XpEventCopyWithImpl<$Res>
    implements _$XpEventCopyWith<$Res> {
  __$XpEventCopyWithImpl(this._self, this._then);

  final _XpEvent _self;
  final $Res Function(_XpEvent) _then;

/// Create a copy of XpEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? source = null,Object? amount = null,Object? refId = freezed,Object? createdAt = null,}) {
  return _then(_XpEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as XpSource,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,refId: freezed == refId ? _self.refId : refId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
