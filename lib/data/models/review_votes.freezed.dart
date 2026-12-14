// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_votes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReviewVote {

 String get reviewId; String get userId;
/// Create a copy of ReviewVote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewVoteCopyWith<ReviewVote> get copyWith => _$ReviewVoteCopyWithImpl<ReviewVote>(this as ReviewVote, _$identity);

  /// Serializes this ReviewVote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReviewVote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewVote&&(identical(other.reviewId, _this.reviewId) || other.reviewId == _this.reviewId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReviewVote;
  return Object.hash(runtimeType,_this.reviewId,_this.userId);
}

@override
String toString() {
  final _this = this as ReviewVote;
  return 'ReviewVote(reviewId: ${_this.reviewId}, userId: ${_this.userId})';
}


}

/// @nodoc
abstract mixin class $ReviewVoteCopyWith<$Res>  {
  factory $ReviewVoteCopyWith(ReviewVote value, $Res Function(ReviewVote) _then) = _$ReviewVoteCopyWithImpl;
@useResult
$Res call({
 String reviewId, String userId
});




}
/// @nodoc
class _$ReviewVoteCopyWithImpl<$Res>
    implements $ReviewVoteCopyWith<$Res> {
  _$ReviewVoteCopyWithImpl(this._self, this._then);

  final ReviewVote _self;
  final $Res Function(ReviewVote) _then;

/// Create a copy of ReviewVote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reviewId = null,Object? userId = null,}) {
  return _then(ReviewVote(
reviewId: null == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewVote].
extension ReviewVotePatterns on ReviewVote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewVote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewVote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewVote value)  $default,){
final _that = this;
switch (_that) {
case _ReviewVote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewVote value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewVote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reviewId,  String userId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewVote() when $default != null:
return $default(_that.reviewId,_that.userId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reviewId,  String userId)  $default,) {final _that = this;
switch (_that) {
case _ReviewVote():
return $default(_that.reviewId,_that.userId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reviewId,  String userId)?  $default,) {final _that = this;
switch (_that) {
case _ReviewVote() when $default != null:
return $default(_that.reviewId,_that.userId);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ReviewVote extends ReviewVote {
  const _ReviewVote({required this.reviewId, required this.userId}): super._();
  factory _ReviewVote.fromJson(Map<String, dynamic> json) => _$ReviewVoteFromJson(json);

@override final  String reviewId;
@override final  String userId;

/// Create a copy of ReviewVote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewVoteCopyWith<_ReviewVote> get copyWith => __$ReviewVoteCopyWithImpl<_ReviewVote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReviewVoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewVote&&(identical(other.reviewId, reviewId) || other.reviewId == reviewId)&&(identical(other.userId, userId) || other.userId == userId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reviewId,userId);
}

@override
String toString() {
    return 'ReviewVote(reviewId: $reviewId, userId: $userId)';
}


}

/// @nodoc
abstract mixin class _$ReviewVoteCopyWith<$Res> implements $ReviewVoteCopyWith<$Res> {
  factory _$ReviewVoteCopyWith(_ReviewVote value, $Res Function(_ReviewVote) _then) = __$ReviewVoteCopyWithImpl;
@override @useResult
$Res call({
 String reviewId, String userId
});




}
/// @nodoc
class __$ReviewVoteCopyWithImpl<$Res>
    implements _$ReviewVoteCopyWith<$Res> {
  __$ReviewVoteCopyWithImpl(this._self, this._then);

  final _ReviewVote _self;
  final $Res Function(_ReviewVote) _then;

/// Create a copy of ReviewVote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reviewId = null,Object? userId = null,}) {
  return _then(_ReviewVote(
reviewId: null == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
