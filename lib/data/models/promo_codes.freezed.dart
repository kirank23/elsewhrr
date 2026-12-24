// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promo_codes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PromoCode {

 String get id; String get code; String get title; String? get description; PromoType get type; int? get percentOff; int? get maxDiscountPaise; int? get amountOffPaise; int get minOrderPaise; int get minGuests; bool get firstBookingOnly; bool get stacksWithDeals; String? get cityId; String? get categoryId; bool get requiresEntitlement; int get perUserLimit; int? get totalLimit; int get usedCount; FundedBy get fundedBy; int? get budgetPaise; DateTime get startsAt; DateTime get endsAt; bool get isActive; DateTime? get deletedAt;
/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoCodeCopyWith<PromoCode> get copyWith => _$PromoCodeCopyWithImpl<PromoCode>(this as PromoCode, _$identity);

  /// Serializes this PromoCode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PromoCode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoCode&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.percentOff, _this.percentOff) || other.percentOff == _this.percentOff)&&(identical(other.maxDiscountPaise, _this.maxDiscountPaise) || other.maxDiscountPaise == _this.maxDiscountPaise)&&(identical(other.amountOffPaise, _this.amountOffPaise) || other.amountOffPaise == _this.amountOffPaise)&&(identical(other.minOrderPaise, _this.minOrderPaise) || other.minOrderPaise == _this.minOrderPaise)&&(identical(other.minGuests, _this.minGuests) || other.minGuests == _this.minGuests)&&(identical(other.firstBookingOnly, _this.firstBookingOnly) || other.firstBookingOnly == _this.firstBookingOnly)&&(identical(other.stacksWithDeals, _this.stacksWithDeals) || other.stacksWithDeals == _this.stacksWithDeals)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.requiresEntitlement, _this.requiresEntitlement) || other.requiresEntitlement == _this.requiresEntitlement)&&(identical(other.perUserLimit, _this.perUserLimit) || other.perUserLimit == _this.perUserLimit)&&(identical(other.totalLimit, _this.totalLimit) || other.totalLimit == _this.totalLimit)&&(identical(other.usedCount, _this.usedCount) || other.usedCount == _this.usedCount)&&(identical(other.fundedBy, _this.fundedBy) || other.fundedBy == _this.fundedBy)&&(identical(other.budgetPaise, _this.budgetPaise) || other.budgetPaise == _this.budgetPaise)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PromoCode;
  return Object.hashAll([runtimeType,_this.id,_this.code,_this.title,_this.description,_this.type,_this.percentOff,_this.maxDiscountPaise,_this.amountOffPaise,_this.minOrderPaise,_this.minGuests,_this.firstBookingOnly,_this.stacksWithDeals,_this.cityId,_this.categoryId,_this.requiresEntitlement,_this.perUserLimit,_this.totalLimit,_this.usedCount,_this.fundedBy,_this.budgetPaise,_this.startsAt,_this.endsAt,_this.isActive,_this.deletedAt]);
}

