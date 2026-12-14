// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'faq_articles.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FaqArticle {

 String get id; String get topic; String get title; String get bodyMd; String? get actionLabel; String? get actionDeepLink; List<String> get relatedIds; bool get isPopular; int get helpfulYes; int get helpfulNo; DateTime get updatedAt;
/// Create a copy of FaqArticle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FaqArticleCopyWith<FaqArticle> get copyWith => _$FaqArticleCopyWithImpl<FaqArticle>(this as FaqArticle, _$identity);

  /// Serializes this FaqArticle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FaqArticle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FaqArticle&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.bodyMd, _this.bodyMd) || other.bodyMd == _this.bodyMd)&&(identical(other.actionLabel, _this.actionLabel) || other.actionLabel == _this.actionLabel)&&(identical(other.actionDeepLink, _this.actionDeepLink) || other.actionDeepLink == _this.actionDeepLink)&&const DeepCollectionEquality().equals(other.relatedIds, _this.relatedIds)&&(identical(other.isPopular, _this.isPopular) || other.isPopular == _this.isPopular)&&(identical(other.helpfulYes, _this.helpfulYes) || other.helpfulYes == _this.helpfulYes)&&(identical(other.helpfulNo, _this.helpfulNo) || other.helpfulNo == _this.helpfulNo)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FaqArticle;
  return Object.hash(runtimeType,_this.id,_this.topic,_this.title,_this.bodyMd,_this.actionLabel,_this.actionDeepLink,const DeepCollectionEquality().hash(_this.relatedIds),_this.isPopular,_this.helpfulYes,_this.helpfulNo,_this.updatedAt);
}

