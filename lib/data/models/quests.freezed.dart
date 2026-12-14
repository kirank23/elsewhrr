// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quests.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Quest {

 String get id; String get name; String get cityId; String get description; QuestRule get rule; int get requiredCount; String get badgeId; String? get rewardPromoId; int get xpReward; DateTime get startsAt; DateTime get endsAt; bool get isActive;
/// Create a copy of Quest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuestCopyWith<Quest> get copyWith => _$QuestCopyWithImpl<Quest>(this as Quest, _$identity);

  /// Serializes this Quest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Quest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Quest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.rule, _this.rule) || other.rule == _this.rule)&&(identical(other.requiredCount, _this.requiredCount) || other.requiredCount == _this.requiredCount)&&(identical(other.badgeId, _this.badgeId) || other.badgeId == _this.badgeId)&&(identical(other.rewardPromoId, _this.rewardPromoId) || other.rewardPromoId == _this.rewardPromoId)&&(identical(other.xpReward, _this.xpReward) || other.xpReward == _this.xpReward)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Quest;
  return Object.hash(runtimeType,_this.id,_this.name,_this.cityId,_this.description,_this.rule,_this.requiredCount,_this.badgeId,_this.rewardPromoId,_this.xpReward,_this.startsAt,_this.endsAt,_this.isActive);
}

@override
String toString() {
  final _this = this as Quest;
  return 'Quest(id: ${_this.id}, name: ${_this.name}, cityId: ${_this.cityId}, description: ${_this.description}, rule: ${_this.rule}, requiredCount: ${_this.requiredCount}, badgeId: ${_this.badgeId}, rewardPromoId: ${_this.rewardPromoId}, xpReward: ${_this.xpReward}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $QuestCopyWith<$Res>  {
  factory $QuestCopyWith(Quest value, $Res Function(Quest) _then) = _$QuestCopyWithImpl;
@useResult
$Res call({
 String id, String name, String cityId, String description, QuestRule rule, int requiredCount, String badgeId, String? rewardPromoId, int xpReward, DateTime startsAt, DateTime endsAt, bool isActive
});




}
/// @nodoc
class _$QuestCopyWithImpl<$Res>
    implements $QuestCopyWith<$Res> {
  _$QuestCopyWithImpl(this._self, this._then);

  final Quest _self;
  final $Res Function(Quest) _then;

/// Create a copy of Quest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? cityId = null,Object? description = null,Object? rule = null,Object? requiredCount = null,Object? badgeId = null,Object? rewardPromoId = freezed,Object? xpReward = null,Object? startsAt = null,Object? endsAt = null,Object? isActive = null,}) {
  return _then(Quest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as QuestRule,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,rewardPromoId: freezed == rewardPromoId ? _self.rewardPromoId : rewardPromoId // ignore: cast_nullable_to_non_nullable
as String?,xpReward: null == xpReward ? _self.xpReward : xpReward // ignore: cast_nullable_to_non_nullable
as int,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Quest].
extension QuestPatterns on Quest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Quest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Quest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Quest value)  $default,){
final _that = this;
switch (_that) {
case _Quest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Quest value)?  $default,){
final _that = this;
switch (_that) {
case _Quest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String cityId,  String description,  QuestRule rule,  int requiredCount,  String badgeId,  String? rewardPromoId,  int xpReward,  DateTime startsAt,  DateTime endsAt,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Quest() when $default != null:
return $default(_that.id,_that.name,_that.cityId,_that.description,_that.rule,_that.requiredCount,_that.badgeId,_that.rewardPromoId,_that.xpReward,_that.startsAt,_that.endsAt,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String cityId,  String description,  QuestRule rule,  int requiredCount,  String badgeId,  String? rewardPromoId,  int xpReward,  DateTime startsAt,  DateTime endsAt,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _Quest():
return $default(_that.id,_that.name,_that.cityId,_that.description,_that.rule,_that.requiredCount,_that.badgeId,_that.rewardPromoId,_that.xpReward,_that.startsAt,_that.endsAt,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String cityId,  String description,  QuestRule rule,  int requiredCount,  String badgeId,  String? rewardPromoId,  int xpReward,  DateTime startsAt,  DateTime endsAt,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _Quest() when $default != null:
return $default(_that.id,_that.name,_that.cityId,_that.description,_that.rule,_that.requiredCount,_that.badgeId,_that.rewardPromoId,_that.xpReward,_that.startsAt,_that.endsAt,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Quest extends Quest {
  const _Quest({required this.id, required this.name, required this.cityId, required this.description, this.rule = QuestRule.all, required this.requiredCount, required this.badgeId, this.rewardPromoId, this.xpReward = 200, required this.startsAt, required this.endsAt, this.isActive = true}): super._();
  factory _Quest.fromJson(Map<String, dynamic> json) => _$QuestFromJson(json);

@override final  String id;
@override final  String name;
@override final  String cityId;
@override final  String description;
@override@JsonKey() final  QuestRule rule;
@override final  int requiredCount;
@override final  String badgeId;
@override final  String? rewardPromoId;
@override@JsonKey() final  int xpReward;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override@JsonKey() final  bool isActive;

/// Create a copy of Quest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuestCopyWith<_Quest> get copyWith => __$QuestCopyWithImpl<_Quest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Quest&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.description, description) || other.description == description)&&(identical(other.rule, rule) || other.rule == rule)&&(identical(other.requiredCount, requiredCount) || other.requiredCount == requiredCount)&&(identical(other.badgeId, badgeId) || other.badgeId == badgeId)&&(identical(other.rewardPromoId, rewardPromoId) || other.rewardPromoId == rewardPromoId)&&(identical(other.xpReward, xpReward) || other.xpReward == xpReward)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,cityId,description,rule,requiredCount,badgeId,rewardPromoId,xpReward,startsAt,endsAt,isActive);
}

@override
String toString() {
    return 'Quest(id: $id, name: $name, cityId: $cityId, description: $description, rule: $rule, requiredCount: $requiredCount, badgeId: $badgeId, rewardPromoId: $rewardPromoId, xpReward: $xpReward, startsAt: $startsAt, endsAt: $endsAt, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$QuestCopyWith<$Res> implements $QuestCopyWith<$Res> {
  factory _$QuestCopyWith(_Quest value, $Res Function(_Quest) _then) = __$QuestCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String cityId, String description, QuestRule rule, int requiredCount, String badgeId, String? rewardPromoId, int xpReward, DateTime startsAt, DateTime endsAt, bool isActive
});




}
/// @nodoc
class __$QuestCopyWithImpl<$Res>
    implements _$QuestCopyWith<$Res> {
  __$QuestCopyWithImpl(this._self, this._then);

  final _Quest _self;
  final $Res Function(_Quest) _then;

/// Create a copy of Quest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? cityId = null,Object? description = null,Object? rule = null,Object? requiredCount = null,Object? badgeId = null,Object? rewardPromoId = freezed,Object? xpReward = null,Object? startsAt = null,Object? endsAt = null,Object? isActive = null,}) {
  return _then(_Quest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,rule: null == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as QuestRule,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,rewardPromoId: freezed == rewardPromoId ? _self.rewardPromoId : rewardPromoId // ignore: cast_nullable_to_non_nullable
as String?,xpReward: null == xpReward ? _self.xpReward : xpReward // ignore: cast_nullable_to_non_nullable
as int,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