@override
String toString() {
  final _this = this as PromoCode;
  return 'PromoCode(id: ${_this.id}, code: ${_this.code}, title: ${_this.title}, description: ${_this.description}, type: ${_this.type}, percentOff: ${_this.percentOff}, maxDiscountPaise: ${_this.maxDiscountPaise}, amountOffPaise: ${_this.amountOffPaise}, minOrderPaise: ${_this.minOrderPaise}, minGuests: ${_this.minGuests}, firstBookingOnly: ${_this.firstBookingOnly}, stacksWithDeals: ${_this.stacksWithDeals}, cityId: ${_this.cityId}, categoryId: ${_this.categoryId}, requiresEntitlement: ${_this.requiresEntitlement}, perUserLimit: ${_this.perUserLimit}, totalLimit: ${_this.totalLimit}, usedCount: ${_this.usedCount}, fundedBy: ${_this.fundedBy}, budgetPaise: ${_this.budgetPaise}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, isActive: ${_this.isActive}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $PromoCodeCopyWith<$Res>  {
  factory $PromoCodeCopyWith(PromoCode value, $Res Function(PromoCode) _then) = _$PromoCodeCopyWithImpl;
@useResult
$Res call({
 String id, String code, String title, String? description, PromoType type, int? percentOff, int? maxDiscountPaise, int? amountOffPaise, int minOrderPaise, int minGuests, bool firstBookingOnly, bool stacksWithDeals, String? cityId, String? categoryId, bool requiresEntitlement, int perUserLimit, int? totalLimit, int usedCount, FundedBy fundedBy, int? budgetPaise, DateTime startsAt, DateTime endsAt, bool isActive, DateTime? deletedAt
});




}
/// @nodoc
class _$PromoCodeCopyWithImpl<$Res>
    implements $PromoCodeCopyWith<$Res> {
  _$PromoCodeCopyWithImpl(this._self, this._then);

  final PromoCode _self;
  final $Res Function(PromoCode) _then;

/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? title = null,Object? description = freezed,Object? type = null,Object? percentOff = freezed,Object? maxDiscountPaise = freezed,Object? amountOffPaise = freezed,Object? minOrderPaise = null,Object? minGuests = null,Object? firstBookingOnly = null,Object? stacksWithDeals = null,Object? cityId = freezed,Object? categoryId = freezed,Object? requiresEntitlement = null,Object? perUserLimit = null,Object? totalLimit = freezed,Object? usedCount = null,Object? fundedBy = null,Object? budgetPaise = freezed,Object? startsAt = null,Object? endsAt = null,Object? isActive = null,Object? deletedAt = freezed,}) {
  return _then(PromoCode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PromoType,percentOff: freezed == percentOff ? _self.percentOff : percentOff // ignore: cast_nullable_to_non_nullable
as int?,maxDiscountPaise: freezed == maxDiscountPaise ? _self.maxDiscountPaise : maxDiscountPaise // ignore: cast_nullable_to_non_nullable
as int?,amountOffPaise: freezed == amountOffPaise ? _self.amountOffPaise : amountOffPaise // ignore: cast_nullable_to_non_nullable
as int?,minOrderPaise: null == minOrderPaise ? _self.minOrderPaise : minOrderPaise // ignore: cast_nullable_to_non_nullable
as int,minGuests: null == minGuests ? _self.minGuests : minGuests // ignore: cast_nullable_to_non_nullable
as int,firstBookingOnly: null == firstBookingOnly ? _self.firstBookingOnly : firstBookingOnly // ignore: cast_nullable_to_non_nullable
as bool,stacksWithDeals: null == stacksWithDeals ? _self.stacksWithDeals : stacksWithDeals // ignore: cast_nullable_to_non_nullable
as bool,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,requiresEntitlement: null == requiresEntitlement ? _self.requiresEntitlement : requiresEntitlement // ignore: cast_nullable_to_non_nullable
as bool,perUserLimit: null == perUserLimit ? _self.perUserLimit : perUserLimit // ignore: cast_nullable_to_non_nullable
as int,totalLimit: freezed == totalLimit ? _self.totalLimit : totalLimit // ignore: cast_nullable_to_non_nullable
as int?,usedCount: null == usedCount ? _self.usedCount : usedCount // ignore: cast_nullable_to_non_nullable
as int,fundedBy: null == fundedBy ? _self.fundedBy : fundedBy // ignore: cast_nullable_to_non_nullable
as FundedBy,budgetPaise: freezed == budgetPaise ? _self.budgetPaise : budgetPaise // ignore: cast_nullable_to_non_nullable
as int?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoCode].
extension PromoCodePatterns on PromoCode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoCode value)  $default,){
final _that = this;
switch (_that) {
case _PromoCode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoCode value)?  $default,){
final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code,  String title,  String? description,  PromoType type,  int? percentOff,  int? maxDiscountPaise,  int? amountOffPaise,  int minOrderPaise,  int minGuests,  bool firstBookingOnly,  bool stacksWithDeals,  String? cityId,  String? categoryId,  bool requiresEntitlement,  int perUserLimit,  int? totalLimit,  int usedCount,  FundedBy fundedBy,  int? budgetPaise,  DateTime startsAt,  DateTime endsAt,  bool isActive,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
return $default(_that.id,_that.code,_that.title,_that.description,_that.type,_that.percentOff,_that.maxDiscountPaise,_that.amountOffPaise,_that.minOrderPaise,_that.minGuests,_that.firstBookingOnly,_that.stacksWithDeals,_that.cityId,_that.categoryId,_that.requiresEntitlement,_that.perUserLimit,_that.totalLimit,_that.usedCount,_that.fundedBy,_that.budgetPaise,_that.startsAt,_that.endsAt,_that.isActive,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code,  String title,  String? description,  PromoType type,  int? percentOff,  int? maxDiscountPaise,  int? amountOffPaise,  int minOrderPaise,  int minGuests,  bool firstBookingOnly,  bool stacksWithDeals,  String? cityId,  String? categoryId,  bool requiresEntitlement,  int perUserLimit,  int? totalLimit,  int usedCount,  FundedBy fundedBy,  int? budgetPaise,  DateTime startsAt,  DateTime endsAt,  bool isActive,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _PromoCode():
return $default(_that.id,_that.code,_that.title,_that.description,_that.type,_that.percentOff,_that.maxDiscountPaise,_that.amountOffPaise,_that.minOrderPaise,_that.minGuests,_that.firstBookingOnly,_that.stacksWithDeals,_that.cityId,_that.categoryId,_that.requiresEntitlement,_that.perUserLimit,_that.totalLimit,_that.usedCount,_that.fundedBy,_that.budgetPaise,_that.startsAt,_that.endsAt,_that.isActive,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code,  String title,  String? description,  PromoType type,  int? percentOff,  int? maxDiscountPaise,  int? amountOffPaise,  int minOrderPaise,  int minGuests,  bool firstBookingOnly,  bool stacksWithDeals,  String? cityId,  String? categoryId,  bool requiresEntitlement,  int perUserLimit,  int? totalLimit,  int usedCount,  FundedBy fundedBy,  int? budgetPaise,  DateTime startsAt,  DateTime endsAt,  bool isActive,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _PromoCode() when $default != null:
return $default(_that.id,_that.code,_that.title,_that.description,_that.type,_that.percentOff,_that.maxDiscountPaise,_that.amountOffPaise,_that.minOrderPaise,_that.minGuests,_that.firstBookingOnly,_that.stacksWithDeals,_that.cityId,_that.categoryId,_that.requiresEntitlement,_that.perUserLimit,_that.totalLimit,_that.usedCount,_that.fundedBy,_that.budgetPaise,_that.startsAt,_that.endsAt,_that.isActive,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PromoCode extends PromoCode {
  const _PromoCode({required this.id, required this.code, required this.title, this.description, required this.type, this.percentOff, this.maxDiscountPaise, this.amountOffPaise, this.minOrderPaise = 0, this.minGuests = 1, this.firstBookingOnly = false, this.stacksWithDeals = false, this.cityId, this.categoryId, this.requiresEntitlement = false, this.perUserLimit = 1, this.totalLimit, this.usedCount = 0, this.fundedBy = FundedBy.platform, this.budgetPaise, required this.startsAt, required this.endsAt, this.isActive = true, this.deletedAt}): super._();
  factory _PromoCode.fromJson(Map<String, dynamic> json) => _$PromoCodeFromJson(json);

@override final  String id;
@override final  String code;
@override final  String title;
@override final  String? description;
@override final  PromoType type;
@override final  int? percentOff;
@override final  int? maxDiscountPaise;
@override final  int? amountOffPaise;
@override@JsonKey() final  int minOrderPaise;
@override@JsonKey() final  int minGuests;
@override@JsonKey() final  bool firstBookingOnly;
@override@JsonKey() final  bool stacksWithDeals;
@override final  String? cityId;
@override final  String? categoryId;
@override@JsonKey() final  bool requiresEntitlement;
@override@JsonKey() final  int perUserLimit;
@override final  int? totalLimit;
@override@JsonKey() final  int usedCount;
@override@JsonKey() final  FundedBy fundedBy;
@override final  int? budgetPaise;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override@JsonKey() final  bool isActive;
@override final  DateTime? deletedAt;

/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoCodeCopyWith<_PromoCode> get copyWith => __$PromoCodeCopyWithImpl<_PromoCode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoCodeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoCode&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.type, type) || other.type == type)&&(identical(other.percentOff, percentOff) || other.percentOff == percentOff)&&(identical(other.maxDiscountPaise, maxDiscountPaise) || other.maxDiscountPaise == maxDiscountPaise)&&(identical(other.amountOffPaise, amountOffPaise) || other.amountOffPaise == amountOffPaise)&&(identical(other.minOrderPaise, minOrderPaise) || other.minOrderPaise == minOrderPaise)&&(identical(other.minGuests, minGuests) || other.minGuests == minGuests)&&(identical(other.firstBookingOnly, firstBookingOnly) || other.firstBookingOnly == firstBookingOnly)&&(identical(other.stacksWithDeals, stacksWithDeals) || other.stacksWithDeals == stacksWithDeals)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.requiresEntitlement, requiresEntitlement) || other.requiresEntitlement == requiresEntitlement)&&(identical(other.perUserLimit, perUserLimit) || other.perUserLimit == perUserLimit)&&(identical(other.totalLimit, totalLimit) || other.totalLimit == totalLimit)&&(identical(other.usedCount, usedCount) || other.usedCount == usedCount)&&(identical(other.fundedBy, fundedBy) || other.fundedBy == fundedBy)&&(identical(other.budgetPaise, budgetPaise) || other.budgetPaise == budgetPaise)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,code,title,description,type,percentOff,maxDiscountPaise,amountOffPaise,minOrderPaise,minGuests,firstBookingOnly,stacksWithDeals,cityId,categoryId,requiresEntitlement,perUserLimit,totalLimit,usedCount,fundedBy,budgetPaise,startsAt,endsAt,isActive,deletedAt]);
}