@override
String toString() {
  final _this = this as FaqArticle;
  return 'FaqArticle(id: ${_this.id}, topic: ${_this.topic}, title: ${_this.title}, bodyMd: ${_this.bodyMd}, actionLabel: ${_this.actionLabel}, actionDeepLink: ${_this.actionDeepLink}, relatedIds: ${_this.relatedIds}, isPopular: ${_this.isPopular}, helpfulYes: ${_this.helpfulYes}, helpfulNo: ${_this.helpfulNo}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $FaqArticleCopyWith<$Res>  {
  factory $FaqArticleCopyWith(FaqArticle value, $Res Function(FaqArticle) _then) = _$FaqArticleCopyWithImpl;
@useResult
$Res call({
 String id, String topic, String title, String bodyMd, String? actionLabel, String? actionDeepLink, List<String> relatedIds, bool isPopular, int helpfulYes, int helpfulNo, DateTime updatedAt
});




}
/// @nodoc
class _$FaqArticleCopyWithImpl<$Res>
    implements $FaqArticleCopyWith<$Res> {
  _$FaqArticleCopyWithImpl(this._self, this._then);

  final FaqArticle _self;
  final $Res Function(FaqArticle) _then;

/// Create a copy of FaqArticle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? topic = null,Object? title = null,Object? bodyMd = null,Object? actionLabel = freezed,Object? actionDeepLink = freezed,Object? relatedIds = null,Object? isPopular = null,Object? helpfulYes = null,Object? helpfulNo = null,Object? updatedAt = null,}) {
  return _then(FaqArticle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,bodyMd: null == bodyMd ? _self.bodyMd : bodyMd // ignore: cast_nullable_to_non_nullable
as String,actionLabel: freezed == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String?,actionDeepLink: freezed == actionDeepLink ? _self.actionDeepLink : actionDeepLink // ignore: cast_nullable_to_non_nullable
as String?,relatedIds: null == relatedIds ? _self.relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,isPopular: null == isPopular ? _self.isPopular : isPopular // ignore: cast_nullable_to_non_nullable
as bool,helpfulYes: null == helpfulYes ? _self.helpfulYes : helpfulYes // ignore: cast_nullable_to_non_nullable
as int,helpfulNo: null == helpfulNo ? _self.helpfulNo : helpfulNo // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [FaqArticle].
extension FaqArticlePatterns on FaqArticle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FaqArticle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FaqArticle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FaqArticle value)  $default,){
final _that = this;
switch (_that) {
case _FaqArticle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FaqArticle value)?  $default,){
final _that = this;
switch (_that) {
case _FaqArticle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String topic,  String title,  String bodyMd,  String? actionLabel,  String? actionDeepLink,  List<String> relatedIds,  bool isPopular,  int helpfulYes,  int helpfulNo,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FaqArticle() when $default != null:
return $default(_that.id,_that.topic,_that.title,_that.bodyMd,_that.actionLabel,_that.actionDeepLink,_that.relatedIds,_that.isPopular,_that.helpfulYes,_that.helpfulNo,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String topic,  String title,  String bodyMd,  String? actionLabel,  String? actionDeepLink,  List<String> relatedIds,  bool isPopular,  int helpfulYes,  int helpfulNo,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _FaqArticle():
return $default(_that.id,_that.topic,_that.title,_that.bodyMd,_that.actionLabel,_that.actionDeepLink,_that.relatedIds,_that.isPopular,_that.helpfulYes,_that.helpfulNo,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String topic,  String title,  String bodyMd,  String? actionLabel,  String? actionDeepLink,  List<String> relatedIds,  bool isPopular,  int helpfulYes,  int helpfulNo,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _FaqArticle() when $default != null:
return $default(_that.id,_that.topic,_that.title,_that.bodyMd,_that.actionLabel,_that.actionDeepLink,_that.relatedIds,_that.isPopular,_that.helpfulYes,_that.helpfulNo,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _FaqArticle extends FaqArticle {
  const _FaqArticle({required this.id, required this.topic, required this.title, required this.bodyMd, this.actionLabel, this.actionDeepLink,  List<String> relatedIds = const <String>[], this.isPopular = false, this.helpfulYes = 0, this.helpfulNo = 0, required this.updatedAt}): _relatedIds = relatedIds,super._();
  factory _FaqArticle.fromJson(Map<String, dynamic> json) => _$FaqArticleFromJson(json);

@override final  String id;
@override final  String topic;
@override final  String title;
@override final  String bodyMd;
@override final  String? actionLabel;
@override final  String? actionDeepLink;
 final  List<String> _relatedIds;
@override@JsonKey() List<String> get relatedIds {
  if (_relatedIds is EqualUnmodifiableListView) return _relatedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_relatedIds);
}

@override@JsonKey() final  bool isPopular;
@override@JsonKey() final  int helpfulYes;
@override@JsonKey() final  int helpfulNo;
@override final  DateTime updatedAt;

/// Create a copy of FaqArticle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FaqArticleCopyWith<_FaqArticle> get copyWith => __$FaqArticleCopyWithImpl<_FaqArticle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FaqArticleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FaqArticle&&(identical(other.id, id) || other.id == id)&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.title, title) || other.title == title)&&(identical(other.bodyMd, bodyMd) || other.bodyMd == bodyMd)&&(identical(other.actionLabel, actionLabel) || other.actionLabel == actionLabel)&&(identical(other.actionDeepLink, actionDeepLink) || other.actionDeepLink == actionDeepLink)&&const DeepCollectionEquality().equals(other.relatedIds, _relatedIds)&&(identical(other.isPopular, isPopular) || other.isPopular == isPopular)&&(identical(other.helpfulYes, helpfulYes) || other.helpfulYes == helpfulYes)&&(identical(other.helpfulNo, helpfulNo) || other.helpfulNo == helpfulNo)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,topic,title,bodyMd,actionLabel,actionDeepLink,const DeepCollectionEquality().hash(_relatedIds),isPopular,helpfulYes,helpfulNo,updatedAt);
}

@override
String toString() {
    return 'FaqArticle(id: $id, topic: $topic, title: $title, bodyMd: $bodyMd, actionLabel: $actionLabel, actionDeepLink: $actionDeepLink, relatedIds: $relatedIds, isPopular: $isPopular, helpfulYes: $helpfulYes, helpfulNo: $helpfulNo, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$FaqArticleCopyWith<$Res> implements $FaqArticleCopyWith<$Res> {
  factory _$FaqArticleCopyWith(_FaqArticle value, $Res Function(_FaqArticle) _then) = __$FaqArticleCopyWithImpl;
@override @useResult
$Res call({
 String id, String topic, String title, String bodyMd, String? actionLabel, String? actionDeepLink, List<String> relatedIds, bool isPopular, int helpfulYes, int helpfulNo, DateTime updatedAt
});




}
/// @nodoc
class __$FaqArticleCopyWithImpl<$Res>
    implements _$FaqArticleCopyWith<$Res> {
  __$FaqArticleCopyWithImpl(this._self, this._then);

  final _FaqArticle _self;
  final $Res Function(_FaqArticle) _then;

/// Create a copy of FaqArticle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? topic = null,Object? title = null,Object? bodyMd = null,Object? actionLabel = freezed,Object? actionDeepLink = freezed,Object? relatedIds = null,Object? isPopular = null,Object? helpfulYes = null,Object? helpfulNo = null,Object? updatedAt = null,}) {
  return _then(_FaqArticle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,bodyMd: null == bodyMd ? _self.bodyMd : bodyMd // ignore: cast_nullable_to_non_nullable
as String,actionLabel: freezed == actionLabel ? _self.actionLabel : actionLabel // ignore: cast_nullable_to_non_nullable
as String?,actionDeepLink: freezed == actionDeepLink ? _self.actionDeepLink : actionDeepLink // ignore: cast_nullable_to_non_nullable
as String?,relatedIds: null == relatedIds ? _self._relatedIds : relatedIds // ignore: cast_nullable_to_non_nullable
as List<String>,isPopular: null == isPopular ? _self.isPopular : isPopular // ignore: cast_nullable_to_non_nullable
as bool,helpfulYes: null == helpfulYes ? _self.helpfulYes : helpfulYes // ignore: cast_nullable_to_non_nullable
as int,helpfulNo: null == helpfulNo ? _self.helpfulNo : helpfulNo // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
