// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'story_cards.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoryCard {

 String get id; String get experienceId; String get title; String get body; String? get imageUrl;
/// Create a copy of StoryCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoryCardCopyWith<StoryCard> get copyWith => _$StoryCardCopyWithImpl<StoryCard>(this as StoryCard, _$identity);

  /// Serializes this StoryCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StoryCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoryCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StoryCard;
  return Object.hash(runtimeType,_this.id,_this.experienceId,_this.title,_this.body,_this.imageUrl);
}

@override
String toString() {
  final _this = this as StoryCard;
  return 'StoryCard(id: ${_this.id}, experienceId: ${_this.experienceId}, title: ${_this.title}, body: ${_this.body}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $StoryCardCopyWith<$Res>  {
  factory $StoryCardCopyWith(StoryCard value, $Res Function(StoryCard) _then) = _$StoryCardCopyWithImpl;
@useResult
$Res call({
 String id, String experienceId, String title, String body, String? imageUrl
});




}
/// @nodoc
class _$StoryCardCopyWithImpl<$Res>
    implements $StoryCardCopyWith<$Res> {
  _$StoryCardCopyWithImpl(this._self, this._then);

  final StoryCard _self;
  final $Res Function(StoryCard) _then;

/// Create a copy of StoryCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? experienceId = null,Object? title = null,Object? body = null,Object? imageUrl = freezed,}) {
  return _then(StoryCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StoryCard].
extension StoryCardPatterns on StoryCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoryCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoryCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoryCard value)  $default,){
final _that = this;
switch (_that) {
case _StoryCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoryCard value)?  $default,){
final _that = this;
switch (_that) {
case _StoryCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String experienceId,  String title,  String body,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoryCard() when $default != null:
return $default(_that.id,_that.experienceId,_that.title,_that.body,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String experienceId,  String title,  String body,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _StoryCard():
return $default(_that.id,_that.experienceId,_that.title,_that.body,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String experienceId,  String title,  String body,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _StoryCard() when $default != null:
return $default(_that.id,_that.experienceId,_that.title,_that.body,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _StoryCard extends StoryCard {
  const _StoryCard({required this.id, required this.experienceId, required this.title, required this.body, this.imageUrl}): super._();
  factory _StoryCard.fromJson(Map<String, dynamic> json) => _$StoryCardFromJson(json);

@override final  String id;
@override final  String experienceId;
@override final  String title;
@override final  String body;
@override final  String? imageUrl;

/// Create a copy of StoryCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoryCardCopyWith<_StoryCard> get copyWith => __$StoryCardCopyWithImpl<_StoryCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoryCardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoryCard&&(identical(other.id, id) || other.id == id)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,experienceId,title,body,imageUrl);
}

@override
String toString() {
    return 'StoryCard(id: $id, experienceId: $experienceId, title: $title, body: $body, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$StoryCardCopyWith<$Res> implements $StoryCardCopyWith<$Res> {
  factory _$StoryCardCopyWith(_StoryCard value, $Res Function(_StoryCard) _then) = __$StoryCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String experienceId, String title, String body, String? imageUrl
});




}
/// @nodoc
class __$StoryCardCopyWithImpl<$Res>
    implements _$StoryCardCopyWith<$Res> {
  __$StoryCardCopyWithImpl(this._self, this._then);

  final _StoryCard _self;
  final $Res Function(_StoryCard) _then;

/// Create a copy of StoryCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? experienceId = null,Object? title = null,Object? body = null,Object? imageUrl = freezed,}) {
  return _then(_StoryCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
