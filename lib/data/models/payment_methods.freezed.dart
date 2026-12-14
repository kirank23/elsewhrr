// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_methods.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaymentMethod {

 String get id; String get userId; PaymentMethodType get type; String get label; String get gatewayToken; String? get cardBrand; String? get cardLast4; String? get cardExpiry; String? get upiHandle; bool get isDefault; DateTime get createdAt;
/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentMethodCopyWith<PaymentMethod> get copyWith => _$PaymentMethodCopyWithImpl<PaymentMethod>(this as PaymentMethod, _$identity);

  /// Serializes this PaymentMethod to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaymentMethod;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentMethod&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.gatewayToken, _this.gatewayToken) || other.gatewayToken == _this.gatewayToken)&&(identical(other.cardBrand, _this.cardBrand) || other.cardBrand == _this.cardBrand)&&(identical(other.cardLast4, _this.cardLast4) || other.cardLast4 == _this.cardLast4)&&(identical(other.cardExpiry, _this.cardExpiry) || other.cardExpiry == _this.cardExpiry)&&(identical(other.upiHandle, _this.upiHandle) || other.upiHandle == _this.upiHandle)&&(identical(other.isDefault, _this.isDefault) || other.isDefault == _this.isDefault)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentMethod;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.type,_this.label,_this.gatewayToken,_this.cardBrand,_this.cardLast4,_this.cardExpiry,_this.upiHandle,_this.isDefault,_this.createdAt);
}

