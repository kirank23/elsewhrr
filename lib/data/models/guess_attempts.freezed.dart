// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guess_attempts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GuessAttempt {

 String get id; String get gameId; String get userId; String get guess; int get cluesUsed; bool get isCorrect; int get xpAwarded; DateTime get createdAt;
/// Create a copy of GuessAttempt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuessAttemptCopyWith<GuessAttempt> get copyWith => _$GuessAttemptCopyWithImpl<GuessAttempt>(this as GuessAttempt, _$identity);

  /// Serializes this GuessAttempt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GuessAttempt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuessAttempt&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.gameId, _this.gameId) || other.gameId == _this.gameId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.guess, _this.guess) || other.guess == _this.guess)&&(identical(other.cluesUsed, _this.cluesUsed) || other.cluesUsed == _this.cluesUsed)&&(identical(other.isCorrect, _this.isCorrect) || other.isCorrect == _this.isCorrect)&&(identical(other.xpAwarded, _this.xpAwarded) || other.xpAwarded == _this.xpAwarded)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GuessAttempt;
  return Object.hash(runtimeType,_this.id,_this.gameId,_this.userId,_this.guess,_this.cluesUsed,_this.isCorrect,_this.xpAwarded,_this.createdAt);
}

@override
String toString() {
  final _this = this as GuessAttempt;
  return 'GuessAttempt(id: ${_this.id}, gameId: ${_this.gameId}, userId: ${_this.userId}, guess: ${_this.guess}, cluesUsed: ${_this.cluesUsed}, isCorrect: ${_this.isCorrect}, xpAwarded: ${_this.xpAwarded}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $GuessAttemptCopyWith<$Res>  {
  factory $GuessAttemptCopyWith(GuessAttempt value, $Res Function(GuessAttempt) _then) = _$GuessAttemptCopyWithImpl;
@useResult
$Res call({
 String id, String gameId, String userId, String guess, int cluesUsed, bool isCorrect, int xpAwarded, DateTime createdAt
});




}
/// @nodoc
class _$GuessAttemptCopyWithImpl<$Res>
    implements $GuessAttemptCopyWith<$Res> {
  _$GuessAttemptCopyWithImpl(this._self, this._then);

  final GuessAttempt _self;
  final $Res Function(GuessAttempt) _then;

/// Create a copy of GuessAttempt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? gameId = null,Object? userId = null,Object? guess = null,Object? cluesUsed = null,Object? isCorrect = null,Object? xpAwarded = null,Object? createdAt = null,}) {
  return _then(GuessAttempt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,gameId: null == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,guess: null == guess ? _self.guess : guess // ignore: cast_nullable_to_non_nullable
as String,cluesUsed: null == cluesUsed ? _self.cluesUsed : cluesUsed // ignore: cast_nullable_to_non_nullable
as int,isCorrect: null == isCorrect ? _self.isCorrect : isCorrect // ignore: cast_nullable_to_non_nullable
as bool,xpAwarded: null == xpAwarded ? _self.xpAwarded : xpAwarded // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [GuessAttempt].
extension GuessAttemptPatterns on GuessAttempt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuessAttempt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuessAttempt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuessAttempt value)  $default,){
final _that = this;
switch (_that) {
case _GuessAttempt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuessAttempt value)?  $default,){
final _that = this;
switch (_that) {
case _GuessAttempt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String gameId,  String userId,  String guess,  int cluesUsed,  bool isCorrect,  int xpAwarded,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuessAttempt() when $default != null:
return $default(_that.id,_that.gameId,_that.userId,_that.guess,_that.cluesUsed,_that.isCorrect,_that.xpAwarded,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String gameId,  String userId,  String guess,  int cluesUsed,  bool isCorrect,  int xpAwarded,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _GuessAttempt():
return $default(_that.id,_that.gameId,_that.userId,_that.guess,_that.cluesUsed,_that.isCorrect,_that.xpAwarded,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String gameId,  String userId,  String guess,  int cluesUsed,  bool isCorrect,  int xpAwarded,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _GuessAttempt() when $default != null:
return $default(_that.id,_that.gameId,_that.userId,_that.guess,_that.cluesUsed,_that.isCorrect,_that.xpAwarded,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _GuessAttempt extends GuessAttempt {
  const _GuessAttempt({required this.id, required this.gameId, required this.userId, required this.guess, required this.cluesUsed, required this.isCorrect, this.xpAwarded = 0, required this.createdAt}): super._();
  factory _GuessAttempt.fromJson(Map<String, dynamic> json) => _$GuessAttemptFromJson(json);

@override final  String id;
@override final  String gameId;
@override final  String userId;
@override final  String guess;
@override final  int cluesUsed;
@override final  bool isCorrect;
@override@JsonKey() final  int xpAwarded;
@override final  DateTime createdAt;

/// Create a copy of GuessAttempt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuessAttemptCopyWith<_GuessAttempt> get copyWith => __$GuessAttemptCopyWithImpl<_GuessAttempt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuessAttemptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuessAttempt&&(identical(other.id, id) || other.id == id)&&(identical(other.gameId, gameId) || other.gameId == gameId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.guess, guess) || other.guess == guess)&&(identical(other.cluesUsed, cluesUsed) || other.cluesUsed == cluesUsed)&&(identical(other.isCorrect, isCorrect) || other.isCorrect == isCorrect)&&(identical(other.xpAwarded, xpAwarded) || other.xpAwarded == xpAwarded)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,gameId,userId,guess,cluesUsed,isCorrect,xpAwarded,createdAt);
}

@override
String toString() {
    return 'GuessAttempt(id: $id, gameId: $gameId, userId: $userId, guess: $guess, cluesUsed: $cluesUsed, isCorrect: $isCorrect, xpAwarded: $xpAwarded, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$GuessAttemptCopyWith<$Res> implements $GuessAttemptCopyWith<$Res> {
  factory _$GuessAttemptCopyWith(_GuessAttempt value, $Res Function(_GuessAttempt) _then) = __$GuessAttemptCopyWithImpl;
@override @useResult
$Res call({
 String id, String gameId, String userId, String guess, int cluesUsed, bool isCorrect, int xpAwarded, DateTime createdAt
});




}
/// @nodoc
class __$GuessAttemptCopyWithImpl<$Res>
    implements _$GuessAttemptCopyWith<$Res> {
  __$GuessAttemptCopyWithImpl(this._self, this._then);

  final _GuessAttempt _self;
  final $Res Function(_GuessAttempt) _then;

/// Create a copy of GuessAttempt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? gameId = null,Object? userId = null,Object? guess = null,Object? cluesUsed = null,Object? isCorrect = null,Object? xpAwarded = null,Object? createdAt = null,}) {
  return _then(_GuessAttempt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,gameId: null == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,guess: null == guess ? _self.guess : guess // ignore: cast_nullable_to_non_nullable
as String,cluesUsed: null == cluesUsed ? _self.cluesUsed : cluesUsed // ignore: cast_nullable_to_non_nullable
as int,isCorrect: null == isCorrect ? _self.isCorrect : isCorrect // ignore: cast_nullable_to_non_nullable
as bool,xpAwarded: null == xpAwarded ? _self.xpAwarded : xpAwarded // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
