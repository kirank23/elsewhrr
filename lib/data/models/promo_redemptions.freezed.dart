// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promo_redemptions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PromoRedemption {

 String get id; String get promoCodeId; String get userId; String get bookingId; int get discountPaise; DateTime get createdAt;
/// Create a copy of PromoRedemption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoRedemptionCopyWith<PromoRedemption> get copyWith => _$PromoRedemptionCopyWithImpl<PromoRedemption>(this as PromoRedemption, _$identity);

  /// Serializes this PromoRedemption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PromoRedemption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoRedemption&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.promoCodeId, _this.promoCodeId) || other.promoCodeId == _this.promoCodeId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.discountPaise, _this.discountPaise) || other.discountPaise == _this.discountPaise)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PromoRedemption;
  return Object.hash(runtimeType,_this.id,_this.promoCodeId,_this.userId,_this.bookingId,_this.discountPaise,_this.createdAt);
}

@override
String toString() {
  final _this = this as PromoRedemption;
  return 'PromoRedemption(id: ${_this.id}, promoCodeId: ${_this.promoCodeId}, userId: ${_this.userId}, bookingId: ${_this.bookingId}, discountPaise: ${_this.discountPaise}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PromoRedemptionCopyWith<$Res>  {
  factory $PromoRedemptionCopyWith(PromoRedemption value, $Res Function(PromoRedemption) _then) = _$PromoRedemptionCopyWithImpl;
@useResult
$Res call({
 String id, String promoCodeId, String userId, String bookingId, int discountPaise, DateTime createdAt
});




}
/// @nodoc
class _$PromoRedemptionCopyWithImpl<$Res>
    implements $PromoRedemptionCopyWith<$Res> {
  _$PromoRedemptionCopyWithImpl(this._self, this._then);

  final PromoRedemption _self;
  final $Res Function(PromoRedemption) _then;

/// Create a copy of PromoRedemption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? promoCodeId = null,Object? userId = null,Object? bookingId = null,Object? discountPaise = null,Object? createdAt = null,}) {
  return _then(PromoRedemption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,promoCodeId: null == promoCodeId ? _self.promoCodeId : promoCodeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,discountPaise: null == discountPaise ? _self.discountPaise : discountPaise // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoRedemption].
extension PromoRedemptionPatterns on PromoRedemption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoRedemption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoRedemption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoRedemption value)  $default,){
final _that = this;
switch (_that) {
case _PromoRedemption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoRedemption value)?  $default,){
final _that = this;
switch (_that) {
case _PromoRedemption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String promoCodeId,  String userId,  String bookingId,  int discountPaise,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoRedemption() when $default != null:
return $default(_that.id,_that.promoCodeId,_that.userId,_that.bookingId,_that.discountPaise,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String promoCodeId,  String userId,  String bookingId,  int discountPaise,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PromoRedemption():
return $default(_that.id,_that.promoCodeId,_that.userId,_that.bookingId,_that.discountPaise,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String promoCodeId,  String userId,  String bookingId,  int discountPaise,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PromoRedemption() when $default != null:
return $default(_that.id,_that.promoCodeId,_that.userId,_that.bookingId,_that.discountPaise,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PromoRedemption extends PromoRedemption {
  const _PromoRedemption({required this.id, required this.promoCodeId, required this.userId, required this.bookingId, required this.discountPaise, required this.createdAt}): super._();
  factory _PromoRedemption.fromJson(Map<String, dynamic> json) => _$PromoRedemptionFromJson(json);

@override final  String id;
@override final  String promoCodeId;
@override final  String userId;
@override final  String bookingId;
@override final  int discountPaise;
@override final  DateTime createdAt;

/// Create a copy of PromoRedemption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoRedemptionCopyWith<_PromoRedemption> get copyWith => __$PromoRedemptionCopyWithImpl<_PromoRedemption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoRedemptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoRedemption&&(identical(other.id, id) || other.id == id)&&(identical(other.promoCodeId, promoCodeId) || other.promoCodeId == promoCodeId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.discountPaise, discountPaise) || other.discountPaise == discountPaise)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,promoCodeId,userId,bookingId,discountPaise,createdAt);
}

@override
String toString() {
    return 'PromoRedemption(id: $id, promoCodeId: $promoCodeId, userId: $userId, bookingId: $bookingId, discountPaise: $discountPaise, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PromoRedemptionCopyWith<$Res> implements $PromoRedemptionCopyWith<$Res> {
  factory _$PromoRedemptionCopyWith(_PromoRedemption value, $Res Function(_PromoRedemption) _then) = __$PromoRedemptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String promoCodeId, String userId, String bookingId, int discountPaise, DateTime createdAt
});




}
/// @nodoc
class __$PromoRedemptionCopyWithImpl<$Res>
    implements _$PromoRedemptionCopyWith<$Res> {
  __$PromoRedemptionCopyWithImpl(this._self, this._then);

  final _PromoRedemption _self;
  final $Res Function(_PromoRedemption) _then;

/// Create a copy of PromoRedemption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? promoCodeId = null,Object? userId = null,Object? bookingId = null,Object? discountPaise = null,Object? createdAt = null,}) {
  return _then(_PromoRedemption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,promoCodeId: null == promoCodeId ? _self.promoCodeId : promoCodeId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,discountPaise: null == discountPaise ? _self.discountPaise : discountPaise // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
