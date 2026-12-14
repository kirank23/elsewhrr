// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'streaks.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Streak {

 String get userId; int get currentMonths; int get bestMonths;@NullableDateOnlyConverter() DateTime? get lastMonth; int get freezesLeft;
/// Create a copy of Streak
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StreakCopyWith<Streak> get copyWith => _$StreakCopyWithImpl<Streak>(this as Streak, _$identity);

  /// Serializes this Streak to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Streak;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Streak&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.currentMonths, _this.currentMonths) || other.currentMonths == _this.currentMonths)&&(identical(other.bestMonths, _this.bestMonths) || other.bestMonths == _this.bestMonths)&&(identical(other.lastMonth, _this.lastMonth) || other.lastMonth == _this.lastMonth)&&(identical(other.freezesLeft, _this.freezesLeft) || other.freezesLeft == _this.freezesLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Streak;
  return Object.hash(runtimeType,_this.userId,_this.currentMonths,_this.bestMonths,_this.lastMonth,_this.freezesLeft);
}

@override
String toString() {
  final _this = this as Streak;
  return 'Streak(userId: ${_this.userId}, currentMonths: ${_this.currentMonths}, bestMonths: ${_this.bestMonths}, lastMonth: ${_this.lastMonth}, freezesLeft: ${_this.freezesLeft})';
}


}

/// @nodoc
abstract mixin class $StreakCopyWith<$Res>  {
  factory $StreakCopyWith(Streak value, $Res Function(Streak) _then) = _$StreakCopyWithImpl;
@useResult
$Res call({
 String userId, int currentMonths, int bestMonths,@NullableDateOnlyConverter() DateTime? lastMonth, int freezesLeft
});




}
/// @nodoc
class _$StreakCopyWithImpl<$Res>
    implements $StreakCopyWith<$Res> {
  _$StreakCopyWithImpl(this._self, this._then);

  final Streak _self;
  final $Res Function(Streak) _then;

/// Create a copy of Streak
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? currentMonths = null,Object? bestMonths = null,Object? lastMonth = freezed,Object? freezesLeft = null,}) {
  return _then(Streak(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,currentMonths: null == currentMonths ? _self.currentMonths : currentMonths // ignore: cast_nullable_to_non_nullable
as int,bestMonths: null == bestMonths ? _self.bestMonths : bestMonths // ignore: cast_nullable_to_non_nullable
as int,lastMonth: freezed == lastMonth ? _self.lastMonth : lastMonth // ignore: cast_nullable_to_non_nullable
as DateTime?,freezesLeft: null == freezesLeft ? _self.freezesLeft : freezesLeft // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Streak].
extension StreakPatterns on Streak {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Streak value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Streak() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Streak value)  $default,){
final _that = this;
switch (_that) {
case _Streak():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Streak value)?  $default,){
final _that = this;
switch (_that) {
case _Streak() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  int currentMonths,  int bestMonths, @NullableDateOnlyConverter()  DateTime? lastMonth,  int freezesLeft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Streak() when $default != null:
return $default(_that.userId,_that.currentMonths,_that.bestMonths,_that.lastMonth,_that.freezesLeft);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  int currentMonths,  int bestMonths, @NullableDateOnlyConverter()  DateTime? lastMonth,  int freezesLeft)  $default,) {final _that = this;
switch (_that) {
case _Streak():
return $default(_that.userId,_that.currentMonths,_that.bestMonths,_that.lastMonth,_that.freezesLeft);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  int currentMonths,  int bestMonths, @NullableDateOnlyConverter()  DateTime? lastMonth,  int freezesLeft)?  $default,) {final _that = this;
switch (_that) {
case _Streak() when $default != null:
return $default(_that.userId,_that.currentMonths,_that.bestMonths,_that.lastMonth,_that.freezesLeft);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Streak extends Streak {
  const _Streak({required this.userId, this.currentMonths = 0, this.bestMonths = 0, @NullableDateOnlyConverter() this.lastMonth, this.freezesLeft = 1}): super._();
  factory _Streak.fromJson(Map<String, dynamic> json) => _$StreakFromJson(json);

@override final  String userId;
@override@JsonKey() final  int currentMonths;
@override@JsonKey() final  int bestMonths;
@override@NullableDateOnlyConverter() final  DateTime? lastMonth;
@override@JsonKey() final  int freezesLeft;

/// Create a copy of Streak
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StreakCopyWith<_Streak> get copyWith => __$StreakCopyWithImpl<_Streak>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StreakToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Streak&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.currentMonths, currentMonths) || other.currentMonths == currentMonths)&&(identical(other.bestMonths, bestMonths) || other.bestMonths == bestMonths)&&(identical(other.lastMonth, lastMonth) || other.lastMonth == lastMonth)&&(identical(other.freezesLeft, freezesLeft) || other.freezesLeft == freezesLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,currentMonths,bestMonths,lastMonth,freezesLeft);
}

@override
String toString() {
    return 'Streak(userId: $userId, currentMonths: $currentMonths, bestMonths: $bestMonths, lastMonth: $lastMonth, freezesLeft: $freezesLeft)';
}


}

/// @nodoc
abstract mixin class _$StreakCopyWith<$Res> implements $StreakCopyWith<$Res> {
  factory _$StreakCopyWith(_Streak value, $Res Function(_Streak) _then) = __$StreakCopyWithImpl;
@override @useResult
$Res call({
 String userId, int currentMonths, int bestMonths,@NullableDateOnlyConverter() DateTime? lastMonth, int freezesLeft
});




}
/// @nodoc
class __$StreakCopyWithImpl<$Res>
    implements _$StreakCopyWith<$Res> {
  __$StreakCopyWithImpl(this._self, this._then);

  final _Streak _self;
  final $Res Function(_Streak) _then;

/// Create a copy of Streak
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? currentMonths = null,Object? bestMonths = null,Object? lastMonth = freezed,Object? freezesLeft = null,}) {
  return _then(_Streak(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,currentMonths: null == currentMonths ? _self.currentMonths : currentMonths // ignore: cast_nullable_to_non_nullable
as int,bestMonths: null == bestMonths ? _self.bestMonths : bestMonths // ignore: cast_nullable_to_non_nullable
as int,lastMonth: freezed == lastMonth ? _self.lastMonth : lastMonth // ignore: cast_nullable_to_non_nullable
as DateTime?,freezesLeft: null == freezesLeft ? _self.freezesLeft : freezesLeft // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
