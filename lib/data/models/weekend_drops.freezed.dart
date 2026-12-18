// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekend_drops.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeekendDrop {

 String get id; String get cityId; String get title; String get body; String get deepLink; List<String> get categoryIds; bool get skipRecentBookers; DateTime get sendAt; DateTime? get sentAt; int? get recipients; String? get createdBy; DateTime get createdAt;
/// Create a copy of WeekendDrop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeekendDropCopyWith<WeekendDrop> get copyWith => _$WeekendDropCopyWithImpl<WeekendDrop>(this as WeekendDrop, _$identity);

  /// Serializes this WeekendDrop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeekendDrop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeekendDrop&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.deepLink, _this.deepLink) || other.deepLink == _this.deepLink)&&const DeepCollectionEquality().equals(other.categoryIds, _this.categoryIds)&&(identical(other.skipRecentBookers, _this.skipRecentBookers) || other.skipRecentBookers == _this.skipRecentBookers)&&(identical(other.sendAt, _this.sendAt) || other.sendAt == _this.sendAt)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&(identical(other.recipients, _this.recipients) || other.recipients == _this.recipients)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeekendDrop;
  return Object.hash(runtimeType,_this.id,_this.cityId,_this.title,_this.body,_this.deepLink,const DeepCollectionEquality().hash(_this.categoryIds),_this.skipRecentBookers,_this.sendAt,_this.sentAt,_this.recipients,_this.createdBy,_this.createdAt);
}

