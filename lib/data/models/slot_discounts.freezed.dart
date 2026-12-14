// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'slot_discounts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SlotDiscount {

 String get id; String get slotId; int get percentOff; int get referencePricePaise; int get dealPricePaise; DateTime get startsAt; DateTime get endsAt; String get createdBy; bool get isActive;
/// Create a copy of SlotDiscount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SlotDiscountCopyWith<SlotDiscount> get copyWith => _$SlotDiscountCopyWithImpl<SlotDiscount>(this as SlotDiscount, _$identity);

  /// Serializes this SlotDiscount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SlotDiscount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SlotDiscount&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slotId, _this.slotId) || other.slotId == _this.slotId)&&(identical(other.percentOff, _this.percentOff) || other.percentOff == _this.percentOff)&&(identical(other.referencePricePaise, _this.referencePricePaise) || other.referencePricePaise == _this.referencePricePaise)&&(identical(other.dealPricePaise, _this.dealPricePaise) || other.dealPricePaise == _this.dealPricePaise)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SlotDiscount;
  return Object.hash(runtimeType,_this.id,_this.slotId,_this.percentOff,_this.referencePricePaise,_this.dealPricePaise,_this.startsAt,_this.endsAt,_this.createdBy,_this.isActive);
}

@override
String toString() {
  final _this = this as SlotDiscount;
  return 'SlotDiscount(id: ${_this.id}, slotId: ${_this.slotId}, percentOff: ${_this.percentOff}, referencePricePaise: ${_this.referencePricePaise}, dealPricePaise: ${_this.dealPricePaise}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, createdBy: ${_this.createdBy}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $SlotDiscountCopyWith<$Res>  {
  factory $SlotDiscountCopyWith(SlotDiscount value, $Res Function(SlotDiscount) _then) = _$SlotDiscountCopyWithImpl;
@useResult
$Res call({
 String id, String slotId, int percentOff, int referencePricePaise, int dealPricePaise, DateTime startsAt, DateTime endsAt, String createdBy, bool isActive
});




}
/// @nodoc
class _$SlotDiscountCopyWithImpl<$Res>
    implements $SlotDiscountCopyWith<$Res> {
  _$SlotDiscountCopyWithImpl(this._self, this._then);

  final SlotDiscount _self;
  final $Res Function(SlotDiscount) _then;

/// Create a copy of SlotDiscount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slotId = null,Object? percentOff = null,Object? referencePricePaise = null,Object? dealPricePaise = null,Object? startsAt = null,Object? endsAt = null,Object? createdBy = null,Object? isActive = null,}) {
  return _then(SlotDiscount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,percentOff: null == percentOff ? _self.percentOff : percentOff // ignore: cast_nullable_to_non_nullable
as int,referencePricePaise: null == referencePricePaise ? _self.referencePricePaise : referencePricePaise // ignore: cast_nullable_to_non_nullable
as int,dealPricePaise: null == dealPricePaise ? _self.dealPricePaise : dealPricePaise // ignore: cast_nullable_to_non_nullable
as int,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SlotDiscount].
extension SlotDiscountPatterns on SlotDiscount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SlotDiscount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SlotDiscount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SlotDiscount value)  $default,){
final _that = this;
switch (_that) {
case _SlotDiscount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SlotDiscount value)?  $default,){
final _that = this;
switch (_that) {
case _SlotDiscount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slotId,  int percentOff,  int referencePricePaise,  int dealPricePaise,  DateTime startsAt,  DateTime endsAt,  String createdBy,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SlotDiscount() when $default != null:
return $default(_that.id,_that.slotId,_that.percentOff,_that.referencePricePaise,_that.dealPricePaise,_that.startsAt,_that.endsAt,_that.createdBy,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slotId,  int percentOff,  int referencePricePaise,  int dealPricePaise,  DateTime startsAt,  DateTime endsAt,  String createdBy,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _SlotDiscount():
return $default(_that.id,_that.slotId,_that.percentOff,_that.referencePricePaise,_that.dealPricePaise,_that.startsAt,_that.endsAt,_that.createdBy,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slotId,  int percentOff,  int referencePricePaise,  int dealPricePaise,  DateTime startsAt,  DateTime endsAt,  String createdBy,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _SlotDiscount() when $default != null:
return $default(_that.id,_that.slotId,_that.percentOff,_that.referencePricePaise,_that.dealPricePaise,_that.startsAt,_that.endsAt,_that.createdBy,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _SlotDiscount extends SlotDiscount {
  const _SlotDiscount({required this.id, required this.slotId, required this.percentOff, required this.referencePricePaise, required this.dealPricePaise, required this.startsAt, required this.endsAt, required this.createdBy, this.isActive = true}): super._();
  factory _SlotDiscount.fromJson(Map<String, dynamic> json) => _$SlotDiscountFromJson(json);

@override final  String id;
@override final  String slotId;
@override final  int percentOff;
@override final  int referencePricePaise;
@override final  int dealPricePaise;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  String createdBy;
@override@JsonKey() final  bool isActive;

/// Create a copy of SlotDiscount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SlotDiscountCopyWith<_SlotDiscount> get copyWith => __$SlotDiscountCopyWithImpl<_SlotDiscount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SlotDiscountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SlotDiscount&&(identical(other.id, id) || other.id == id)&&(identical(other.slotId, slotId) || other.slotId == slotId)&&(identical(other.percentOff, percentOff) || other.percentOff == percentOff)&&(identical(other.referencePricePaise, referencePricePaise) || other.referencePricePaise == referencePricePaise)&&(identical(other.dealPricePaise, dealPricePaise) || other.dealPricePaise == dealPricePaise)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slotId,percentOff,referencePricePaise,dealPricePaise,startsAt,endsAt,createdBy,isActive);
}

@override
String toString() {
    return 'SlotDiscount(id: $id, slotId: $slotId, percentOff: $percentOff, referencePricePaise: $referencePricePaise, dealPricePaise: $dealPricePaise, startsAt: $startsAt, endsAt: $endsAt, createdBy: $createdBy, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$SlotDiscountCopyWith<$Res> implements $SlotDiscountCopyWith<$Res> {
  factory _$SlotDiscountCopyWith(_SlotDiscount value, $Res Function(_SlotDiscount) _then) = __$SlotDiscountCopyWithImpl;
@override @useResult
$Res call({
 String id, String slotId, int percentOff, int referencePricePaise, int dealPricePaise, DateTime startsAt, DateTime endsAt, String createdBy, bool isActive
});




}
/// @nodoc
class __$SlotDiscountCopyWithImpl<$Res>
    implements _$SlotDiscountCopyWith<$Res> {
  __$SlotDiscountCopyWithImpl(this._self, this._then);

  final _SlotDiscount _self;
  final $Res Function(_SlotDiscount) _then;

/// Create a copy of SlotDiscount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slotId = null,Object? percentOff = null,Object? referencePricePaise = null,Object? dealPricePaise = null,Object? startsAt = null,Object? endsAt = null,Object? createdBy = null,Object? isActive = null,}) {
  return _then(_SlotDiscount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slotId: null == slotId ? _self.slotId : slotId // ignore: cast_nullable_to_non_nullable
as String,percentOff: null == percentOff ? _self.percentOff : percentOff // ignore: cast_nullable_to_non_nullable
as int,referencePricePaise: null == referencePricePaise ? _self.referencePricePaise : referencePricePaise // ignore: cast_nullable_to_non_nullable
as int,dealPricePaise: null == dealPricePaise ? _self.dealPricePaise : dealPricePaise // ignore: cast_nullable_to_non_nullable
as int,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
