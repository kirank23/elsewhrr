// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationPreference {

 String get userId; bool get tripReminders; bool get deals; bool get friendActivity; bool get questUpdates; bool get whatsappOffers; bool get hostUpdates;
/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPreferenceCopyWith<NotificationPreference> get copyWith => _$NotificationPreferenceCopyWithImpl<NotificationPreference>(this as NotificationPreference, _$identity);

  /// Serializes this NotificationPreference to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationPreference;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreference&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.tripReminders, _this.tripReminders) || other.tripReminders == _this.tripReminders)&&(identical(other.deals, _this.deals) || other.deals == _this.deals)&&(identical(other.friendActivity, _this.friendActivity) || other.friendActivity == _this.friendActivity)&&(identical(other.questUpdates, _this.questUpdates) || other.questUpdates == _this.questUpdates)&&(identical(other.whatsappOffers, _this.whatsappOffers) || other.whatsappOffers == _this.whatsappOffers)&&(identical(other.hostUpdates, _this.hostUpdates) || other.hostUpdates == _this.hostUpdates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationPreference;
  return Object.hash(runtimeType,_this.userId,_this.tripReminders,_this.deals,_this.friendActivity,_this.questUpdates,_this.whatsappOffers,_this.hostUpdates);
}

@override
String toString() {
  final _this = this as NotificationPreference;
  return 'NotificationPreference(userId: ${_this.userId}, tripReminders: ${_this.tripReminders}, deals: ${_this.deals}, friendActivity: ${_this.friendActivity}, questUpdates: ${_this.questUpdates}, whatsappOffers: ${_this.whatsappOffers}, hostUpdates: ${_this.hostUpdates})';
}


}