@override
String toString() {
  final _this = this as WeekendDrop;
  return 'WeekendDrop(id: ${_this.id}, cityId: ${_this.cityId}, title: ${_this.title}, body: ${_this.body}, deepLink: ${_this.deepLink}, categoryIds: ${_this.categoryIds}, skipRecentBookers: ${_this.skipRecentBookers}, sendAt: ${_this.sendAt}, sentAt: ${_this.sentAt}, recipients: ${_this.recipients}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $WeekendDropCopyWith<$Res>  {
  factory $WeekendDropCopyWith(WeekendDrop value, $Res Function(WeekendDrop) _then) = _$WeekendDropCopyWithImpl;
@useResult
$Res call({
 String id, String cityId, String title, String body, String deepLink, List<String> categoryIds, bool skipRecentBookers, DateTime sendAt, DateTime? sentAt, int? recipients, String? createdBy, DateTime createdAt
});




}
/// @nodoc
class _$WeekendDropCopyWithImpl<$Res>
    implements $WeekendDropCopyWith<$Res> {
  _$WeekendDropCopyWithImpl(this._self, this._then);

  final WeekendDrop _self;
  final $Res Function(WeekendDrop) _then;

/// Create a copy of WeekendDrop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? cityId = null,Object? title = null,Object? body = null,Object? deepLink = null,Object? categoryIds = null,Object? skipRecentBookers = null,Object? sendAt = null,Object? sentAt = freezed,Object? recipients = freezed,Object? createdBy = freezed,Object? createdAt = null,}) {
  return _then(WeekendDrop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,deepLink: null == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String,categoryIds: null == categoryIds ? _self.categoryIds : categoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,skipRecentBookers: null == skipRecentBookers ? _self.skipRecentBookers : skipRecentBookers // ignore: cast_nullable_to_non_nullable
as bool,sendAt: null == sendAt ? _self.sendAt : sendAt // ignore: cast_nullable_to_non_nullable
as DateTime,sentAt: freezed == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,recipients: freezed == recipients ? _self.recipients : recipients // ignore: cast_nullable_to_non_nullable
as int?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [WeekendDrop].
extension WeekendDropPatterns on WeekendDrop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeekendDrop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeekendDrop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeekendDrop value)  $default,){
final _that = this;
switch (_that) {
case _WeekendDrop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeekendDrop value)?  $default,){
final _that = this;
switch (_that) {
case _WeekendDrop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String cityId,  String title,  String body,  String deepLink,  List<String> categoryIds,  bool skipRecentBookers,  DateTime sendAt,  DateTime? sentAt,  int? recipients,  String? createdBy,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeekendDrop() when $default != null:
return $default(_that.id,_that.cityId,_that.title,_that.body,_that.deepLink,_that.categoryIds,_that.skipRecentBookers,_that.sendAt,_that.sentAt,_that.recipients,_that.createdBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String cityId,  String title,  String body,  String deepLink,  List<String> categoryIds,  bool skipRecentBookers,  DateTime sendAt,  DateTime? sentAt,  int? recipients,  String? createdBy,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _WeekendDrop():
return $default(_that.id,_that.cityId,_that.title,_that.body,_that.deepLink,_that.categoryIds,_that.skipRecentBookers,_that.sendAt,_that.sentAt,_that.recipients,_that.createdBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String cityId,  String title,  String body,  String deepLink,  List<String> categoryIds,  bool skipRecentBookers,  DateTime sendAt,  DateTime? sentAt,  int? recipients,  String? createdBy,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _WeekendDrop() when $default != null:
return $default(_that.id,_that.cityId,_that.title,_that.body,_that.deepLink,_that.categoryIds,_that.skipRecentBookers,_that.sendAt,_that.sentAt,_that.recipients,_that.createdBy,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _WeekendDrop extends WeekendDrop {
  const _WeekendDrop({required this.id, required this.cityId, required this.title, required this.body, required this.deepLink,  List<String> categoryIds = const <String>[], this.skipRecentBookers = false, required this.sendAt, this.sentAt, this.recipients, this.createdBy, required this.createdAt}): _categoryIds = categoryIds,super._();
  factory _WeekendDrop.fromJson(Map<String, dynamic> json) => _$WeekendDropFromJson(json);

@override final  String id;
@override final  String cityId;
@override final  String title;
@override final  String body;
@override final  String deepLink;
 final  List<String> _categoryIds;
@override@JsonKey() List<String> get categoryIds {
  if (_categoryIds is EqualUnmodifiableListView) return _categoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categoryIds);
}

@override@JsonKey() final  bool skipRecentBookers;
@override final  DateTime sendAt;
@override final  DateTime? sentAt;
@override final  int? recipients;
@override final  String? createdBy;
@override final  DateTime createdAt;

/// Create a copy of WeekendDrop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeekendDropCopyWith<_WeekendDrop> get copyWith => __$WeekendDropCopyWithImpl<_WeekendDrop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeekendDropToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeekendDrop&&(identical(other.id, id) || other.id == id)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.deepLink, deepLink) || other.deepLink == deepLink)&&const DeepCollectionEquality().equals(other.categoryIds, _categoryIds)&&(identical(other.skipRecentBookers, skipRecentBookers) || other.skipRecentBookers == skipRecentBookers)&&(identical(other.sendAt, sendAt) || other.sendAt == sendAt)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.recipients, recipients) || other.recipients == recipients)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,cityId,title,body,deepLink,const DeepCollectionEquality().hash(_categoryIds),skipRecentBookers,sendAt,sentAt,recipients,createdBy,createdAt);
}

@override
String toString() {
    return 'WeekendDrop(id: $id, cityId: $cityId, title: $title, body: $body, deepLink: $deepLink, categoryIds: $categoryIds, skipRecentBookers: $skipRecentBookers, sendAt: $sendAt, sentAt: $sentAt, recipients: $recipients, createdBy: $createdBy, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$WeekendDropCopyWith<$Res> implements $WeekendDropCopyWith<$Res> {
  factory _$WeekendDropCopyWith(_WeekendDrop value, $Res Function(_WeekendDrop) _then) = __$WeekendDropCopyWithImpl;
@override @useResult
$Res call({
 String id, String cityId, String title, String body, String deepLink, List<String> categoryIds, bool skipRecentBookers, DateTime sendAt, DateTime? sentAt, int? recipients, String? createdBy, DateTime createdAt
});




}
/// @nodoc
class __$WeekendDropCopyWithImpl<$Res>
    implements _$WeekendDropCopyWith<$Res> {
  __$WeekendDropCopyWithImpl(this._self, this._then);

  final _WeekendDrop _self;
  final $Res Function(_WeekendDrop) _then;

/// Create a copy of WeekendDrop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? cityId = null,Object? title = null,Object? body = null,Object? deepLink = null,Object? categoryIds = null,Object? skipRecentBookers = null,Object? sendAt = null,Object? sentAt = freezed,Object? recipients = freezed,Object? createdBy = freezed,Object? createdAt = null,}) {
  return _then(_WeekendDrop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,deepLink: null == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String,categoryIds: null == categoryIds ? _self._categoryIds : categoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,skipRecentBookers: null == skipRecentBookers ? _self.skipRecentBookers : skipRecentBookers // ignore: cast_nullable_to_non_nullable
as bool,sendAt: null == sendAt ? _self.sendAt : sendAt // ignore: cast_nullable_to_non_nullable
as DateTime,sentAt: freezed == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime?,recipients: freezed == recipients ? _self.recipients : recipients // ignore: cast_nullable_to_non_nullable
as int?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
