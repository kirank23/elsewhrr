// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_story_cards.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserStoryCard {

 String get userId; String get storyCardId; DateTime get unlockedAt;
/// Create a copy of UserStoryCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserStoryCardCopyWith<UserStoryCard> get copyWith => _$UserStoryCardCopyWithImpl<UserStoryCard>(this as UserStoryCard, _$identity);

  /// Serializes this UserStoryCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserStoryCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserStoryCard&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.storyCardId, _this.storyCardId) || other.storyCardId == _this.storyCardId)&&(identical(other.unlockedAt, _this.unlockedAt) || other.unlockedAt == _this.unlockedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserStoryCard;
  return Object.hash(runtimeType,_this.userId,_this.storyCardId,_this.unlockedAt);
}

@override
String toString() {
  final _this = this as UserStoryCard;
  return 'UserStoryCard(userId: ${_this.userId}, storyCardId: ${_this.storyCardId}, unlockedAt: ${_this.unlockedAt})';
}


}

/// @nodoc
abstract mixin class $UserStoryCardCopyWith<$Res>  {
  factory $UserStoryCardCopyWith(UserStoryCard value, $Res Function(UserStoryCard) _then) = _$UserStoryCardCopyWithImpl;
@useResult
$Res call({
 String userId, String storyCardId, DateTime unlockedAt
});




}
/// @nodoc
class _$UserStoryCardCopyWithImpl<$Res>
    implements $UserStoryCardCopyWith<$Res> {
  _$UserStoryCardCopyWithImpl(this._self, this._then);

  final UserStoryCard _self;
  final $Res Function(UserStoryCard) _then;

/// Create a copy of UserStoryCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? storyCardId = null,Object? unlockedAt = null,}) {
  return _then(UserStoryCard(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,storyCardId: null == storyCardId ? _self.storyCardId : storyCardId // ignore: cast_nullable_to_non_nullable
as String,unlockedAt: null == unlockedAt ? _self.unlockedAt : unlockedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [UserStoryCard].
extension UserStoryCardPatterns on UserStoryCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserStoryCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserStoryCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserStoryCard value)  $default,){
final _that = this;
switch (_that) {
case _UserStoryCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserStoryCard value)?  $default,){
final _that = this;
switch (_that) {
case _UserStoryCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String storyCardId,  DateTime unlockedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserStoryCard() when $default != null:
return $default(_that.userId,_that.storyCardId,_that.unlockedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String storyCardId,  DateTime unlockedAt)  $default,) {final _that = this;
switch (_that) {
case _UserStoryCard():
return $default(_that.userId,_that.storyCardId,_that.unlockedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String storyCardId,  DateTime unlockedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserStoryCard() when $default != null:
return $default(_that.userId,_that.storyCardId,_that.unlockedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _UserStoryCard extends UserStoryCard {
  const _UserStoryCard({required this.userId, required this.storyCardId, required this.unlockedAt}): super._();
  factory _UserStoryCard.fromJson(Map<String, dynamic> json) => _$UserStoryCardFromJson(json);

@override final  String userId;
@override final  String storyCardId;
@override final  DateTime unlockedAt;

/// Create a copy of UserStoryCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserStoryCardCopyWith<_UserStoryCard> get copyWith => __$UserStoryCardCopyWithImpl<_UserStoryCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserStoryCardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserStoryCard&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.storyCardId, storyCardId) || other.storyCardId == storyCardId)&&(identical(other.unlockedAt, unlockedAt) || other.unlockedAt == unlockedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,storyCardId,unlockedAt);
}

@override
String toString() {
    return 'UserStoryCard(userId: $userId, storyCardId: $storyCardId, unlockedAt: $unlockedAt)';
}


}

/// @nodoc
abstract mixin class _$UserStoryCardCopyWith<$Res> implements $UserStoryCardCopyWith<$Res> {
  factory _$UserStoryCardCopyWith(_UserStoryCard value, $Res Function(_UserStoryCard) _then) = __$UserStoryCardCopyWithImpl;
@override @useResult
$Res call({
 String userId, String storyCardId, DateTime unlockedAt
});




}
/// @nodoc
class __$UserStoryCardCopyWithImpl<$Res>
    implements _$UserStoryCardCopyWith<$Res> {
  __$UserStoryCardCopyWithImpl(this._self, this._then);

  final _UserStoryCard _self;
  final $Res Function(_UserStoryCard) _then;

/// Create a copy of UserStoryCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? storyCardId = null,Object? unlockedAt = null,}) {
  return _then(_UserStoryCard(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,storyCardId: null == storyCardId ? _self.storyCardId : storyCardId // ignore: cast_nullable_to_non_nullable
as String,unlockedAt: null == unlockedAt ? _self.unlockedAt : unlockedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
