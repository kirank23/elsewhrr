// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guess_games.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GuessGame {

 String get id; String get cityId; String get imageUrl; String get answer; List<String> get acceptedAnswers; List<String> get clues; int get prizeCreditPaise;@DateOnlyConverter() DateTime get weekStart;
/// Create a copy of GuessGame
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuessGameCopyWith<GuessGame> get copyWith => _$GuessGameCopyWithImpl<GuessGame>(this as GuessGame, _$identity);

  /// Serializes this GuessGame to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GuessGame;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuessGame&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.answer, _this.answer) || other.answer == _this.answer)&&const DeepCollectionEquality().equals(other.acceptedAnswers, _this.acceptedAnswers)&&const DeepCollectionEquality().equals(other.clues, _this.clues)&&(identical(other.prizeCreditPaise, _this.prizeCreditPaise) || other.prizeCreditPaise == _this.prizeCreditPaise)&&(identical(other.weekStart, _this.weekStart) || other.weekStart == _this.weekStart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GuessGame;
  return Object.hash(runtimeType,_this.id,_this.cityId,_this.imageUrl,_this.answer,const DeepCollectionEquality().hash(_this.acceptedAnswers),const DeepCollectionEquality().hash(_this.clues),_this.prizeCreditPaise,_this.weekStart);
}

@override
String toString() {
  final _this = this as GuessGame;
  return 'GuessGame(id: ${_this.id}, cityId: ${_this.cityId}, imageUrl: ${_this.imageUrl}, answer: ${_this.answer}, acceptedAnswers: ${_this.acceptedAnswers}, clues: ${_this.clues}, prizeCreditPaise: ${_this.prizeCreditPaise}, weekStart: ${_this.weekStart})';
}


}

/// @nodoc
abstract mixin class $GuessGameCopyWith<$Res>  {
  factory $GuessGameCopyWith(GuessGame value, $Res Function(GuessGame) _then) = _$GuessGameCopyWithImpl;
@useResult
$Res call({
 String id, String cityId, String imageUrl, String answer, List<String> acceptedAnswers, List<String> clues, int prizeCreditPaise,@DateOnlyConverter() DateTime weekStart
});




}
/// @nodoc
class _$GuessGameCopyWithImpl<$Res>
    implements $GuessGameCopyWith<$Res> {
  _$GuessGameCopyWithImpl(this._self, this._then);

  final GuessGame _self;
  final $Res Function(GuessGame) _then;

/// Create a copy of GuessGame
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? cityId = null,Object? imageUrl = null,Object? answer = null,Object? acceptedAnswers = null,Object? clues = null,Object? prizeCreditPaise = null,Object? weekStart = null,}) {
  return _then(GuessGame(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,acceptedAnswers: null == acceptedAnswers ? _self.acceptedAnswers : acceptedAnswers // ignore: cast_nullable_to_non_nullable
as List<String>,clues: null == clues ? _self.clues : clues // ignore: cast_nullable_to_non_nullable
as List<String>,prizeCreditPaise: null == prizeCreditPaise ? _self.prizeCreditPaise : prizeCreditPaise // ignore: cast_nullable_to_non_nullable
as int,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [GuessGame].
extension GuessGamePatterns on GuessGame {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuessGame value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuessGame() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuessGame value)  $default,){
final _that = this;
switch (_that) {
case _GuessGame():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuessGame value)?  $default,){
final _that = this;
switch (_that) {
case _GuessGame() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String cityId,  String imageUrl,  String answer,  List<String> acceptedAnswers,  List<String> clues,  int prizeCreditPaise, @DateOnlyConverter()  DateTime weekStart)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuessGame() when $default != null:
return $default(_that.id,_that.cityId,_that.imageUrl,_that.answer,_that.acceptedAnswers,_that.clues,_that.prizeCreditPaise,_that.weekStart);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String cityId,  String imageUrl,  String answer,  List<String> acceptedAnswers,  List<String> clues,  int prizeCreditPaise, @DateOnlyConverter()  DateTime weekStart)  $default,) {final _that = this;
switch (_that) {
case _GuessGame():
return $default(_that.id,_that.cityId,_that.imageUrl,_that.answer,_that.acceptedAnswers,_that.clues,_that.prizeCreditPaise,_that.weekStart);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String cityId,  String imageUrl,  String answer,  List<String> acceptedAnswers,  List<String> clues,  int prizeCreditPaise, @DateOnlyConverter()  DateTime weekStart)?  $default,) {final _that = this;
switch (_that) {
case _GuessGame() when $default != null:
return $default(_that.id,_that.cityId,_that.imageUrl,_that.answer,_that.acceptedAnswers,_that.clues,_that.prizeCreditPaise,_that.weekStart);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _GuessGame extends GuessGame {
  const _GuessGame({required this.id, required this.cityId, required this.imageUrl, required this.answer, required  List<String> acceptedAnswers, required  List<String> clues, this.prizeCreditPaise = 5000, @DateOnlyConverter() required this.weekStart}): _acceptedAnswers = acceptedAnswers,_clues = clues,super._();
  factory _GuessGame.fromJson(Map<String, dynamic> json) => _$GuessGameFromJson(json);

@override final  String id;
@override final  String cityId;
@override final  String imageUrl;
@override final  String answer;
 final  List<String> _acceptedAnswers;
@override List<String> get acceptedAnswers {
  if (_acceptedAnswers is EqualUnmodifiableListView) return _acceptedAnswers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_acceptedAnswers);
}

 final  List<String> _clues;
@override List<String> get clues {
  if (_clues is EqualUnmodifiableListView) return _clues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_clues);
}

@override@JsonKey() final  int prizeCreditPaise;
@override@DateOnlyConverter() final  DateTime weekStart;

/// Create a copy of GuessGame
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuessGameCopyWith<_GuessGame> get copyWith => __$GuessGameCopyWithImpl<_GuessGame>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuessGameToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuessGame&&(identical(other.id, id) || other.id == id)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.answer, answer) || other.answer == answer)&&const DeepCollectionEquality().equals(other.acceptedAnswers, _acceptedAnswers)&&const DeepCollectionEquality().equals(other.clues, _clues)&&(identical(other.prizeCreditPaise, prizeCreditPaise) || other.prizeCreditPaise == prizeCreditPaise)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,cityId,imageUrl,answer,const DeepCollectionEquality().hash(_acceptedAnswers),const DeepCollectionEquality().hash(_clues),prizeCreditPaise,weekStart);
}

