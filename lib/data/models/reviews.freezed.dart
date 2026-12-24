// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reviews.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Review {

 String get id; String get bookingId; String get experienceId; String get userId; int get rating; List<String> get tags; String? get body; List<String> get photoUrls; bool get showName; String? get hostReply; DateTime? get hostRepliedAt; int get helpfulCount; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewCopyWith<Review> get copyWith => _$ReviewCopyWithImpl<Review>(this as Review, _$identity);

  /// Serializes this Review to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Review;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Review&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.body, _this.body) || other.body == _this.body)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls)&&(identical(other.showName, _this.showName) || other.showName == _this.showName)&&(identical(other.hostReply, _this.hostReply) || other.hostReply == _this.hostReply)&&(identical(other.hostRepliedAt, _this.hostRepliedAt) || other.hostRepliedAt == _this.hostRepliedAt)&&(identical(other.helpfulCount, _this.helpfulCount) || other.helpfulCount == _this.helpfulCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Review;
  return Object.hash(runtimeType,_this.id,_this.bookingId,_this.experienceId,_this.userId,_this.rating,const DeepCollectionEquality().hash(_this.tags),_this.body,const DeepCollectionEquality().hash(_this.photoUrls),_this.showName,_this.hostReply,_this.hostRepliedAt,_this.helpfulCount,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Review;
  return 'Review(id: ${_this.id}, bookingId: ${_this.bookingId}, experienceId: ${_this.experienceId}, userId: ${_this.userId}, rating: ${_this.rating}, tags: ${_this.tags}, body: ${_this.body}, photoUrls: ${_this.photoUrls}, showName: ${_this.showName}, hostReply: ${_this.hostReply}, hostRepliedAt: ${_this.hostRepliedAt}, helpfulCount: ${_this.helpfulCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ReviewCopyWith<$Res>  {
  factory $ReviewCopyWith(Review value, $Res Function(Review) _then) = _$ReviewCopyWithImpl;
@useResult
$Res call({
 String id, String bookingId, String experienceId, String userId, int rating, List<String> tags, String? body, List<String> photoUrls, bool showName, String? hostReply, DateTime? hostRepliedAt, int helpfulCount, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$ReviewCopyWithImpl<$Res>
    implements $ReviewCopyWith<$Res> {
  _$ReviewCopyWithImpl(this._self, this._then);

  final Review _self;
  final $Res Function(Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingId = null,Object? experienceId = null,Object? userId = null,Object? rating = null,Object? tags = null,Object? body = freezed,Object? photoUrls = null,Object? showName = null,Object? hostReply = freezed,Object? hostRepliedAt = freezed,Object? helpfulCount = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,showName: null == showName ? _self.showName : showName // ignore: cast_nullable_to_non_nullable
as bool,hostReply: freezed == hostReply ? _self.hostReply : hostReply // ignore: cast_nullable_to_non_nullable
as String?,hostRepliedAt: freezed == hostRepliedAt ? _self.hostRepliedAt : hostRepliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,helpfulCount: null == helpfulCount ? _self.helpfulCount : helpfulCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Review].
extension ReviewPatterns on Review {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Review value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Review value)  $default,){
final _that = this;
switch (_that) {
case _Review():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Review value)?  $default,){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingId,  String experienceId,  String userId,  int rating,  List<String> tags,  String? body,  List<String> photoUrls,  bool showName,  String? hostReply,  DateTime? hostRepliedAt,  int helpfulCount,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.bookingId,_that.experienceId,_that.userId,_that.rating,_that.tags,_that.body,_that.photoUrls,_that.showName,_that.hostReply,_that.hostRepliedAt,_that.helpfulCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingId,  String experienceId,  String userId,  int rating,  List<String> tags,  String? body,  List<String> photoUrls,  bool showName,  String? hostReply,  DateTime? hostRepliedAt,  int helpfulCount,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Review():
return $default(_that.id,_that.bookingId,_that.experienceId,_that.userId,_that.rating,_that.tags,_that.body,_that.photoUrls,_that.showName,_that.hostReply,_that.hostRepliedAt,_that.helpfulCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingId,  String experienceId,  String userId,  int rating,  List<String> tags,  String? body,  List<String> photoUrls,  bool showName,  String? hostReply,  DateTime? hostRepliedAt,  int helpfulCount,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.bookingId,_that.experienceId,_that.userId,_that.rating,_that.tags,_that.body,_that.photoUrls,_that.showName,_that.hostReply,_that.hostRepliedAt,_that.helpfulCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Review extends Review {
  const _Review({required this.id, required this.bookingId, required this.experienceId, required this.userId, required this.rating,  List<String> tags = const <String>[], this.body,  List<String> photoUrls = const <String>[], this.showName = true, this.hostReply, this.hostRepliedAt, this.helpfulCount = 0, required this.createdAt, required this.updatedAt}): _tags = tags,_photoUrls = photoUrls,super._();
  factory _Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);

@override final  String id;
@override final  String bookingId;
@override final  String experienceId;
@override final  String userId;
@override final  int rating;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  String? body;
 final  List<String> _photoUrls;
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}

@override@JsonKey() final  bool showName;
@override final  String? hostReply;
@override final  DateTime? hostRepliedAt;
@override@JsonKey() final  int helpfulCount;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewCopyWith<_Review> get copyWith => __$ReviewCopyWithImpl<_Review>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Review&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.rating, rating) || other.rating == rating)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.body, body) || other.body == body)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls)&&(identical(other.showName, showName) || other.showName == showName)&&(identical(other.hostReply, hostReply) || other.hostReply == hostReply)&&(identical(other.hostRepliedAt, hostRepliedAt) || other.hostRepliedAt == hostRepliedAt)&&(identical(other.helpfulCount, helpfulCount) || other.helpfulCount == helpfulCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingId,experienceId,userId,rating,const DeepCollectionEquality().hash(_tags),body,const DeepCollectionEquality().hash(_photoUrls),showName,hostReply,hostRepliedAt,helpfulCount,createdAt,updatedAt);
}

@override
String toString() {
    return 'Review(id: $id, bookingId: $bookingId, experienceId: $experienceId, userId: $userId, rating: $rating, tags: $tags, body: $body, photoUrls: $photoUrls, showName: $showName, hostReply: $hostReply, hostRepliedAt: $hostRepliedAt, helpfulCount: $helpfulCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ReviewCopyWith<$Res> implements $ReviewCopyWith<$Res> {
  factory _$ReviewCopyWith(_Review value, $Res Function(_Review) _then) = __$ReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingId, String experienceId, String userId, int rating, List<String> tags, String? body, List<String> photoUrls, bool showName, String? hostReply, DateTime? hostRepliedAt, int helpfulCount, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$ReviewCopyWithImpl<$Res>
    implements _$ReviewCopyWith<$Res> {
  __$ReviewCopyWithImpl(this._self, this._then);

  final _Review _self;
  final $Res Function(_Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingId = null,Object? experienceId = null,Object? userId = null,Object? rating = null,Object? tags = null,Object? body = freezed,Object? photoUrls = null,Object? showName = null,Object? hostReply = freezed,Object? hostRepliedAt = freezed,Object? helpfulCount = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,showName: null == showName ? _self.showName : showName // ignore: cast_nullable_to_non_nullable
as bool,hostReply: freezed == hostReply ? _self.hostReply : hostReply // ignore: cast_nullable_to_non_nullable
as String?,hostRepliedAt: freezed == hostRepliedAt ? _self.hostRepliedAt : hostRepliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,helpfulCount: null == helpfulCount ? _self.helpfulCount : helpfulCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
