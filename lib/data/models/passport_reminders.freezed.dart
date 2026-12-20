// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'passport_reminders.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PassportReminder {

 String get id; String get userId; String? get areaId; String? get questId; DateTime get createdAt; DateTime? get sentAt;
/// Create a copy of PassportReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PassportReminderCopyWith<PassportReminder> get copyWith => _$PassportReminderCopyWithImpl<PassportReminder>(this as PassportReminder, _$identity);

  /// Serializes this PassportReminder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PassportReminder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PassportReminder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.areaId, _this.areaId) || other.areaId == _this.areaId)&&(identical(other.questId, _this.questId) || other.questId == _this.questId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PassportReminder;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.areaId,_this.questId,_this.createdAt,_this.sentAt);
}

@override
String toString() {
  final _this = this as PassportReminder;
  return 'PassportReminder(id: ${_this.id}, userId: ${_this.userId}, areaId: ${_this.areaId}, questId: ${_this.questId}, createdAt: ${_this.createdAt}, sentAt: ${_this.sentAt})';
}


}

/// @nodoc
abstract mixin class $PassportReminderCopyWith<$Res>  {
  factory $PassportReminderCopyWith(PassportReminder value, $Res Function(PassportReminder) _then) = _$PassportReminderCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String? areaId, String? questId, DateTime createdAt, DateTime? sentAt
});




}
/// @nodoc
class _$PassportReminderCopyWithImpl<$Res>
    implements $PassportReminderCopyWith<$Res> {
  _$PassportReminderCopyWithImpl(this._self, this._then);

  final PassportReminder _self;
  final $Res Function(PassportReminder) _then;

/// Create a copy of PassportReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? areaId = freezed,Object? questId = freezed,Object? createdAt = null,Object? sentAt = freezed,}) {
  return _then(PassportReminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,areaId: freezed == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String?,questId: freezed == questId ? _self.questId : questId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sentAt: freezed == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PassportReminder].
extension PassportReminderPatterns on PassportReminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PassportReminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PassportReminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PassportReminder value)  $default,){
final _that = this;
switch (_that) {
case _PassportReminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PassportReminder value)?  $default,){
final _that = this;
switch (_that) {
case _PassportReminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String? areaId,  String? questId,  DateTime createdAt,  DateTime? sentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PassportReminder() when $default != null:
return $default(_that.id,_that.userId,_that.areaId,_that.questId,_that.createdAt,_that.sentAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String? areaId,  String? questId,  DateTime createdAt,  DateTime? sentAt)  $default,) {final _that = this;
switch (_that) {
case _PassportReminder():
return $default(_that.id,_that.userId,_that.areaId,_that.questId,_that.createdAt,_that.sentAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String? areaId,  String? questId,  DateTime createdAt,  DateTime? sentAt)?  $default,) {final _that = this;
switch (_that) {
case _PassportReminder() when $default != null:
return $default(_that.id,_that.userId,_that.areaId,_that.questId,_that.createdAt,_that.sentAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PassportReminder extends PassportReminder {
  const _PassportReminder({required this.id, required this.userId, this.areaId, this.questId, required this.createdAt, this.sentAt}): super._();
  factory _PassportReminder.fromJson(Map<String, dynamic> json) => _$PassportReminderFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String? areaId;
@override final  String? questId;
@override final  DateTime createdAt;
@override final  DateTime? sentAt;

/// Create a copy of PassportReminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PassportReminderCopyWith<_PassportReminder> get copyWith => __$PassportReminderCopyWithImpl<_PassportReminder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PassportReminderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PassportReminder&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.areaId, areaId) || other.areaId == areaId)&&(identical(other.questId, questId) || other.questId == questId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,areaId,questId,createdAt,sentAt);
}

@override
String toString() {
    return 'PassportReminder(id: $id, userId: $userId, areaId: $areaId, questId: $questId, createdAt: $createdAt, sentAt: $sentAt)';
}


}

/// @nodoc
abstract mixin class _$PassportReminderCopyWith<$Res> implements $PassportReminderCopyWith<$Res> {
  factory _$PassportReminderCopyWith(_PassportReminder value, $Res Function(_PassportReminder) _then) = __$PassportReminderCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String? areaId, String? questId, DateTime createdAt, DateTime? sentAt
});




}
/// @nodoc
class __$PassportReminderCopyWithImpl<$Res>
    implements _$PassportReminderCopyWith<$Res> {
  __$PassportReminderCopyWithImpl(this._self, this._then);

  final _PassportReminder _self;
  final $Res Function(_PassportReminder) _then;

/// Create a copy of PassportReminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? areaId = freezed,Object? questId = freezed,Object? createdAt = null,Object? sentAt = freezed,}) {
  return _then(_PassportReminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,areaId: freezed == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String?,questId: freezed == questId ? _self.questId : questId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sentAt: freezed == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
