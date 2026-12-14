// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trivia_attempts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TriviaAttempt {

 String get id; String get questionId; String get userId; int get chosenIndex; bool get isCorrect; DateTime get createdAt;
/// Create a copy of TriviaAttempt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TriviaAttemptCopyWith<TriviaAttempt> get copyWith => _$TriviaAttemptCopyWithImpl<TriviaAttempt>(this as TriviaAttempt, _$identity);

  /// Serializes this TriviaAttempt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TriviaAttempt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TriviaAttempt&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.questionId, _this.questionId) || other.questionId == _this.questionId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.chosenIndex, _this.chosenIndex) || other.chosenIndex == _this.chosenIndex)&&(identical(other.isCorrect, _this.isCorrect) || other.isCorrect == _this.isCorrect)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TriviaAttempt;
  return Object.hash(runtimeType,_this.id,_this.questionId,_this.userId,_this.chosenIndex,_this.isCorrect,_this.createdAt);
}

@override
String toString() {
  final _this = this as TriviaAttempt;
  return 'TriviaAttempt(id: ${_this.id}, questionId: ${_this.questionId}, userId: ${_this.userId}, chosenIndex: ${_this.chosenIndex}, isCorrect: ${_this.isCorrect}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $TriviaAttemptCopyWith<$Res>  {
  factory $TriviaAttemptCopyWith(TriviaAttempt value, $Res Function(TriviaAttempt) _then) = _$TriviaAttemptCopyWithImpl;
@useResult
$Res call({
 String id, String questionId, String userId, int chosenIndex, bool isCorrect, DateTime createdAt
});




}
/// @nodoc
class _$TriviaAttemptCopyWithImpl<$Res>
    implements $TriviaAttemptCopyWith<$Res> {
  _$TriviaAttemptCopyWithImpl(this._self, this._then);

  final TriviaAttempt _self;
  final $Res Function(TriviaAttempt) _then;

/// Create a copy of TriviaAttempt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? questionId = null,Object? userId = null,Object? chosenIndex = null,Object? isCorrect = null,Object? createdAt = null,}) {
  return _then(TriviaAttempt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,questionId: null == questionId ? _self.questionId : questionId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,chosenIndex: null == chosenIndex ? _self.chosenIndex : chosenIndex // ignore: cast_nullable_to_non_nullable
as int,isCorrect: null == isCorrect ? _self.isCorrect : isCorrect // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TriviaAttempt].
extension TriviaAttemptPatterns on TriviaAttempt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TriviaAttempt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TriviaAttempt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TriviaAttempt value)  $default,){
final _that = this;
switch (_that) {
case _TriviaAttempt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TriviaAttempt value)?  $default,){
final _that = this;
switch (_that) {
case _TriviaAttempt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String questionId,  String userId,  int chosenIndex,  bool isCorrect,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TriviaAttempt() when $default != null:
return $default(_that.id,_that.questionId,_that.userId,_that.chosenIndex,_that.isCorrect,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String questionId,  String userId,  int chosenIndex,  bool isCorrect,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TriviaAttempt():
return $default(_that.id,_that.questionId,_that.userId,_that.chosenIndex,_that.isCorrect,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String questionId,  String userId,  int chosenIndex,  bool isCorrect,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TriviaAttempt() when $default != null:
return $default(_that.id,_that.questionId,_that.userId,_that.chosenIndex,_that.isCorrect,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _TriviaAttempt extends TriviaAttempt {
  const _TriviaAttempt({required this.id, required this.questionId, required this.userId, required this.chosenIndex, required this.isCorrect, required this.createdAt}): super._();
  factory _TriviaAttempt.fromJson(Map<String, dynamic> json) => _$TriviaAttemptFromJson(json);

@override final  String id;
@override final  String questionId;
@override final  String userId;
@override final  int chosenIndex;
@override final  bool isCorrect;
@override final  DateTime createdAt;

/// Create a copy of TriviaAttempt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TriviaAttemptCopyWith<_TriviaAttempt> get copyWith => __$TriviaAttemptCopyWithImpl<_TriviaAttempt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TriviaAttemptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TriviaAttempt&&(identical(other.id, id) || other.id == id)&&(identical(other.questionId, questionId) || other.questionId == questionId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.chosenIndex, chosenIndex) || other.chosenIndex == chosenIndex)&&(identical(other.isCorrect, isCorrect) || other.isCorrect == isCorrect)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,questionId,userId,chosenIndex,isCorrect,createdAt);
}

@override
String toString() {
    return 'TriviaAttempt(id: $id, questionId: $questionId, userId: $userId, chosenIndex: $chosenIndex, isCorrect: $isCorrect, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TriviaAttemptCopyWith<$Res> implements $TriviaAttemptCopyWith<$Res> {
  factory _$TriviaAttemptCopyWith(_TriviaAttempt value, $Res Function(_TriviaAttempt) _then) = __$TriviaAttemptCopyWithImpl;
@override @useResult
$Res call({
 String id, String questionId, String userId, int chosenIndex, bool isCorrect, DateTime createdAt
});




}
/// @nodoc
class __$TriviaAttemptCopyWithImpl<$Res>
    implements _$TriviaAttemptCopyWith<$Res> {
  __$TriviaAttemptCopyWithImpl(this._self, this._then);

  final _TriviaAttempt _self;
  final $Res Function(_TriviaAttempt) _then;

/// Create a copy of TriviaAttempt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? questionId = null,Object? userId = null,Object? chosenIndex = null,Object? isCorrect = null,Object? createdAt = null,}) {
  return _then(_TriviaAttempt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,questionId: null == questionId ? _self.questionId : questionId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,chosenIndex: null == chosenIndex ? _self.chosenIndex : chosenIndex // ignore: cast_nullable_to_non_nullable
as int,isCorrect: null == isCorrect ? _self.isCorrect : isCorrect // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
