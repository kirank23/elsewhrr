// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trivia_questions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TriviaQuestion {

 String get id; String get experienceId; String get question; List<String> get options; int get correctIndex; String get explanation; int get xp;
/// Create a copy of TriviaQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TriviaQuestionCopyWith<TriviaQuestion> get copyWith => _$TriviaQuestionCopyWithImpl<TriviaQuestion>(this as TriviaQuestion, _$identity);

  /// Serializes this TriviaQuestion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TriviaQuestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TriviaQuestion&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.question, _this.question) || other.question == _this.question)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.correctIndex, _this.correctIndex) || other.correctIndex == _this.correctIndex)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation)&&(identical(other.xp, _this.xp) || other.xp == _this.xp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TriviaQuestion;
  return Object.hash(runtimeType,_this.id,_this.experienceId,_this.question,const DeepCollectionEquality().hash(_this.options),_this.correctIndex,_this.explanation,_this.xp);
}

@override
String toString() {
  final _this = this as TriviaQuestion;
  return 'TriviaQuestion(id: ${_this.id}, experienceId: ${_this.experienceId}, question: ${_this.question}, options: ${_this.options}, correctIndex: ${_this.correctIndex}, explanation: ${_this.explanation}, xp: ${_this.xp})';
}


}

/// @nodoc
abstract mixin class $TriviaQuestionCopyWith<$Res>  {
  factory $TriviaQuestionCopyWith(TriviaQuestion value, $Res Function(TriviaQuestion) _then) = _$TriviaQuestionCopyWithImpl;
@useResult
$Res call({
 String id, String experienceId, String question, List<String> options, int correctIndex, String explanation, int xp
});




}
/// @nodoc
class _$TriviaQuestionCopyWithImpl<$Res>
    implements $TriviaQuestionCopyWith<$Res> {
  _$TriviaQuestionCopyWithImpl(this._self, this._then);

  final TriviaQuestion _self;
  final $Res Function(TriviaQuestion) _then;

/// Create a copy of TriviaQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? experienceId = null,Object? question = null,Object? options = null,Object? correctIndex = null,Object? explanation = null,Object? xp = null,}) {
  return _then(TriviaQuestion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TriviaQuestion].
extension TriviaQuestionPatterns on TriviaQuestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TriviaQuestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TriviaQuestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TriviaQuestion value)  $default,){
final _that = this;
switch (_that) {
case _TriviaQuestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TriviaQuestion value)?  $default,){
final _that = this;
switch (_that) {
case _TriviaQuestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String experienceId,  String question,  List<String> options,  int correctIndex,  String explanation,  int xp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TriviaQuestion() when $default != null:
return $default(_that.id,_that.experienceId,_that.question,_that.options,_that.correctIndex,_that.explanation,_that.xp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String experienceId,  String question,  List<String> options,  int correctIndex,  String explanation,  int xp)  $default,) {final _that = this;
switch (_that) {
case _TriviaQuestion():
return $default(_that.id,_that.experienceId,_that.question,_that.options,_that.correctIndex,_that.explanation,_that.xp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String experienceId,  String question,  List<String> options,  int correctIndex,  String explanation,  int xp)?  $default,) {final _that = this;
switch (_that) {
case _TriviaQuestion() when $default != null:
return $default(_that.id,_that.experienceId,_that.question,_that.options,_that.correctIndex,_that.explanation,_that.xp);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _TriviaQuestion extends TriviaQuestion {
  const _TriviaQuestion({required this.id, required this.experienceId, required this.question, required  List<String> options, required this.correctIndex, required this.explanation, this.xp = 10}): _options = options,super._();
  factory _TriviaQuestion.fromJson(Map<String, dynamic> json) => _$TriviaQuestionFromJson(json);

@override final  String id;
@override final  String experienceId;
@override final  String question;
 final  List<String> _options;
@override List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  int correctIndex;
@override final  String explanation;
@override@JsonKey() final  int xp;

/// Create a copy of TriviaQuestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TriviaQuestionCopyWith<_TriviaQuestion> get copyWith => __$TriviaQuestionCopyWithImpl<_TriviaQuestion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TriviaQuestionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TriviaQuestion&&(identical(other.id, id) || other.id == id)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.question, question) || other.question == question)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.correctIndex, correctIndex) || other.correctIndex == correctIndex)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.xp, xp) || other.xp == xp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,experienceId,question,const DeepCollectionEquality().hash(_options),correctIndex,explanation,xp);
}

@override
String toString() {
    return 'TriviaQuestion(id: $id, experienceId: $experienceId, question: $question, options: $options, correctIndex: $correctIndex, explanation: $explanation, xp: $xp)';
}


}

/// @nodoc
abstract mixin class _$TriviaQuestionCopyWith<$Res> implements $TriviaQuestionCopyWith<$Res> {
  factory _$TriviaQuestionCopyWith(_TriviaQuestion value, $Res Function(_TriviaQuestion) _then) = __$TriviaQuestionCopyWithImpl;
@override @useResult
$Res call({
 String id, String experienceId, String question, List<String> options, int correctIndex, String explanation, int xp
});




}
/// @nodoc
class __$TriviaQuestionCopyWithImpl<$Res>
    implements _$TriviaQuestionCopyWith<$Res> {
  __$TriviaQuestionCopyWithImpl(this._self, this._then);

  final _TriviaQuestion _self;
  final $Res Function(_TriviaQuestion) _then;

/// Create a copy of TriviaQuestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? experienceId = null,Object? question = null,Object? options = null,Object? correctIndex = null,Object? explanation = null,Object? xp = null,}) {
  return _then(_TriviaQuestion(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
