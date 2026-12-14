// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_quest_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserQuestProgress {

 String get userId; String get questId; List<String> get completedExperienceIds; DateTime? get completedAt;
/// Create a copy of UserQuestProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserQuestProgressCopyWith<UserQuestProgress> get copyWith => _$UserQuestProgressCopyWithImpl<UserQuestProgress>(this as UserQuestProgress, _$identity);

  /// Serializes this UserQuestProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserQuestProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserQuestProgress&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.questId, _this.questId) || other.questId == _this.questId)&&const DeepCollectionEquality().equals(other.completedExperienceIds, _this.completedExperienceIds)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserQuestProgress;
  return Object.hash(runtimeType,_this.userId,_this.questId,const DeepCollectionEquality().hash(_this.completedExperienceIds),_this.completedAt);
}

@override
String toString() {
  final _this = this as UserQuestProgress;
  return 'UserQuestProgress(userId: ${_this.userId}, questId: ${_this.questId}, completedExperienceIds: ${_this.completedExperienceIds}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $UserQuestProgressCopyWith<$Res>  {
  factory $UserQuestProgressCopyWith(UserQuestProgress value, $Res Function(UserQuestProgress) _then) = _$UserQuestProgressCopyWithImpl;
@useResult
$Res call({
 String userId, String questId, List<String> completedExperienceIds, DateTime? completedAt
});




}
/// @nodoc
class _$UserQuestProgressCopyWithImpl<$Res>
    implements $UserQuestProgressCopyWith<$Res> {
  _$UserQuestProgressCopyWithImpl(this._self, this._then);

  final UserQuestProgress _self;
  final $Res Function(UserQuestProgress) _then;

/// Create a copy of UserQuestProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? questId = null,Object? completedExperienceIds = null,Object? completedAt = freezed,}) {
  return _then(UserQuestProgress(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,questId: null == questId ? _self.questId : questId // ignore: cast_nullable_to_non_nullable
as String,completedExperienceIds: null == completedExperienceIds ? _self.completedExperienceIds : completedExperienceIds // ignore: cast_nullable_to_non_nullable
as List<String>,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserQuestProgress].
extension UserQuestProgressPatterns on UserQuestProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserQuestProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserQuestProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserQuestProgress value)  $default,){
final _that = this;
switch (_that) {
case _UserQuestProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserQuestProgress value)?  $default,){
final _that = this;
switch (_that) {
case _UserQuestProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String questId,  List<String> completedExperienceIds,  DateTime? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserQuestProgress() when $default != null:
return $default(_that.userId,_that.questId,_that.completedExperienceIds,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String questId,  List<String> completedExperienceIds,  DateTime? completedAt)  $default,) {final _that = this;
switch (_that) {
case _UserQuestProgress():
return $default(_that.userId,_that.questId,_that.completedExperienceIds,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String questId,  List<String> completedExperienceIds,  DateTime? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserQuestProgress() when $default != null:
return $default(_that.userId,_that.questId,_that.completedExperienceIds,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _UserQuestProgress extends UserQuestProgress {
  const _UserQuestProgress({required this.userId, required this.questId,  List<String> completedExperienceIds = const <String>[], this.completedAt}): _completedExperienceIds = completedExperienceIds,super._();
  factory _UserQuestProgress.fromJson(Map<String, dynamic> json) => _$UserQuestProgressFromJson(json);

@override final  String userId;
@override final  String questId;
 final  List<String> _completedExperienceIds;
@override@JsonKey() List<String> get completedExperienceIds {
  if (_completedExperienceIds is EqualUnmodifiableListView) return _completedExperienceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_completedExperienceIds);
}

@override final  DateTime? completedAt;

/// Create a copy of UserQuestProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserQuestProgressCopyWith<_UserQuestProgress> get copyWith => __$UserQuestProgressCopyWithImpl<_UserQuestProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserQuestProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserQuestProgress&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.questId, questId) || other.questId == questId)&&const DeepCollectionEquality().equals(other.completedExperienceIds, _completedExperienceIds)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,questId,const DeepCollectionEquality().hash(_completedExperienceIds),completedAt);
}

@override
String toString() {
    return 'UserQuestProgress(userId: $userId, questId: $questId, completedExperienceIds: $completedExperienceIds, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$UserQuestProgressCopyWith<$Res> implements $UserQuestProgressCopyWith<$Res> {
  factory _$UserQuestProgressCopyWith(_UserQuestProgress value, $Res Function(_UserQuestProgress) _then) = __$UserQuestProgressCopyWithImpl;
@override @useResult
$Res call({
 String userId, String questId, List<String> completedExperienceIds, DateTime? completedAt
});




}
/// @nodoc
class __$UserQuestProgressCopyWithImpl<$Res>
    implements _$UserQuestProgressCopyWith<$Res> {
  __$UserQuestProgressCopyWithImpl(this._self, this._then);

  final _UserQuestProgress _self;
  final $Res Function(_UserQuestProgress) _then;

/// Create a copy of UserQuestProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? questId = null,Object? completedExperienceIds = null,Object? completedAt = freezed,}) {
  return _then(_UserQuestProgress(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,questId: null == questId ? _self.questId : questId // ignore: cast_nullable_to_non_nullable
as String,completedExperienceIds: null == completedExperienceIds ? _self._completedExperienceIds : completedExperienceIds // ignore: cast_nullable_to_non_nullable
as List<String>,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
