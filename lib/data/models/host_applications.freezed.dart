// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'host_applications.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HostApplication {

 String get id; String get userId; String get businessName; String get cityId; List<String> get categories; int get yearsRunning; String? get instagramUrl; String? get websiteUrl; String get about; HostApplicationStatus get status; DateTime? get trialVisitAt; String? get adminNote; String? get decidedBy; DateTime? get decidedAt; DateTime get createdAt;
/// Create a copy of HostApplication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HostApplicationCopyWith<HostApplication> get copyWith => _$HostApplicationCopyWithImpl<HostApplication>(this as HostApplication, _$identity);

  /// Serializes this HostApplication to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HostApplication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HostApplication&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.businessName, _this.businessName) || other.businessName == _this.businessName)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.yearsRunning, _this.yearsRunning) || other.yearsRunning == _this.yearsRunning)&&(identical(other.instagramUrl, _this.instagramUrl) || other.instagramUrl == _this.instagramUrl)&&(identical(other.websiteUrl, _this.websiteUrl) || other.websiteUrl == _this.websiteUrl)&&(identical(other.about, _this.about) || other.about == _this.about)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.trialVisitAt, _this.trialVisitAt) || other.trialVisitAt == _this.trialVisitAt)&&(identical(other.adminNote, _this.adminNote) || other.adminNote == _this.adminNote)&&(identical(other.decidedBy, _this.decidedBy) || other.decidedBy == _this.decidedBy)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HostApplication;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.businessName,_this.cityId,const DeepCollectionEquality().hash(_this.categories),_this.yearsRunning,_this.instagramUrl,_this.websiteUrl,_this.about,_this.status,_this.trialVisitAt,_this.adminNote,_this.decidedBy,_this.decidedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as HostApplication;
  return 'HostApplication(id: ${_this.id}, userId: ${_this.userId}, businessName: ${_this.businessName}, cityId: ${_this.cityId}, categories: ${_this.categories}, yearsRunning: ${_this.yearsRunning}, instagramUrl: ${_this.instagramUrl}, websiteUrl: ${_this.websiteUrl}, about: ${_this.about}, status: ${_this.status}, trialVisitAt: ${_this.trialVisitAt}, adminNote: ${_this.adminNote}, decidedBy: ${_this.decidedBy}, decidedAt: ${_this.decidedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $HostApplicationCopyWith<$Res>  {
  factory $HostApplicationCopyWith(HostApplication value, $Res Function(HostApplication) _then) = _$HostApplicationCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String businessName, String cityId, List<String> categories, int yearsRunning, String? instagramUrl, String? websiteUrl, String about, HostApplicationStatus status, DateTime? trialVisitAt, String? adminNote, String? decidedBy, DateTime? decidedAt, DateTime createdAt
});




}
/// @nodoc
class _$HostApplicationCopyWithImpl<$Res>
    implements $HostApplicationCopyWith<$Res> {
  _$HostApplicationCopyWithImpl(this._self, this._then);

  final HostApplication _self;
  final $Res Function(HostApplication) _then;

/// Create a copy of HostApplication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? businessName = null,Object? cityId = null,Object? categories = null,Object? yearsRunning = null,Object? instagramUrl = freezed,Object? websiteUrl = freezed,Object? about = null,Object? status = null,Object? trialVisitAt = freezed,Object? adminNote = freezed,Object? decidedBy = freezed,Object? decidedAt = freezed,Object? createdAt = null,}) {
  return _then(HostApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,yearsRunning: null == yearsRunning ? _self.yearsRunning : yearsRunning // ignore: cast_nullable_to_non_nullable
as int,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,websiteUrl: freezed == websiteUrl ? _self.websiteUrl : websiteUrl // ignore: cast_nullable_to_non_nullable
as String?,about: null == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HostApplicationStatus,trialVisitAt: freezed == trialVisitAt ? _self.trialVisitAt : trialVisitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,adminNote: freezed == adminNote ? _self.adminNote : adminNote // ignore: cast_nullable_to_non_nullable
as String?,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [HostApplication].
extension HostApplicationPatterns on HostApplication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HostApplication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HostApplication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HostApplication value)  $default,){
final _that = this;
switch (_that) {
case _HostApplication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HostApplication value)?  $default,){
final _that = this;
switch (_that) {
case _HostApplication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String businessName,  String cityId,  List<String> categories,  int yearsRunning,  String? instagramUrl,  String? websiteUrl,  String about,  HostApplicationStatus status,  DateTime? trialVisitAt,  String? adminNote,  String? decidedBy,  DateTime? decidedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HostApplication() when $default != null:
return $default(_that.id,_that.userId,_that.businessName,_that.cityId,_that.categories,_that.yearsRunning,_that.instagramUrl,_that.websiteUrl,_that.about,_that.status,_that.trialVisitAt,_that.adminNote,_that.decidedBy,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String businessName,  String cityId,  List<String> categories,  int yearsRunning,  String? instagramUrl,  String? websiteUrl,  String about,  HostApplicationStatus status,  DateTime? trialVisitAt,  String? adminNote,  String? decidedBy,  DateTime? decidedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _HostApplication():
return $default(_that.id,_that.userId,_that.businessName,_that.cityId,_that.categories,_that.yearsRunning,_that.instagramUrl,_that.websiteUrl,_that.about,_that.status,_that.trialVisitAt,_that.adminNote,_that.decidedBy,_that.decidedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String businessName,  String cityId,  List<String> categories,  int yearsRunning,  String? instagramUrl,  String? websiteUrl,  String about,  HostApplicationStatus status,  DateTime? trialVisitAt,  String? adminNote,  String? decidedBy,  DateTime? decidedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _HostApplication() when $default != null:
return $default(_that.id,_that.userId,_that.businessName,_that.cityId,_that.categories,_that.yearsRunning,_that.instagramUrl,_that.websiteUrl,_that.about,_that.status,_that.trialVisitAt,_that.adminNote,_that.decidedBy,_that.decidedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _HostApplication extends HostApplication {
  const _HostApplication({required this.id, required this.userId, required this.businessName, required this.cityId, required  List<String> categories, this.yearsRunning = 0, this.instagramUrl, this.websiteUrl, required this.about, this.status = HostApplicationStatus.submitted, this.trialVisitAt, this.adminNote, this.decidedBy, this.decidedAt, required this.createdAt}): _categories = categories,super._();
  factory _HostApplication.fromJson(Map<String, dynamic> json) => _$HostApplicationFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String businessName;
@override final  String cityId;
 final  List<String> _categories;
@override List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override@JsonKey() final  int yearsRunning;
@override final  String? instagramUrl;
@override final  String? websiteUrl;
@override final  String about;
@override@JsonKey() final  HostApplicationStatus status;
@override final  DateTime? trialVisitAt;
@override final  String? adminNote;
@override final  String? decidedBy;
@override final  DateTime? decidedAt;
@override final  DateTime createdAt;

/// Create a copy of HostApplication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HostApplicationCopyWith<_HostApplication> get copyWith => __$HostApplicationCopyWithImpl<_HostApplication>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HostApplicationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HostApplication&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.yearsRunning, yearsRunning) || other.yearsRunning == yearsRunning)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.websiteUrl, websiteUrl) || other.websiteUrl == websiteUrl)&&(identical(other.about, about) || other.about == about)&&(identical(other.status, status) || other.status == status)&&(identical(other.trialVisitAt, trialVisitAt) || other.trialVisitAt == trialVisitAt)&&(identical(other.adminNote, adminNote) || other.adminNote == adminNote)&&(identical(other.decidedBy, decidedBy) || other.decidedBy == decidedBy)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,businessName,cityId,const DeepCollectionEquality().hash(_categories),yearsRunning,instagramUrl,websiteUrl,about,status,trialVisitAt,adminNote,decidedBy,decidedAt,createdAt);
}

@override
String toString() {
    return 'HostApplication(id: $id, userId: $userId, businessName: $businessName, cityId: $cityId, categories: $categories, yearsRunning: $yearsRunning, instagramUrl: $instagramUrl, websiteUrl: $websiteUrl, about: $about, status: $status, trialVisitAt: $trialVisitAt, adminNote: $adminNote, decidedBy: $decidedBy, decidedAt: $decidedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$HostApplicationCopyWith<$Res> implements $HostApplicationCopyWith<$Res> {
  factory _$HostApplicationCopyWith(_HostApplication value, $Res Function(_HostApplication) _then) = __$HostApplicationCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String businessName, String cityId, List<String> categories, int yearsRunning, String? instagramUrl, String? websiteUrl, String about, HostApplicationStatus status, DateTime? trialVisitAt, String? adminNote, String? decidedBy, DateTime? decidedAt, DateTime createdAt
});




}
/// @nodoc
class __$HostApplicationCopyWithImpl<$Res>
    implements _$HostApplicationCopyWith<$Res> {
  __$HostApplicationCopyWithImpl(this._self, this._then);

  final _HostApplication _self;
  final $Res Function(_HostApplication) _then;

/// Create a copy of HostApplication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? businessName = null,Object? cityId = null,Object? categories = null,Object? yearsRunning = null,Object? instagramUrl = freezed,Object? websiteUrl = freezed,Object? about = null,Object? status = null,Object? trialVisitAt = freezed,Object? adminNote = freezed,Object? decidedBy = freezed,Object? decidedAt = freezed,Object? createdAt = null,}) {
  return _then(_HostApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,yearsRunning: null == yearsRunning ? _self.yearsRunning : yearsRunning // ignore: cast_nullable_to_non_nullable
as int,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,websiteUrl: freezed == websiteUrl ? _self.websiteUrl : websiteUrl // ignore: cast_nullable_to_non_nullable
as String?,about: null == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HostApplicationStatus,trialVisitAt: freezed == trialVisitAt ? _self.trialVisitAt : trialVisitAt // ignore: cast_nullable_to_non_nullable
as DateTime?,adminNote: freezed == adminNote ? _self.adminNote : adminNote // ignore: cast_nullable_to_non_nullable
as String?,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as String?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
