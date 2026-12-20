// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_area_quest_completions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuestCompletion {

 String get userId; String get questId; DateTime get completedAt; QuestCompletionSource get source; String? get photoPath; bool get photoPublic; bool get peopleConsent;
/// Create a copy of QuestCompletion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuestCompletionCopyWith<QuestCompletion> get copyWith => _$QuestCompletionCopyWithImpl<QuestCompletion>(this as QuestCompletion, _$identity);

  /// Serializes this QuestCompletion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuestCompletion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuestCompletion&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.questId, _this.questId) || other.questId == _this.questId)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath)&&(identical(other.photoPublic, _this.photoPublic) || other.photoPublic == _this.photoPublic)&&(identical(other.peopleConsent, _this.peopleConsent) || other.peopleConsent == _this.peopleConsent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuestCompletion;
  return Object.hash(runtimeType,_this.userId,_this.questId,_this.completedAt,_this.source,_this.photoPath,_this.photoPublic,_this.peopleConsent);
}

@override
String toString() {
  final _this = this as QuestCompletion;
  return 'QuestCompletion(userId: ${_this.userId}, questId: ${_this.questId}, completedAt: ${_this.completedAt}, source: ${_this.source}, photoPath: ${_this.photoPath}, photoPublic: ${_this.photoPublic}, peopleConsent: ${_this.peopleConsent})';
}


}

/// @nodoc
abstract mixin class $QuestCompletionCopyWith<$Res>  {
  factory $QuestCompletionCopyWith(QuestCompletion value, $Res Function(QuestCompletion) _then) = _$QuestCompletionCopyWithImpl;
@useResult
$Res call({
 String userId, String questId, DateTime completedAt, QuestCompletionSource source, String? photoPath, bool photoPublic, bool peopleConsent
});




}
/// @nodoc
class _$QuestCompletionCopyWithImpl<$Res>
    implements $QuestCompletionCopyWith<$Res> {
  _$QuestCompletionCopyWithImpl(this._self, this._then);

  final QuestCompletion _self;
  final $Res Function(QuestCompletion) _then;

/// Create a copy of QuestCompletion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? questId = null,Object? completedAt = null,Object? source = null,Object? photoPath = freezed,Object? photoPublic = null,Object? peopleConsent = null,}) {
  return _then(QuestCompletion(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,questId: null == questId ? _self.questId : questId // ignore: cast_nullable_to_non_nullable
as String,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as QuestCompletionSource,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,photoPublic: null == photoPublic ? _self.photoPublic : photoPublic // ignore: cast_nullable_to_non_nullable
as bool,peopleConsent: null == peopleConsent ? _self.peopleConsent : peopleConsent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [QuestCompletion].
extension QuestCompletionPatterns on QuestCompletion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuestCompletion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuestCompletion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuestCompletion value)  $default,){
final _that = this;
switch (_that) {
case _QuestCompletion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuestCompletion value)?  $default,){
final _that = this;
switch (_that) {
case _QuestCompletion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String questId,  DateTime completedAt,  QuestCompletionSource source,  String? photoPath,  bool photoPublic,  bool peopleConsent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuestCompletion() when $default != null:
return $default(_that.userId,_that.questId,_that.completedAt,_that.source,_that.photoPath,_that.photoPublic,_that.peopleConsent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String questId,  DateTime completedAt,  QuestCompletionSource source,  String? photoPath,  bool photoPublic,  bool peopleConsent)  $default,) {final _that = this;
switch (_that) {
case _QuestCompletion():
return $default(_that.userId,_that.questId,_that.completedAt,_that.source,_that.photoPath,_that.photoPublic,_that.peopleConsent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String questId,  DateTime completedAt,  QuestCompletionSource source,  String? photoPath,  bool photoPublic,  bool peopleConsent)?  $default,) {final _that = this;
switch (_that) {
case _QuestCompletion() when $default != null:
return $default(_that.userId,_that.questId,_that.completedAt,_that.source,_that.photoPath,_that.photoPublic,_that.peopleConsent);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _QuestCompletion extends QuestCompletion {
  const _QuestCompletion({required this.userId, required this.questId, required this.completedAt, required this.source, this.photoPath, this.photoPublic = false, this.peopleConsent = false}): super._();
  factory _QuestCompletion.fromJson(Map<String, dynamic> json) => _$QuestCompletionFromJson(json);

@override final  String userId;
@override final  String questId;
@override final  DateTime completedAt;
@override final  QuestCompletionSource source;
@override final  String? photoPath;
@override@JsonKey() final  bool photoPublic;
@override@JsonKey() final  bool peopleConsent;

/// Create a copy of QuestCompletion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuestCompletionCopyWith<_QuestCompletion> get copyWith => __$QuestCompletionCopyWithImpl<_QuestCompletion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuestCompletionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuestCompletion&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.questId, questId) || other.questId == questId)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.source, source) || other.source == source)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.photoPublic, photoPublic) || other.photoPublic == photoPublic)&&(identical(other.peopleConsent, peopleConsent) || other.peopleConsent == peopleConsent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,questId,completedAt,source,photoPath,photoPublic,peopleConsent);
}

@override
String toString() {
    return 'QuestCompletion(userId: $userId, questId: $questId, completedAt: $completedAt, source: $source, photoPath: $photoPath, photoPublic: $photoPublic, peopleConsent: $peopleConsent)';
}


}

/// @nodoc
abstract mixin class _$QuestCompletionCopyWith<$Res> implements $QuestCompletionCopyWith<$Res> {
  factory _$QuestCompletionCopyWith(_QuestCompletion value, $Res Function(_QuestCompletion) _then) = __$QuestCompletionCopyWithImpl;
@override @useResult
$Res call({
 String userId, String questId, DateTime completedAt, QuestCompletionSource source, String? photoPath, bool photoPublic, bool peopleConsent
});




}
/// @nodoc
class __$QuestCompletionCopyWithImpl<$Res>
    implements _$QuestCompletionCopyWith<$Res> {
  __$QuestCompletionCopyWithImpl(this._self, this._then);

  final _QuestCompletion _self;
  final $Res Function(_QuestCompletion) _then;

/// Create a copy of QuestCompletion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? questId = null,Object? completedAt = null,Object? source = null,Object? photoPath = freezed,Object? photoPublic = null,Object? peopleConsent = null,}) {
  return _then(_QuestCompletion(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,questId: null == questId ? _self.questId : questId // ignore: cast_nullable_to_non_nullable
as String,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as QuestCompletionSource,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,photoPublic: null == photoPublic ? _self.photoPublic : photoPublic // ignore: cast_nullable_to_non_nullable
as bool,peopleConsent: null == peopleConsent ? _self.peopleConsent : peopleConsent // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
