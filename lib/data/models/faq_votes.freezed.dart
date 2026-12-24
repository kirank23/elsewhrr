// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'faq_votes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FaqVote {

 String get articleId; String get userId; bool get helpful;
/// Create a copy of FaqVote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FaqVoteCopyWith<FaqVote> get copyWith => _$FaqVoteCopyWithImpl<FaqVote>(this as FaqVote, _$identity);

  /// Serializes this FaqVote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FaqVote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FaqVote&&(identical(other.articleId, _this.articleId) || other.articleId == _this.articleId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.helpful, _this.helpful) || other.helpful == _this.helpful));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FaqVote;
  return Object.hash(runtimeType,_this.articleId,_this.userId,_this.helpful);
}

@override
String toString() {
  final _this = this as FaqVote;
  return 'FaqVote(articleId: ${_this.articleId}, userId: ${_this.userId}, helpful: ${_this.helpful})';
}


}

/// @nodoc
abstract mixin class $FaqVoteCopyWith<$Res>  {
  factory $FaqVoteCopyWith(FaqVote value, $Res Function(FaqVote) _then) = _$FaqVoteCopyWithImpl;
@useResult
$Res call({
 String articleId, String userId, bool helpful
});




}
/// @nodoc
class _$FaqVoteCopyWithImpl<$Res>
    implements $FaqVoteCopyWith<$Res> {
  _$FaqVoteCopyWithImpl(this._self, this._then);

  final FaqVote _self;
  final $Res Function(FaqVote) _then;

/// Create a copy of FaqVote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? articleId = null,Object? userId = null,Object? helpful = null,}) {
  return _then(FaqVote(
articleId: null == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,helpful: null == helpful ? _self.helpful : helpful // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FaqVote].
extension FaqVotePatterns on FaqVote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FaqVote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FaqVote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FaqVote value)  $default,){
final _that = this;
switch (_that) {
case _FaqVote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FaqVote value)?  $default,){
final _that = this;
switch (_that) {
case _FaqVote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String articleId,  String userId,  bool helpful)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FaqVote() when $default != null:
return $default(_that.articleId,_that.userId,_that.helpful);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String articleId,  String userId,  bool helpful)  $default,) {final _that = this;
switch (_that) {
case _FaqVote():
return $default(_that.articleId,_that.userId,_that.helpful);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String articleId,  String userId,  bool helpful)?  $default,) {final _that = this;
switch (_that) {
case _FaqVote() when $default != null:
return $default(_that.articleId,_that.userId,_that.helpful);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _FaqVote extends FaqVote {
  const _FaqVote({required this.articleId, required this.userId, required this.helpful}): super._();
  factory _FaqVote.fromJson(Map<String, dynamic> json) => _$FaqVoteFromJson(json);

@override final  String articleId;
@override final  String userId;
@override final  bool helpful;

/// Create a copy of FaqVote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FaqVoteCopyWith<_FaqVote> get copyWith => __$FaqVoteCopyWithImpl<_FaqVote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FaqVoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FaqVote&&(identical(other.articleId, articleId) || other.articleId == articleId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.helpful, helpful) || other.helpful == helpful));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,articleId,userId,helpful);
}

@override
String toString() {
    return 'FaqVote(articleId: $articleId, userId: $userId, helpful: $helpful)';
}


}

/// @nodoc
abstract mixin class _$FaqVoteCopyWith<$Res> implements $FaqVoteCopyWith<$Res> {
  factory _$FaqVoteCopyWith(_FaqVote value, $Res Function(_FaqVote) _then) = __$FaqVoteCopyWithImpl;
@override @useResult
$Res call({
 String articleId, String userId, bool helpful
});




}
/// @nodoc
class __$FaqVoteCopyWithImpl<$Res>
    implements _$FaqVoteCopyWith<$Res> {
  __$FaqVoteCopyWithImpl(this._self, this._then);

  final _FaqVote _self;
  final $Res Function(_FaqVote) _then;

/// Create a copy of FaqVote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? articleId = null,Object? userId = null,Object? helpful = null,}) {
  return _then(_FaqVote(
articleId: null == articleId ? _self.articleId : articleId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,helpful: null == helpful ? _self.helpful : helpful // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
