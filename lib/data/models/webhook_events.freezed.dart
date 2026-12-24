// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'webhook_events.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WebhookEvent {

 String get id; String get type; Map<String, dynamic> get payload; DateTime get processedAt;
/// Create a copy of WebhookEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WebhookEventCopyWith<WebhookEvent> get copyWith => _$WebhookEventCopyWithImpl<WebhookEvent>(this as WebhookEvent, _$identity);

  /// Serializes this WebhookEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WebhookEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WebhookEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.payload, _this.payload)&&(identical(other.processedAt, _this.processedAt) || other.processedAt == _this.processedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WebhookEvent;
  return Object.hash(runtimeType,_this.id,_this.type,const DeepCollectionEquality().hash(_this.payload),_this.processedAt);
}

@override
String toString() {
  final _this = this as WebhookEvent;
  return 'WebhookEvent(id: ${_this.id}, type: ${_this.type}, payload: ${_this.payload}, processedAt: ${_this.processedAt})';
}


}

/// @nodoc
abstract mixin class $WebhookEventCopyWith<$Res>  {
  factory $WebhookEventCopyWith(WebhookEvent value, $Res Function(WebhookEvent) _then) = _$WebhookEventCopyWithImpl;
@useResult
$Res call({
 String id, String type, Map<String, dynamic> payload, DateTime processedAt
});




}
/// @nodoc
class _$WebhookEventCopyWithImpl<$Res>
    implements $WebhookEventCopyWith<$Res> {
  _$WebhookEventCopyWithImpl(this._self, this._then);

  final WebhookEvent _self;
  final $Res Function(WebhookEvent) _then;

/// Create a copy of WebhookEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? payload = null,Object? processedAt = null,}) {
  return _then(WebhookEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,processedAt: null == processedAt ? _self.processedAt : processedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [WebhookEvent].
extension WebhookEventPatterns on WebhookEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WebhookEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WebhookEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WebhookEvent value)  $default,){
final _that = this;
switch (_that) {
case _WebhookEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WebhookEvent value)?  $default,){
final _that = this;
switch (_that) {
case _WebhookEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  Map<String, dynamic> payload,  DateTime processedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WebhookEvent() when $default != null:
return $default(_that.id,_that.type,_that.payload,_that.processedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  Map<String, dynamic> payload,  DateTime processedAt)  $default,) {final _that = this;
switch (_that) {
case _WebhookEvent():
return $default(_that.id,_that.type,_that.payload,_that.processedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  Map<String, dynamic> payload,  DateTime processedAt)?  $default,) {final _that = this;
switch (_that) {
case _WebhookEvent() when $default != null:
return $default(_that.id,_that.type,_that.payload,_that.processedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _WebhookEvent extends WebhookEvent {
  const _WebhookEvent({required this.id, required this.type, required  Map<String, dynamic> payload, required this.processedAt}): _payload = payload,super._();
  factory _WebhookEvent.fromJson(Map<String, dynamic> json) => _$WebhookEventFromJson(json);

@override final  String id;
@override final  String type;
 final  Map<String, dynamic> _payload;
@override Map<String, dynamic> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}

@override final  DateTime processedAt;

/// Create a copy of WebhookEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WebhookEventCopyWith<_WebhookEvent> get copyWith => __$WebhookEventCopyWithImpl<_WebhookEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WebhookEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WebhookEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.payload, _payload)&&(identical(other.processedAt, processedAt) || other.processedAt == processedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,const DeepCollectionEquality().hash(_payload),processedAt);
}

@override
String toString() {
    return 'WebhookEvent(id: $id, type: $type, payload: $payload, processedAt: $processedAt)';
}


}

/// @nodoc
abstract mixin class _$WebhookEventCopyWith<$Res> implements $WebhookEventCopyWith<$Res> {
  factory _$WebhookEventCopyWith(_WebhookEvent value, $Res Function(_WebhookEvent) _then) = __$WebhookEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, Map<String, dynamic> payload, DateTime processedAt
});




}
/// @nodoc
class __$WebhookEventCopyWithImpl<$Res>
    implements _$WebhookEventCopyWith<$Res> {
  __$WebhookEventCopyWithImpl(this._self, this._then);

  final _WebhookEvent _self;
  final $Res Function(_WebhookEvent) _then;

/// Create a copy of WebhookEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? payload = null,Object? processedAt = null,}) {
  return _then(_WebhookEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,processedAt: null == processedAt ? _self.processedAt : processedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
