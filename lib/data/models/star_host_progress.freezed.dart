// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'star_host_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StarHostProgress {

 String get hostId; double get ratingAvg; int get cancellationRateBps; int get replyMinutesAvg; int get guestsHosted; DateTime get updatedAt;
/// Create a copy of StarHostProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StarHostProgressCopyWith<StarHostProgress> get copyWith => _$StarHostProgressCopyWithImpl<StarHostProgress>(this as StarHostProgress, _$identity);

  /// Serializes this StarHostProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StarHostProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StarHostProgress&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.ratingAvg, _this.ratingAvg) || other.ratingAvg == _this.ratingAvg)&&(identical(other.cancellationRateBps, _this.cancellationRateBps) || other.cancellationRateBps == _this.cancellationRateBps)&&(identical(other.replyMinutesAvg, _this.replyMinutesAvg) || other.replyMinutesAvg == _this.replyMinutesAvg)&&(identical(other.guestsHosted, _this.guestsHosted) || other.guestsHosted == _this.guestsHosted)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StarHostProgress;
  return Object.hash(runtimeType,_this.hostId,_this.ratingAvg,_this.cancellationRateBps,_this.replyMinutesAvg,_this.guestsHosted,_this.updatedAt);
}

@override
String toString() {
  final _this = this as StarHostProgress;
  return 'StarHostProgress(hostId: ${_this.hostId}, ratingAvg: ${_this.ratingAvg}, cancellationRateBps: ${_this.cancellationRateBps}, replyMinutesAvg: ${_this.replyMinutesAvg}, guestsHosted: ${_this.guestsHosted}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $StarHostProgressCopyWith<$Res>  {
  factory $StarHostProgressCopyWith(StarHostProgress value, $Res Function(StarHostProgress) _then) = _$StarHostProgressCopyWithImpl;
@useResult
$Res call({
 String hostId, double ratingAvg, int cancellationRateBps, int replyMinutesAvg, int guestsHosted, DateTime updatedAt
});




}
/// @nodoc
class _$StarHostProgressCopyWithImpl<$Res>
    implements $StarHostProgressCopyWith<$Res> {
  _$StarHostProgressCopyWithImpl(this._self, this._then);

  final StarHostProgress _self;
  final $Res Function(StarHostProgress) _then;

/// Create a copy of StarHostProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hostId = null,Object? ratingAvg = null,Object? cancellationRateBps = null,Object? replyMinutesAvg = null,Object? guestsHosted = null,Object? updatedAt = null,}) {
  return _then(StarHostProgress(
hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,cancellationRateBps: null == cancellationRateBps ? _self.cancellationRateBps : cancellationRateBps // ignore: cast_nullable_to_non_nullable
as int,replyMinutesAvg: null == replyMinutesAvg ? _self.replyMinutesAvg : replyMinutesAvg // ignore: cast_nullable_to_non_nullable
as int,guestsHosted: null == guestsHosted ? _self.guestsHosted : guestsHosted // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [StarHostProgress].
extension StarHostProgressPatterns on StarHostProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StarHostProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StarHostProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StarHostProgress value)  $default,){
final _that = this;
switch (_that) {
case _StarHostProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StarHostProgress value)?  $default,){
final _that = this;
switch (_that) {
case _StarHostProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String hostId,  double ratingAvg,  int cancellationRateBps,  int replyMinutesAvg,  int guestsHosted,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StarHostProgress() when $default != null:
return $default(_that.hostId,_that.ratingAvg,_that.cancellationRateBps,_that.replyMinutesAvg,_that.guestsHosted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String hostId,  double ratingAvg,  int cancellationRateBps,  int replyMinutesAvg,  int guestsHosted,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _StarHostProgress():
return $default(_that.hostId,_that.ratingAvg,_that.cancellationRateBps,_that.replyMinutesAvg,_that.guestsHosted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String hostId,  double ratingAvg,  int cancellationRateBps,  int replyMinutesAvg,  int guestsHosted,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _StarHostProgress() when $default != null:
return $default(_that.hostId,_that.ratingAvg,_that.cancellationRateBps,_that.replyMinutesAvg,_that.guestsHosted,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _StarHostProgress extends StarHostProgress {
  const _StarHostProgress({required this.hostId, required this.ratingAvg, required this.cancellationRateBps, required this.replyMinutesAvg, required this.guestsHosted, required this.updatedAt}): super._();
  factory _StarHostProgress.fromJson(Map<String, dynamic> json) => _$StarHostProgressFromJson(json);

@override final  String hostId;
@override final  double ratingAvg;
@override final  int cancellationRateBps;
@override final  int replyMinutesAvg;
@override final  int guestsHosted;
@override final  DateTime updatedAt;

/// Create a copy of StarHostProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StarHostProgressCopyWith<_StarHostProgress> get copyWith => __$StarHostProgressCopyWithImpl<_StarHostProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StarHostProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StarHostProgress&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.cancellationRateBps, cancellationRateBps) || other.cancellationRateBps == cancellationRateBps)&&(identical(other.replyMinutesAvg, replyMinutesAvg) || other.replyMinutesAvg == replyMinutesAvg)&&(identical(other.guestsHosted, guestsHosted) || other.guestsHosted == guestsHosted)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hostId,ratingAvg,cancellationRateBps,replyMinutesAvg,guestsHosted,updatedAt);
}

@override
String toString() {
    return 'StarHostProgress(hostId: $hostId, ratingAvg: $ratingAvg, cancellationRateBps: $cancellationRateBps, replyMinutesAvg: $replyMinutesAvg, guestsHosted: $guestsHosted, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$StarHostProgressCopyWith<$Res> implements $StarHostProgressCopyWith<$Res> {
  factory _$StarHostProgressCopyWith(_StarHostProgress value, $Res Function(_StarHostProgress) _then) = __$StarHostProgressCopyWithImpl;
@override @useResult
$Res call({
 String hostId, double ratingAvg, int cancellationRateBps, int replyMinutesAvg, int guestsHosted, DateTime updatedAt
});




}
/// @nodoc
class __$StarHostProgressCopyWithImpl<$Res>
    implements _$StarHostProgressCopyWith<$Res> {
  __$StarHostProgressCopyWithImpl(this._self, this._then);

  final _StarHostProgress _self;
  final $Res Function(_StarHostProgress) _then;

/// Create a copy of StarHostProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hostId = null,Object? ratingAvg = null,Object? cancellationRateBps = null,Object? replyMinutesAvg = null,Object? guestsHosted = null,Object? updatedAt = null,}) {
  return _then(_StarHostProgress(
hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,cancellationRateBps: null == cancellationRateBps ? _self.cancellationRateBps : cancellationRateBps // ignore: cast_nullable_to_non_nullable
as int,replyMinutesAvg: null == replyMinutesAvg ? _self.replyMinutesAvg : replyMinutesAvg // ignore: cast_nullable_to_non_nullable
as int,guestsHosted: null == guestsHosted ? _self.guestsHosted : guestsHosted // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
