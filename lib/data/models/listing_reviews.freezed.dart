// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'listing_reviews.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ListingReview {

 String get id; String get experienceId; String get versionId; ReviewLevel get level; ListingReviewStatus get status; List<Map<String, dynamic>> get aiFlags; List<Map<String, dynamic>> get requestedChanges; String? get reviewerId; DateTime? get decidedAt; String? get rejectReason; DateTime get submittedAt;
/// Create a copy of ListingReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListingReviewCopyWith<ListingReview> get copyWith => _$ListingReviewCopyWithImpl<ListingReview>(this as ListingReview, _$identity);

  /// Serializes this ListingReview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListingReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListingReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.experienceId, _this.experienceId) || other.experienceId == _this.experienceId)&&(identical(other.versionId, _this.versionId) || other.versionId == _this.versionId)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.aiFlags, _this.aiFlags)&&const DeepCollectionEquality().equals(other.requestedChanges, _this.requestedChanges)&&(identical(other.reviewerId, _this.reviewerId) || other.reviewerId == _this.reviewerId)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&(identical(other.rejectReason, _this.rejectReason) || other.rejectReason == _this.rejectReason)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListingReview;
  return Object.hash(runtimeType,_this.id,_this.experienceId,_this.versionId,_this.level,_this.status,const DeepCollectionEquality().hash(_this.aiFlags),const DeepCollectionEquality().hash(_this.requestedChanges),_this.reviewerId,_this.decidedAt,_this.rejectReason,_this.submittedAt);
}

@override
String toString() {
  final _this = this as ListingReview;
  return 'ListingReview(id: ${_this.id}, experienceId: ${_this.experienceId}, versionId: ${_this.versionId}, level: ${_this.level}, status: ${_this.status}, aiFlags: ${_this.aiFlags}, requestedChanges: ${_this.requestedChanges}, reviewerId: ${_this.reviewerId}, decidedAt: ${_this.decidedAt}, rejectReason: ${_this.rejectReason}, submittedAt: ${_this.submittedAt})';
}


}