@override
String toString() {
  final _this = this as PaymentMethod;
  return 'PaymentMethod(id: ${_this.id}, userId: ${_this.userId}, type: ${_this.type}, label: ${_this.label}, gatewayToken: ${_this.gatewayToken}, cardBrand: ${_this.cardBrand}, cardLast4: ${_this.cardLast4}, cardExpiry: ${_this.cardExpiry}, upiHandle: ${_this.upiHandle}, isDefault: ${_this.isDefault}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PaymentMethodCopyWith<$Res>  {
  factory $PaymentMethodCopyWith(PaymentMethod value, $Res Function(PaymentMethod) _then) = _$PaymentMethodCopyWithImpl;
@useResult
$Res call({
 String id, String userId, PaymentMethodType type, String label, String gatewayToken, String? cardBrand, String? cardLast4, String? cardExpiry, String? upiHandle, bool isDefault, DateTime createdAt
});




}
/// @nodoc
class _$PaymentMethodCopyWithImpl<$Res>
    implements $PaymentMethodCopyWith<$Res> {
  _$PaymentMethodCopyWithImpl(this._self, this._then);

  final PaymentMethod _self;
  final $Res Function(PaymentMethod) _then;

/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? type = null,Object? label = null,Object? gatewayToken = null,Object? cardBrand = freezed,Object? cardLast4 = freezed,Object? cardExpiry = freezed,Object? upiHandle = freezed,Object? isDefault = null,Object? createdAt = null,}) {
  return _then(PaymentMethod(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PaymentMethodType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,gatewayToken: null == gatewayToken ? _self.gatewayToken : gatewayToken // ignore: cast_nullable_to_non_nullable
as String,cardBrand: freezed == cardBrand ? _self.cardBrand : cardBrand // ignore: cast_nullable_to_non_nullable
as String?,cardLast4: freezed == cardLast4 ? _self.cardLast4 : cardLast4 // ignore: cast_nullable_to_non_nullable
as String?,cardExpiry: freezed == cardExpiry ? _self.cardExpiry : cardExpiry // ignore: cast_nullable_to_non_nullable
as String?,upiHandle: freezed == upiHandle ? _self.upiHandle : upiHandle // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentMethod].
extension PaymentMethodPatterns on PaymentMethod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentMethod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentMethod value)  $default,){
final _that = this;
switch (_that) {
case _PaymentMethod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentMethod value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  PaymentMethodType type,  String label,  String gatewayToken,  String? cardBrand,  String? cardLast4,  String? cardExpiry,  String? upiHandle,  bool isDefault,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
return $default(_that.id,_that.userId,_that.type,_that.label,_that.gatewayToken,_that.cardBrand,_that.cardLast4,_that.cardExpiry,_that.upiHandle,_that.isDefault,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  PaymentMethodType type,  String label,  String gatewayToken,  String? cardBrand,  String? cardLast4,  String? cardExpiry,  String? upiHandle,  bool isDefault,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PaymentMethod():
return $default(_that.id,_that.userId,_that.type,_that.label,_that.gatewayToken,_that.cardBrand,_that.cardLast4,_that.cardExpiry,_that.upiHandle,_that.isDefault,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  PaymentMethodType type,  String label,  String gatewayToken,  String? cardBrand,  String? cardLast4,  String? cardExpiry,  String? upiHandle,  bool isDefault,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PaymentMethod() when $default != null:
return $default(_that.id,_that.userId,_that.type,_that.label,_that.gatewayToken,_that.cardBrand,_that.cardLast4,_that.cardExpiry,_that.upiHandle,_that.isDefault,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PaymentMethod extends PaymentMethod {
  const _PaymentMethod({required this.id, required this.userId, required this.type, required this.label, required this.gatewayToken, this.cardBrand, this.cardLast4, this.cardExpiry, this.upiHandle, this.isDefault = false, required this.createdAt}): super._();
  factory _PaymentMethod.fromJson(Map<String, dynamic> json) => _$PaymentMethodFromJson(json);

@override final  String id;
@override final  String userId;
@override final  PaymentMethodType type;
@override final  String label;
@override final  String gatewayToken;
@override final  String? cardBrand;
@override final  String? cardLast4;
@override final  String? cardExpiry;
@override final  String? upiHandle;
@override@JsonKey() final  bool isDefault;
@override final  DateTime createdAt;

/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentMethodCopyWith<_PaymentMethod> get copyWith => __$PaymentMethodCopyWithImpl<_PaymentMethod>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentMethodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentMethod&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.type, type) || other.type == type)&&(identical(other.label, label) || other.label == label)&&(identical(other.gatewayToken, gatewayToken) || other.gatewayToken == gatewayToken)&&(identical(other.cardBrand, cardBrand) || other.cardBrand == cardBrand)&&(identical(other.cardLast4, cardLast4) || other.cardLast4 == cardLast4)&&(identical(other.cardExpiry, cardExpiry) || other.cardExpiry == cardExpiry)&&(identical(other.upiHandle, upiHandle) || other.upiHandle == upiHandle)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,type,label,gatewayToken,cardBrand,cardLast4,cardExpiry,upiHandle,isDefault,createdAt);
}

@override
String toString() {
    return 'PaymentMethod(id: $id, userId: $userId, type: $type, label: $label, gatewayToken: $gatewayToken, cardBrand: $cardBrand, cardLast4: $cardLast4, cardExpiry: $cardExpiry, upiHandle: $upiHandle, isDefault: $isDefault, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentMethodCopyWith<$Res> implements $PaymentMethodCopyWith<$Res> {
  factory _$PaymentMethodCopyWith(_PaymentMethod value, $Res Function(_PaymentMethod) _then) = __$PaymentMethodCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, PaymentMethodType type, String label, String gatewayToken, String? cardBrand, String? cardLast4, String? cardExpiry, String? upiHandle, bool isDefault, DateTime createdAt
});




}
/// @nodoc
class __$PaymentMethodCopyWithImpl<$Res>
    implements _$PaymentMethodCopyWith<$Res> {
  __$PaymentMethodCopyWithImpl(this._self, this._then);

  final _PaymentMethod _self;
  final $Res Function(_PaymentMethod) _then;

/// Create a copy of PaymentMethod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? type = null,Object? label = null,Object? gatewayToken = null,Object? cardBrand = freezed,Object? cardLast4 = freezed,Object? cardExpiry = freezed,Object? upiHandle = freezed,Object? isDefault = null,Object? createdAt = null,}) {
  return _then(_PaymentMethod(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PaymentMethodType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,gatewayToken: null == gatewayToken ? _self.gatewayToken : gatewayToken // ignore: cast_nullable_to_non_nullable
as String,cardBrand: freezed == cardBrand ? _self.cardBrand : cardBrand // ignore: cast_nullable_to_non_nullable
as String?,cardLast4: freezed == cardLast4 ? _self.cardLast4 : cardLast4 // ignore: cast_nullable_to_non_nullable
as String?,cardExpiry: freezed == cardExpiry ? _self.cardExpiry : cardExpiry // ignore: cast_nullable_to_non_nullable
as String?,upiHandle: freezed == upiHandle ? _self.upiHandle : upiHandle // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
