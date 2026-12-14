// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commission_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CommissionRule {

 String get id; CommissionScope get scope; String? get categoryId; String? get hostId; int get rateBps; String? get reason; int get version; DateTime get effectiveFrom; DateTime? get effectiveTo; String get createdBy; DateTime get createdAt;
/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommissionRuleCopyWith<CommissionRule> get copyWith => _$CommissionRuleCopyWithImpl<CommissionRule>(this as CommissionRule, _$identity);

  /// Serializes this CommissionRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommissionRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommissionRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.rateBps, _this.rateBps) || other.rateBps == _this.rateBps)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.effectiveFrom, _this.effectiveFrom) || other.effectiveFrom == _this.effectiveFrom)&&(identical(other.effectiveTo, _this.effectiveTo) || other.effectiveTo == _this.effectiveTo)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommissionRule;
  return Object.hash(runtimeType,_this.id,_this.scope,_this.categoryId,_this.hostId,_this.rateBps,_this.reason,_this.version,_this.effectiveFrom,_this.effectiveTo,_this.createdBy,_this.createdAt);
}

@override
String toString() {
  final _this = this as CommissionRule;
  return 'CommissionRule(id: ${_this.id}, scope: ${_this.scope}, categoryId: ${_this.categoryId}, hostId: ${_this.hostId}, rateBps: ${_this.rateBps}, reason: ${_this.reason}, version: ${_this.version}, effectiveFrom: ${_this.effectiveFrom}, effectiveTo: ${_this.effectiveTo}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CommissionRuleCopyWith<$Res>  {
  factory $CommissionRuleCopyWith(CommissionRule value, $Res Function(CommissionRule) _then) = _$CommissionRuleCopyWithImpl;
@useResult
$Res call({
 String id, CommissionScope scope, String? categoryId, String? hostId, int rateBps, String? reason, int version, DateTime effectiveFrom, DateTime? effectiveTo, String createdBy, DateTime createdAt
});




}
/// @nodoc
class _$CommissionRuleCopyWithImpl<$Res>
    implements $CommissionRuleCopyWith<$Res> {
  _$CommissionRuleCopyWithImpl(this._self, this._then);

  final CommissionRule _self;
  final $Res Function(CommissionRule) _then;

/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? scope = null,Object? categoryId = freezed,Object? hostId = freezed,Object? rateBps = null,Object? reason = freezed,Object? version = null,Object? effectiveFrom = null,Object? effectiveTo = freezed,Object? createdBy = null,Object? createdAt = null,}) {
  return _then(CommissionRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as CommissionScope,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String?,rateBps: null == rateBps ? _self.rateBps : rateBps // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,effectiveFrom: null == effectiveFrom ? _self.effectiveFrom : effectiveFrom // ignore: cast_nullable_to_non_nullable
as DateTime,effectiveTo: freezed == effectiveTo ? _self.effectiveTo : effectiveTo // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CommissionRule].
extension CommissionRulePatterns on CommissionRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommissionRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommissionRule value)  $default,){
final _that = this;
switch (_that) {
case _CommissionRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommissionRule value)?  $default,){
final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CommissionScope scope,  String? categoryId,  String? hostId,  int rateBps,  String? reason,  int version,  DateTime effectiveFrom,  DateTime? effectiveTo,  String createdBy,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
return $default(_that.id,_that.scope,_that.categoryId,_that.hostId,_that.rateBps,_that.reason,_that.version,_that.effectiveFrom,_that.effectiveTo,_that.createdBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CommissionScope scope,  String? categoryId,  String? hostId,  int rateBps,  String? reason,  int version,  DateTime effectiveFrom,  DateTime? effectiveTo,  String createdBy,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CommissionRule():
return $default(_that.id,_that.scope,_that.categoryId,_that.hostId,_that.rateBps,_that.reason,_that.version,_that.effectiveFrom,_that.effectiveTo,_that.createdBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CommissionScope scope,  String? categoryId,  String? hostId,  int rateBps,  String? reason,  int version,  DateTime effectiveFrom,  DateTime? effectiveTo,  String createdBy,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CommissionRule() when $default != null:
return $default(_that.id,_that.scope,_that.categoryId,_that.hostId,_that.rateBps,_that.reason,_that.version,_that.effectiveFrom,_that.effectiveTo,_that.createdBy,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CommissionRule extends CommissionRule {
  const _CommissionRule({required this.id, required this.scope, this.categoryId, this.hostId, required this.rateBps, this.reason, required this.version, required this.effectiveFrom, this.effectiveTo, required this.createdBy, required this.createdAt}): super._();
  factory _CommissionRule.fromJson(Map<String, dynamic> json) => _$CommissionRuleFromJson(json);

@override final  String id;
@override final  CommissionScope scope;
@override final  String? categoryId;
@override final  String? hostId;
@override final  int rateBps;
@override final  String? reason;
@override final  int version;
@override final  DateTime effectiveFrom;
@override final  DateTime? effectiveTo;
@override final  String createdBy;
@override final  DateTime createdAt;

/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommissionRuleCopyWith<_CommissionRule> get copyWith => __$CommissionRuleCopyWithImpl<_CommissionRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommissionRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommissionRule&&(identical(other.id, id) || other.id == id)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.rateBps, rateBps) || other.rateBps == rateBps)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.version, version) || other.version == version)&&(identical(other.effectiveFrom, effectiveFrom) || other.effectiveFrom == effectiveFrom)&&(identical(other.effectiveTo, effectiveTo) || other.effectiveTo == effectiveTo)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,scope,categoryId,hostId,rateBps,reason,version,effectiveFrom,effectiveTo,createdBy,createdAt);
}

@override
String toString() {
    return 'CommissionRule(id: $id, scope: $scope, categoryId: $categoryId, hostId: $hostId, rateBps: $rateBps, reason: $reason, version: $version, effectiveFrom: $effectiveFrom, effectiveTo: $effectiveTo, createdBy: $createdBy, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CommissionRuleCopyWith<$Res> implements $CommissionRuleCopyWith<$Res> {
  factory _$CommissionRuleCopyWith(_CommissionRule value, $Res Function(_CommissionRule) _then) = __$CommissionRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, CommissionScope scope, String? categoryId, String? hostId, int rateBps, String? reason, int version, DateTime effectiveFrom, DateTime? effectiveTo, String createdBy, DateTime createdAt
});




}
/// @nodoc
class __$CommissionRuleCopyWithImpl<$Res>
    implements _$CommissionRuleCopyWith<$Res> {
  __$CommissionRuleCopyWithImpl(this._self, this._then);

  final _CommissionRule _self;
  final $Res Function(_CommissionRule) _then;

/// Create a copy of CommissionRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? scope = null,Object? categoryId = freezed,Object? hostId = freezed,Object? rateBps = null,Object? reason = freezed,Object? version = null,Object? effectiveFrom = null,Object? effectiveTo = freezed,Object? createdBy = null,Object? createdAt = null,}) {
  return _then(_CommissionRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as CommissionScope,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,hostId: freezed == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String?,rateBps: null == rateBps ? _self.rateBps : rateBps // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,effectiveFrom: null == effectiveFrom ? _self.effectiveFrom : effectiveFrom // ignore: cast_nullable_to_non_nullable
as DateTime,effectiveTo: freezed == effectiveTo ? _self.effectiveTo : effectiveTo // ignore: cast_nullable_to_non_nullable
as DateTime?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