@override
String toString() {
    return 'PromoCode(id: $id, code: $code, title: $title, description: $description, type: $type, percentOff: $percentOff, maxDiscountPaise: $maxDiscountPaise, amountOffPaise: $amountOffPaise, minOrderPaise: $minOrderPaise, minGuests: $minGuests, firstBookingOnly: $firstBookingOnly, stacksWithDeals: $stacksWithDeals, cityId: $cityId, categoryId: $categoryId, requiresEntitlement: $requiresEntitlement, perUserLimit: $perUserLimit, totalLimit: $totalLimit, usedCount: $usedCount, fundedBy: $fundedBy, budgetPaise: $budgetPaise, startsAt: $startsAt, endsAt: $endsAt, isActive: $isActive, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$PromoCodeCopyWith<$Res> implements $PromoCodeCopyWith<$Res> {
  factory _$PromoCodeCopyWith(_PromoCode value, $Res Function(_PromoCode) _then) = __$PromoCodeCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String title, String? description, PromoType type, int? percentOff, int? maxDiscountPaise, int? amountOffPaise, int minOrderPaise, int minGuests, bool firstBookingOnly, bool stacksWithDeals, String? cityId, String? categoryId, bool requiresEntitlement, int perUserLimit, int? totalLimit, int usedCount, FundedBy fundedBy, int? budgetPaise, DateTime startsAt, DateTime endsAt, bool isActive, DateTime? deletedAt
});




}
/// @nodoc
class __$PromoCodeCopyWithImpl<$Res>
    implements _$PromoCodeCopyWith<$Res> {
  __$PromoCodeCopyWithImpl(this._self, this._then);

  final _PromoCode _self;
  final $Res Function(_PromoCode) _then;

/// Create a copy of PromoCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? title = null,Object? description = freezed,Object? type = null,Object? percentOff = freezed,Object? maxDiscountPaise = freezed,Object? amountOffPaise = freezed,Object? minOrderPaise = null,Object? minGuests = null,Object? firstBookingOnly = null,Object? stacksWithDeals = null,Object? cityId = freezed,Object? categoryId = freezed,Object? requiresEntitlement = null,Object? perUserLimit = null,Object? totalLimit = freezed,Object? usedCount = null,Object? fundedBy = null,Object? budgetPaise = freezed,Object? startsAt = null,Object? endsAt = null,Object? isActive = null,Object? deletedAt = freezed,}) {
  return _then(_PromoCode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PromoType,percentOff: freezed == percentOff ? _self.percentOff : percentOff // ignore: cast_nullable_to_non_nullable
as int?,maxDiscountPaise: freezed == maxDiscountPaise ? _self.maxDiscountPaise : maxDiscountPaise // ignore: cast_nullable_to_non_nullable
as int?,amountOffPaise: freezed == amountOffPaise ? _self.amountOffPaise : amountOffPaise // ignore: cast_nullable_to_non_nullable
as int?,minOrderPaise: null == minOrderPaise ? _self.minOrderPaise : minOrderPaise // ignore: cast_nullable_to_non_nullable
as int,minGuests: null == minGuests ? _self.minGuests : minGuests // ignore: cast_nullable_to_non_nullable
as int,firstBookingOnly: null == firstBookingOnly ? _self.firstBookingOnly : firstBookingOnly // ignore: cast_nullable_to_non_nullable
as bool,stacksWithDeals: null == stacksWithDeals ? _self.stacksWithDeals : stacksWithDeals // ignore: cast_nullable_to_non_nullable
as bool,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,requiresEntitlement: null == requiresEntitlement ? _self.requiresEntitlement : requiresEntitlement // ignore: cast_nullable_to_non_nullable
as bool,perUserLimit: null == perUserLimit ? _self.perUserLimit : perUserLimit // ignore: cast_nullable_to_non_nullable
as int,totalLimit: freezed == totalLimit ? _self.totalLimit : totalLimit // ignore: cast_nullable_to_non_nullable
as int?,usedCount: null == usedCount ? _self.usedCount : usedCount // ignore: cast_nullable_to_non_nullable
as int,fundedBy: null == fundedBy ? _self.fundedBy : fundedBy // ignore: cast_nullable_to_non_nullable
as FundedBy,budgetPaise: freezed == budgetPaise ? _self.budgetPaise : budgetPaise // ignore: cast_nullable_to_non_nullable
as int?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