/// @nodoc
abstract mixin class $ListingReviewCopyWith<$Res>  {
  factory $ListingReviewCopyWith(ListingReview value, $Res Function(ListingReview) _then) = _$ListingReviewCopyWithImpl;
@useResult
$Res call({
 String id, String experienceId, String versionId, ReviewLevel level, ListingReviewStatus status, List<Map<String, dynamic>> aiFlags, List<Map<String, dynamic>> requestedChanges, String? reviewerId, DateTime? decidedAt, String? rejectReason, DateTime submittedAt
});




}
/// @nodoc
class _$ListingReviewCopyWithImpl<$Res>
    implements $ListingReviewCopyWith<$Res> {
  _$ListingReviewCopyWithImpl(this._self, this._then);

  final ListingReview _self;
  final $Res Function(ListingReview) _then;

/// Create a copy of ListingReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? experienceId = null,Object? versionId = null,Object? level = null,Object? status = null,Object? aiFlags = null,Object? requestedChanges = null,Object? reviewerId = freezed,Object? decidedAt = freezed,Object? rejectReason = freezed,Object? submittedAt = null,}) {
  return _then(ListingReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as ReviewLevel,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ListingReviewStatus,aiFlags: null == aiFlags ? _self.aiFlags : aiFlags // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,requestedChanges: null == requestedChanges ? _self.requestedChanges : requestedChanges // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,reviewerId: freezed == reviewerId ? _self.reviewerId : reviewerId // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ListingReview].
extension ListingReviewPatterns on ListingReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListingReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListingReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListingReview value)  $default,){
final _that = this;
switch (_that) {
case _ListingReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListingReview value)?  $default,){
final _that = this;
switch (_that) {
case _ListingReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String experienceId,  String versionId,  ReviewLevel level,  ListingReviewStatus status,  List<Map<String, dynamic>> aiFlags,  List<Map<String, dynamic>> requestedChanges,  String? reviewerId,  DateTime? decidedAt,  String? rejectReason,  DateTime submittedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListingReview() when $default != null:
return $default(_that.id,_that.experienceId,_that.versionId,_that.level,_that.status,_that.aiFlags,_that.requestedChanges,_that.reviewerId,_that.decidedAt,_that.rejectReason,_that.submittedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String experienceId,  String versionId,  ReviewLevel level,  ListingReviewStatus status,  List<Map<String, dynamic>> aiFlags,  List<Map<String, dynamic>> requestedChanges,  String? reviewerId,  DateTime? decidedAt,  String? rejectReason,  DateTime submittedAt)  $default,) {final _that = this;
switch (_that) {
case _ListingReview():
return $default(_that.id,_that.experienceId,_that.versionId,_that.level,_that.status,_that.aiFlags,_that.requestedChanges,_that.reviewerId,_that.decidedAt,_that.rejectReason,_that.submittedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String experienceId,  String versionId,  ReviewLevel level,  ListingReviewStatus status,  List<Map<String, dynamic>> aiFlags,  List<Map<String, dynamic>> requestedChanges,  String? reviewerId,  DateTime? decidedAt,  String? rejectReason,  DateTime submittedAt)?  $default,) {final _that = this;
switch (_that) {
case _ListingReview() when $default != null:
return $default(_that.id,_that.experienceId,_that.versionId,_that.level,_that.status,_that.aiFlags,_that.requestedChanges,_that.reviewerId,_that.decidedAt,_that.rejectReason,_that.submittedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ListingReview extends ListingReview {
  const _ListingReview({required this.id, required this.experienceId, required this.versionId, required this.level, this.status = ListingReviewStatus.pending,  List<Map<String, dynamic>> aiFlags = const <Map<String, dynamic>>[],  List<Map<String, dynamic>> requestedChanges = const <Map<String, dynamic>>[], this.reviewerId, this.decidedAt, this.rejectReason, required this.submittedAt}): _aiFlags = aiFlags,_requestedChanges = requestedChanges,super._();
  factory _ListingReview.fromJson(Map<String, dynamic> json) => _$ListingReviewFromJson(json);

@override final  String id;
@override final  String experienceId;
@override final  String versionId;
@override final  ReviewLevel level;
@override@JsonKey() final  ListingReviewStatus status;
 final  List<Map<String, dynamic>> _aiFlags;
@override@JsonKey() List<Map<String, dynamic>> get aiFlags {
  if (_aiFlags is EqualUnmodifiableListView) return _aiFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aiFlags);
}

 final  List<Map<String, dynamic>> _requestedChanges;
@override@JsonKey() List<Map<String, dynamic>> get requestedChanges {
  if (_requestedChanges is EqualUnmodifiableListView) return _requestedChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requestedChanges);
}

@override final  String? reviewerId;
@override final  DateTime? decidedAt;
@override final  String? rejectReason;
@override final  DateTime submittedAt;

/// Create a copy of ListingReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListingReviewCopyWith<_ListingReview> get copyWith => __$ListingReviewCopyWithImpl<_ListingReview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListingReviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListingReview&&(identical(other.id, id) || other.id == id)&&(identical(other.experienceId, experienceId) || other.experienceId == experienceId)&&(identical(other.versionId, versionId) || other.versionId == versionId)&&(identical(other.level, level) || other.level == level)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.aiFlags, _aiFlags)&&const DeepCollectionEquality().equals(other.requestedChanges, _requestedChanges)&&(identical(other.reviewerId, reviewerId) || other.reviewerId == reviewerId)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&(identical(other.rejectReason, rejectReason) || other.rejectReason == rejectReason)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,experienceId,versionId,level,status,const DeepCollectionEquality().hash(_aiFlags),const DeepCollectionEquality().hash(_requestedChanges),reviewerId,decidedAt,rejectReason,submittedAt);
}

@override
String toString() {
    return 'ListingReview(id: $id, experienceId: $experienceId, versionId: $versionId, level: $level, status: $status, aiFlags: $aiFlags, requestedChanges: $requestedChanges, reviewerId: $reviewerId, decidedAt: $decidedAt, rejectReason: $rejectReason, submittedAt: $submittedAt)';
}


}

/// @nodoc
abstract mixin class _$ListingReviewCopyWith<$Res> implements $ListingReviewCopyWith<$Res> {
  factory _$ListingReviewCopyWith(_ListingReview value, $Res Function(_ListingReview) _then) = __$ListingReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String experienceId, String versionId, ReviewLevel level, ListingReviewStatus status, List<Map<String, dynamic>> aiFlags, List<Map<String, dynamic>> requestedChanges, String? reviewerId, DateTime? decidedAt, String? rejectReason, DateTime submittedAt
});




}
/// @nodoc
class __$ListingReviewCopyWithImpl<$Res>
    implements _$ListingReviewCopyWith<$Res> {
  __$ListingReviewCopyWithImpl(this._self, this._then);

  final _ListingReview _self;
  final $Res Function(_ListingReview) _then;

/// Create a copy of ListingReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? experienceId = null,Object? versionId = null,Object? level = null,Object? status = null,Object? aiFlags = null,Object? requestedChanges = null,Object? reviewerId = freezed,Object? decidedAt = freezed,Object? rejectReason = freezed,Object? submittedAt = null,}) {
  return _then(_ListingReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,experienceId: null == experienceId ? _self.experienceId : experienceId // ignore: cast_nullable_to_non_nullable
as String,versionId: null == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as ReviewLevel,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ListingReviewStatus,aiFlags: null == aiFlags ? _self._aiFlags : aiFlags // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,requestedChanges: null == requestedChanges ? _self._requestedChanges : requestedChanges // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,reviewerId: freezed == reviewerId ? _self.reviewerId : reviewerId // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
