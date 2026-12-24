// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'legal_acceptances.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LegalAcceptance {

 String get userId; String get documentId; DateTime get acceptedAt;
/// Create a copy of LegalAcceptance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalAcceptanceCopyWith<LegalAcceptance> get copyWith => _$LegalAcceptanceCopyWithImpl<LegalAcceptance>(this as LegalAcceptance, _$identity);

  /// Serializes this LegalAcceptance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegalAcceptance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalAcceptance&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.documentId, _this.documentId) || other.documentId == _this.documentId)&&(identical(other.acceptedAt, _this.acceptedAt) || other.acceptedAt == _this.acceptedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegalAcceptance;
  return Object.hash(runtimeType,_this.userId,_this.documentId,_this.acceptedAt);
}

@override
String toString() {
  final _this = this as LegalAcceptance;
  return 'LegalAcceptance(userId: ${_this.userId}, documentId: ${_this.documentId}, acceptedAt: ${_this.acceptedAt})';
}


}

/// @nodoc
abstract mixin class $LegalAcceptanceCopyWith<$Res>  {
  factory $LegalAcceptanceCopyWith(LegalAcceptance value, $Res Function(LegalAcceptance) _then) = _$LegalAcceptanceCopyWithImpl;
@useResult
$Res call({
 String userId, String documentId, DateTime acceptedAt
});




}
/// @nodoc
class _$LegalAcceptanceCopyWithImpl<$Res>
    implements $LegalAcceptanceCopyWith<$Res> {
  _$LegalAcceptanceCopyWithImpl(this._self, this._then);

  final LegalAcceptance _self;
  final $Res Function(LegalAcceptance) _then;

/// Create a copy of LegalAcceptance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? documentId = null,Object? acceptedAt = null,}) {
  return _then(LegalAcceptance(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,documentId: null == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String,acceptedAt: null == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LegalAcceptance].
extension LegalAcceptancePatterns on LegalAcceptance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegalAcceptance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegalAcceptance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegalAcceptance value)  $default,){
final _that = this;
switch (_that) {
case _LegalAcceptance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegalAcceptance value)?  $default,){
final _that = this;
switch (_that) {
case _LegalAcceptance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String documentId,  DateTime acceptedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LegalAcceptance() when $default != null:
return $default(_that.userId,_that.documentId,_that.acceptedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String documentId,  DateTime acceptedAt)  $default,) {final _that = this;
switch (_that) {
case _LegalAcceptance():
return $default(_that.userId,_that.documentId,_that.acceptedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String documentId,  DateTime acceptedAt)?  $default,) {final _that = this;
switch (_that) {
case _LegalAcceptance() when $default != null:
return $default(_that.userId,_that.documentId,_that.acceptedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _LegalAcceptance extends LegalAcceptance {
  const _LegalAcceptance({required this.userId, required this.documentId, required this.acceptedAt}): super._();
  factory _LegalAcceptance.fromJson(Map<String, dynamic> json) => _$LegalAcceptanceFromJson(json);

@override final  String userId;
@override final  String documentId;
@override final  DateTime acceptedAt;

/// Create a copy of LegalAcceptance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegalAcceptanceCopyWith<_LegalAcceptance> get copyWith => __$LegalAcceptanceCopyWithImpl<_LegalAcceptance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegalAcceptanceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegalAcceptance&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.documentId, documentId) || other.documentId == documentId)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,documentId,acceptedAt);
}

@override
String toString() {
    return 'LegalAcceptance(userId: $userId, documentId: $documentId, acceptedAt: $acceptedAt)';
}


}

/// @nodoc
abstract mixin class _$LegalAcceptanceCopyWith<$Res> implements $LegalAcceptanceCopyWith<$Res> {
  factory _$LegalAcceptanceCopyWith(_LegalAcceptance value, $Res Function(_LegalAcceptance) _then) = __$LegalAcceptanceCopyWithImpl;
@override @useResult
$Res call({
 String userId, String documentId, DateTime acceptedAt
});




}
/// @nodoc
class __$LegalAcceptanceCopyWithImpl<$Res>
    implements _$LegalAcceptanceCopyWith<$Res> {
  __$LegalAcceptanceCopyWithImpl(this._self, this._then);

  final _LegalAcceptance _self;
  final $Res Function(_LegalAcceptance) _then;

/// Create a copy of LegalAcceptance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? documentId = null,Object? acceptedAt = null,}) {
  return _then(_LegalAcceptance(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,documentId: null == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String,acceptedAt: null == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
