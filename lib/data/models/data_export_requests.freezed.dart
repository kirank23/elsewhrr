// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'data_export_requests.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DataExportRequest {

 String get id; String get userId; ExportStatus get status; String? get fileUrl; DateTime get createdAt; DateTime? get completedAt;
/// Create a copy of DataExportRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataExportRequestCopyWith<DataExportRequest> get copyWith => _$DataExportRequestCopyWithImpl<DataExportRequest>(this as DataExportRequest, _$identity);

  /// Serializes this DataExportRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DataExportRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DataExportRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.fileUrl, _this.fileUrl) || other.fileUrl == _this.fileUrl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DataExportRequest;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.status,_this.fileUrl,_this.createdAt,_this.completedAt);
}

@override
String toString() {
  final _this = this as DataExportRequest;
  return 'DataExportRequest(id: ${_this.id}, userId: ${_this.userId}, status: ${_this.status}, fileUrl: ${_this.fileUrl}, createdAt: ${_this.createdAt}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $DataExportRequestCopyWith<$Res>  {
  factory $DataExportRequestCopyWith(DataExportRequest value, $Res Function(DataExportRequest) _then) = _$DataExportRequestCopyWithImpl;
@useResult
$Res call({
 String id, String userId, ExportStatus status, String? fileUrl, DateTime createdAt, DateTime? completedAt
});




}
/// @nodoc
class _$DataExportRequestCopyWithImpl<$Res>
    implements $DataExportRequestCopyWith<$Res> {
  _$DataExportRequestCopyWithImpl(this._self, this._then);

  final DataExportRequest _self;
  final $Res Function(DataExportRequest) _then;

/// Create a copy of DataExportRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? status = null,Object? fileUrl = freezed,Object? createdAt = null,Object? completedAt = freezed,}) {
  return _then(DataExportRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExportStatus,fileUrl: freezed == fileUrl ? _self.fileUrl : fileUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DataExportRequest].
extension DataExportRequestPatterns on DataExportRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DataExportRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DataExportRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DataExportRequest value)  $default,){
final _that = this;
switch (_that) {
case _DataExportRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DataExportRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DataExportRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  ExportStatus status,  String? fileUrl,  DateTime createdAt,  DateTime? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DataExportRequest() when $default != null:
return $default(_that.id,_that.userId,_that.status,_that.fileUrl,_that.createdAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  ExportStatus status,  String? fileUrl,  DateTime createdAt,  DateTime? completedAt)  $default,) {final _that = this;
switch (_that) {
case _DataExportRequest():
return $default(_that.id,_that.userId,_that.status,_that.fileUrl,_that.createdAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  ExportStatus status,  String? fileUrl,  DateTime createdAt,  DateTime? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _DataExportRequest() when $default != null:
return $default(_that.id,_that.userId,_that.status,_that.fileUrl,_that.createdAt,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _DataExportRequest extends DataExportRequest {
  const _DataExportRequest({required this.id, required this.userId, this.status = ExportStatus.requested, this.fileUrl, required this.createdAt, this.completedAt}): super._();
  factory _DataExportRequest.fromJson(Map<String, dynamic> json) => _$DataExportRequestFromJson(json);

@override final  String id;
@override final  String userId;
@override@JsonKey() final  ExportStatus status;
@override final  String? fileUrl;
@override final  DateTime createdAt;
@override final  DateTime? completedAt;

/// Create a copy of DataExportRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataExportRequestCopyWith<_DataExportRequest> get copyWith => __$DataExportRequestCopyWithImpl<_DataExportRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DataExportRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DataExportRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.status, status) || other.status == status)&&(identical(other.fileUrl, fileUrl) || other.fileUrl == fileUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,status,fileUrl,createdAt,completedAt);
}

@override
String toString() {
    return 'DataExportRequest(id: $id, userId: $userId, status: $status, fileUrl: $fileUrl, createdAt: $createdAt, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$DataExportRequestCopyWith<$Res> implements $DataExportRequestCopyWith<$Res> {
  factory _$DataExportRequestCopyWith(_DataExportRequest value, $Res Function(_DataExportRequest) _then) = __$DataExportRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, ExportStatus status, String? fileUrl, DateTime createdAt, DateTime? completedAt
});




}
/// @nodoc
class __$DataExportRequestCopyWithImpl<$Res>
    implements _$DataExportRequestCopyWith<$Res> {
  __$DataExportRequestCopyWithImpl(this._self, this._then);

  final _DataExportRequest _self;
  final $Res Function(_DataExportRequest) _then;

/// Create a copy of DataExportRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? status = null,Object? fileUrl = freezed,Object? createdAt = null,Object? completedAt = freezed,}) {
  return _then(_DataExportRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExportStatus,fileUrl: freezed == fileUrl ? _self.fileUrl : fileUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