/// @nodoc
abstract mixin class $NotificationPreferenceCopyWith<$Res>  {
  factory $NotificationPreferenceCopyWith(NotificationPreference value, $Res Function(NotificationPreference) _then) = _$NotificationPreferenceCopyWithImpl;
@useResult
$Res call({
 String userId, bool tripReminders, bool deals, bool friendActivity, bool questUpdates, bool whatsappOffers, bool hostUpdates
});




}
/// @nodoc
class _$NotificationPreferenceCopyWithImpl<$Res>
    implements $NotificationPreferenceCopyWith<$Res> {
  _$NotificationPreferenceCopyWithImpl(this._self, this._then);

  final NotificationPreference _self;
  final $Res Function(NotificationPreference) _then;

/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? tripReminders = null,Object? deals = null,Object? friendActivity = null,Object? questUpdates = null,Object? whatsappOffers = null,Object? hostUpdates = null,}) {
  return _then(NotificationPreference(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,tripReminders: null == tripReminders ? _self.tripReminders : tripReminders // ignore: cast_nullable_to_non_nullable
as bool,deals: null == deals ? _self.deals : deals // ignore: cast_nullable_to_non_nullable
as bool,friendActivity: null == friendActivity ? _self.friendActivity : friendActivity // ignore: cast_nullable_to_non_nullable
as bool,questUpdates: null == questUpdates ? _self.questUpdates : questUpdates // ignore: cast_nullable_to_non_nullable
as bool,whatsappOffers: null == whatsappOffers ? _self.whatsappOffers : whatsappOffers // ignore: cast_nullable_to_non_nullable
as bool,hostUpdates: null == hostUpdates ? _self.hostUpdates : hostUpdates // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationPreference].
extension NotificationPreferencePatterns on NotificationPreference {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPreference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPreference value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPreference():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPreference value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  bool tripReminders,  bool deals,  bool friendActivity,  bool questUpdates,  bool whatsappOffers,  bool hostUpdates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
return $default(_that.userId,_that.tripReminders,_that.deals,_that.friendActivity,_that.questUpdates,_that.whatsappOffers,_that.hostUpdates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  bool tripReminders,  bool deals,  bool friendActivity,  bool questUpdates,  bool whatsappOffers,  bool hostUpdates)  $default,) {final _that = this;
switch (_that) {
case _NotificationPreference():
return $default(_that.userId,_that.tripReminders,_that.deals,_that.friendActivity,_that.questUpdates,_that.whatsappOffers,_that.hostUpdates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  bool tripReminders,  bool deals,  bool friendActivity,  bool questUpdates,  bool whatsappOffers,  bool hostUpdates)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
return $default(_that.userId,_that.tripReminders,_that.deals,_that.friendActivity,_that.questUpdates,_that.whatsappOffers,_that.hostUpdates);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _NotificationPreference extends NotificationPreference {
  const _NotificationPreference({required this.userId, this.tripReminders = true, this.deals = true, this.friendActivity = true, this.questUpdates = true, this.whatsappOffers = false, this.hostUpdates = true}): super._();
  factory _NotificationPreference.fromJson(Map<String, dynamic> json) => _$NotificationPreferenceFromJson(json);

@override final  String userId;
@override@JsonKey() final  bool tripReminders;
@override@JsonKey() final  bool deals;
@override@JsonKey() final  bool friendActivity;
@override@JsonKey() final  bool questUpdates;
@override@JsonKey() final  bool whatsappOffers;
@override@JsonKey() final  bool hostUpdates;

/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPreferenceCopyWith<_NotificationPreference> get copyWith => __$NotificationPreferenceCopyWithImpl<_NotificationPreference>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationPreferenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPreference&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.tripReminders, tripReminders) || other.tripReminders == tripReminders)&&(identical(other.deals, deals) || other.deals == deals)&&(identical(other.friendActivity, friendActivity) || other.friendActivity == friendActivity)&&(identical(other.questUpdates, questUpdates) || other.questUpdates == questUpdates)&&(identical(other.whatsappOffers, whatsappOffers) || other.whatsappOffers == whatsappOffers)&&(identical(other.hostUpdates, hostUpdates) || other.hostUpdates == hostUpdates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,tripReminders,deals,friendActivity,questUpdates,whatsappOffers,hostUpdates);
}

@override
String toString() {
    return 'NotificationPreference(userId: $userId, tripReminders: $tripReminders, deals: $deals, friendActivity: $friendActivity, questUpdates: $questUpdates, whatsappOffers: $whatsappOffers, hostUpdates: $hostUpdates)';
}


}

/// @nodoc
abstract mixin class _$NotificationPreferenceCopyWith<$Res> implements $NotificationPreferenceCopyWith<$Res> {
  factory _$NotificationPreferenceCopyWith(_NotificationPreference value, $Res Function(_NotificationPreference) _then) = __$NotificationPreferenceCopyWithImpl;
@override @useResult
$Res call({
 String userId, bool tripReminders, bool deals, bool friendActivity, bool questUpdates, bool whatsappOffers, bool hostUpdates
});




}
/// @nodoc
class __$NotificationPreferenceCopyWithImpl<$Res>
    implements _$NotificationPreferenceCopyWith<$Res> {
  __$NotificationPreferenceCopyWithImpl(this._self, this._then);

  final _NotificationPreference _self;
  final $Res Function(_NotificationPreference) _then;

/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? tripReminders = null,Object? deals = null,Object? friendActivity = null,Object? questUpdates = null,Object? whatsappOffers = null,Object? hostUpdates = null,}) {
  return _then(_NotificationPreference(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,tripReminders: null == tripReminders ? _self.tripReminders : tripReminders // ignore: cast_nullable_to_non_nullable
as bool,deals: null == deals ? _self.deals : deals // ignore: cast_nullable_to_non_nullable
as bool,friendActivity: null == friendActivity ? _self.friendActivity : friendActivity // ignore: cast_nullable_to_non_nullable
as bool,questUpdates: null == questUpdates ? _self.questUpdates : questUpdates // ignore: cast_nullable_to_non_nullable
as bool,whatsappOffers: null == whatsappOffers ? _self.whatsappOffers : whatsappOffers // ignore: cast_nullable_to_non_nullable
as bool,hostUpdates: null == hostUpdates ? _self.hostUpdates : hostUpdates // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