@override
String toString() {
    return 'GuessGame(id: $id, cityId: $cityId, imageUrl: $imageUrl, answer: $answer, acceptedAnswers: $acceptedAnswers, clues: $clues, prizeCreditPaise: $prizeCreditPaise, weekStart: $weekStart)';
}


}

/// @nodoc
abstract mixin class _$GuessGameCopyWith<$Res> implements $GuessGameCopyWith<$Res> {
  factory _$GuessGameCopyWith(_GuessGame value, $Res Function(_GuessGame) _then) = __$GuessGameCopyWithImpl;
@override @useResult
$Res call({
 String id, String cityId, String imageUrl, String answer, List<String> acceptedAnswers, List<String> clues, int prizeCreditPaise,@DateOnlyConverter() DateTime weekStart
});




}
/// @nodoc
class __$GuessGameCopyWithImpl<$Res>
    implements _$GuessGameCopyWith<$Res> {
  __$GuessGameCopyWithImpl(this._self, this._then);

  final _GuessGame _self;
  final $Res Function(_GuessGame) _then;

/// Create a copy of GuessGame
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? cityId = null,Object? imageUrl = null,Object? answer = null,Object? acceptedAnswers = null,Object? clues = null,Object? prizeCreditPaise = null,Object? weekStart = null,}) {
  return _then(_GuessGame(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String,acceptedAnswers: null == acceptedAnswers ? _self._acceptedAnswers : acceptedAnswers // ignore: cast_nullable_to_non_nullable
as List<String>,clues: null == clues ? _self._clues : clues // ignore: cast_nullable_to_non_nullable
as List<String>,prizeCreditPaise: null == prizeCreditPaise ? _self.prizeCreditPaise : prizeCreditPaise // ignore: cast_nullable_to_non_nullable
as int,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
