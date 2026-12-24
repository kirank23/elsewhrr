// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profiles.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Profile {

 String get id; String get fullName; String get username; String? get phoneE164; String? get email; String? get avatarUrl; String? get about; String? get homeCityId; List<String> get interests; String get languageCode; String get displayCurrency; int get xp; int get levelId; String get referralCode; bool get findableByPhone; bool get showOnLeaderboards; bool get friendsCanSeeTrips; bool get isDeleted; String? get joinedViaHostId; DateTime? get hostLinkOpenedAt; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.phoneE164, _this.phoneE164) || other.phoneE164 == _this.phoneE164)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl)&&(identical(other.about, _this.about) || other.about == _this.about)&&(identical(other.homeCityId, _this.homeCityId) || other.homeCityId == _this.homeCityId)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.displayCurrency, _this.displayCurrency) || other.displayCurrency == _this.displayCurrency)&&(identical(other.xp, _this.xp) || other.xp == _this.xp)&&(identical(other.levelId, _this.levelId) || other.levelId == _this.levelId)&&(identical(other.referralCode, _this.referralCode) || other.referralCode == _this.referralCode)&&(identical(other.findableByPhone, _this.findableByPhone) || other.findableByPhone == _this.findableByPhone)&&(identical(other.showOnLeaderboards, _this.showOnLeaderboards) || other.showOnLeaderboards == _this.showOnLeaderboards)&&(identical(other.friendsCanSeeTrips, _this.friendsCanSeeTrips) || other.friendsCanSeeTrips == _this.friendsCanSeeTrips)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.joinedViaHostId, _this.joinedViaHostId) || other.joinedViaHostId == _this.joinedViaHostId)&&(identical(other.hostLinkOpenedAt, _this.hostLinkOpenedAt) || other.hostLinkOpenedAt == _this.hostLinkOpenedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Profile;
  return Object.hashAll([runtimeType,_this.id,_this.fullName,_this.username,_this.phoneE164,_this.email,_this.avatarUrl,_this.about,_this.homeCityId,const DeepCollectionEquality().hash(_this.interests),_this.languageCode,_this.displayCurrency,_this.xp,_this.levelId,_this.referralCode,_this.findableByPhone,_this.showOnLeaderboards,_this.friendsCanSeeTrips,_this.isDeleted,_this.joinedViaHostId,_this.hostLinkOpenedAt,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(id: ${_this.id}, fullName: ${_this.fullName}, username: ${_this.username}, phoneE164: ${_this.phoneE164}, email: ${_this.email}, avatarUrl: ${_this.avatarUrl}, about: ${_this.about}, homeCityId: ${_this.homeCityId}, interests: ${_this.interests}, languageCode: ${_this.languageCode}, displayCurrency: ${_this.displayCurrency}, xp: ${_this.xp}, levelId: ${_this.levelId}, referralCode: ${_this.referralCode}, findableByPhone: ${_this.findableByPhone}, showOnLeaderboards: ${_this.showOnLeaderboards}, friendsCanSeeTrips: ${_this.friendsCanSeeTrips}, isDeleted: ${_this.isDeleted}, joinedViaHostId: ${_this.joinedViaHostId}, hostLinkOpenedAt: ${_this.hostLinkOpenedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String username, String? phoneE164, String? email, String? avatarUrl, String? about, String? homeCityId, List<String> interests, String languageCode, String displayCurrency, int xp, int levelId, String referralCode, bool findableByPhone, bool showOnLeaderboards, bool friendsCanSeeTrips, bool isDeleted, String? joinedViaHostId, DateTime? hostLinkOpenedAt, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? username = null,Object? phoneE164 = freezed,Object? email = freezed,Object? avatarUrl = freezed,Object? about = freezed,Object? homeCityId = freezed,Object? interests = null,Object? languageCode = null,Object? displayCurrency = null,Object? xp = null,Object? levelId = null,Object? referralCode = null,Object? findableByPhone = null,Object? showOnLeaderboards = null,Object? friendsCanSeeTrips = null,Object? isDeleted = null,Object? joinedViaHostId = freezed,Object? hostLinkOpenedAt = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,phoneE164: freezed == phoneE164 ? _self.phoneE164 : phoneE164 // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,about: freezed == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as String?,homeCityId: freezed == homeCityId ? _self.homeCityId : homeCityId // ignore: cast_nullable_to_non_nullable
as String?,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,displayCurrency: null == displayCurrency ? _self.displayCurrency : displayCurrency // ignore: cast_nullable_to_non_nullable
as String,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int,referralCode: null == referralCode ? _self.referralCode : referralCode // ignore: cast_nullable_to_non_nullable
as String,findableByPhone: null == findableByPhone ? _self.findableByPhone : findableByPhone // ignore: cast_nullable_to_non_nullable
as bool,showOnLeaderboards: null == showOnLeaderboards ? _self.showOnLeaderboards : showOnLeaderboards // ignore: cast_nullable_to_non_nullable
as bool,friendsCanSeeTrips: null == friendsCanSeeTrips ? _self.friendsCanSeeTrips : friendsCanSeeTrips // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,joinedViaHostId: freezed == joinedViaHostId ? _self.joinedViaHostId : joinedViaHostId // ignore: cast_nullable_to_non_nullable
as String?,hostLinkOpenedAt: freezed == hostLinkOpenedAt ? _self.hostLinkOpenedAt : hostLinkOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String username,  String? phoneE164,  String? email,  String? avatarUrl,  String? about,  String? homeCityId,  List<String> interests,  String languageCode,  String displayCurrency,  int xp,  int levelId,  String referralCode,  bool findableByPhone,  bool showOnLeaderboards,  bool friendsCanSeeTrips,  bool isDeleted,  String? joinedViaHostId,  DateTime? hostLinkOpenedAt,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.fullName,_that.username,_that.phoneE164,_that.email,_that.avatarUrl,_that.about,_that.homeCityId,_that.interests,_that.languageCode,_that.displayCurrency,_that.xp,_that.levelId,_that.referralCode,_that.findableByPhone,_that.showOnLeaderboards,_that.friendsCanSeeTrips,_that.isDeleted,_that.joinedViaHostId,_that.hostLinkOpenedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String username,  String? phoneE164,  String? email,  String? avatarUrl,  String? about,  String? homeCityId,  List<String> interests,  String languageCode,  String displayCurrency,  int xp,  int levelId,  String referralCode,  bool findableByPhone,  bool showOnLeaderboards,  bool friendsCanSeeTrips,  bool isDeleted,  String? joinedViaHostId,  DateTime? hostLinkOpenedAt,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.id,_that.fullName,_that.username,_that.phoneE164,_that.email,_that.avatarUrl,_that.about,_that.homeCityId,_that.interests,_that.languageCode,_that.displayCurrency,_that.xp,_that.levelId,_that.referralCode,_that.findableByPhone,_that.showOnLeaderboards,_that.friendsCanSeeTrips,_that.isDeleted,_that.joinedViaHostId,_that.hostLinkOpenedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String username,  String? phoneE164,  String? email,  String? avatarUrl,  String? about,  String? homeCityId,  List<String> interests,  String languageCode,  String displayCurrency,  int xp,  int levelId,  String referralCode,  bool findableByPhone,  bool showOnLeaderboards,  bool friendsCanSeeTrips,  bool isDeleted,  String? joinedViaHostId,  DateTime? hostLinkOpenedAt,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.id,_that.fullName,_that.username,_that.phoneE164,_that.email,_that.avatarUrl,_that.about,_that.homeCityId,_that.interests,_that.languageCode,_that.displayCurrency,_that.xp,_that.levelId,_that.referralCode,_that.findableByPhone,_that.showOnLeaderboards,_that.friendsCanSeeTrips,_that.isDeleted,_that.joinedViaHostId,_that.hostLinkOpenedAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Profile extends Profile {
  const _Profile({required this.id, required this.fullName, required this.username, this.phoneE164, this.email, this.avatarUrl, this.about, this.homeCityId,  List<String> interests = const <String>[], this.languageCode = 'en', this.displayCurrency = 'INR', this.xp = 0, this.levelId = 1, required this.referralCode, this.findableByPhone = true, this.showOnLeaderboards = true, this.friendsCanSeeTrips = true, this.isDeleted = false, this.joinedViaHostId, this.hostLinkOpenedAt, required this.createdAt, required this.updatedAt}): _interests = interests,super._();
  factory _Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

@override final  String id;
@override final  String fullName;
@override final  String username;
@override final  String? phoneE164;
@override final  String? email;
@override final  String? avatarUrl;
@override final  String? about;
@override final  String? homeCityId;
 final  List<String> _interests;
@override@JsonKey() List<String> get interests {
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interests);
}

@override@JsonKey() final  String languageCode;
@override@JsonKey() final  String displayCurrency;
@override@JsonKey() final  int xp;
@override@JsonKey() final  int levelId;
@override final  String referralCode;
@override@JsonKey() final  bool findableByPhone;
@override@JsonKey() final  bool showOnLeaderboards;
@override@JsonKey() final  bool friendsCanSeeTrips;
@override@JsonKey() final  bool isDeleted;
@override final  String? joinedViaHostId;
@override final  DateTime? hostLinkOpenedAt;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.username, username) || other.username == username)&&(identical(other.phoneE164, phoneE164) || other.phoneE164 == phoneE164)&&(identical(other.email, email) || other.email == email)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.about, about) || other.about == about)&&(identical(other.homeCityId, homeCityId) || other.homeCityId == homeCityId)&&const DeepCollectionEquality().equals(other.interests, _interests)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.displayCurrency, displayCurrency) || other.displayCurrency == displayCurrency)&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.levelId, levelId) || other.levelId == levelId)&&(identical(other.referralCode, referralCode) || other.referralCode == referralCode)&&(identical(other.findableByPhone, findableByPhone) || other.findableByPhone == findableByPhone)&&(identical(other.showOnLeaderboards, showOnLeaderboards) || other.showOnLeaderboards == showOnLeaderboards)&&(identical(other.friendsCanSeeTrips, friendsCanSeeTrips) || other.friendsCanSeeTrips == friendsCanSeeTrips)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.joinedViaHostId, joinedViaHostId) || other.joinedViaHostId == joinedViaHostId)&&(identical(other.hostLinkOpenedAt, hostLinkOpenedAt) || other.hostLinkOpenedAt == hostLinkOpenedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,fullName,username,phoneE164,email,avatarUrl,about,homeCityId,const DeepCollectionEquality().hash(_interests),languageCode,displayCurrency,xp,levelId,referralCode,findableByPhone,showOnLeaderboards,friendsCanSeeTrips,isDeleted,joinedViaHostId,hostLinkOpenedAt,createdAt,updatedAt]);
}

@override
String toString() {
    return 'Profile(id: $id, fullName: $fullName, username: $username, phoneE164: $phoneE164, email: $email, avatarUrl: $avatarUrl, about: $about, homeCityId: $homeCityId, interests: $interests, languageCode: $languageCode, displayCurrency: $displayCurrency, xp: $xp, levelId: $levelId, referralCode: $referralCode, findableByPhone: $findableByPhone, showOnLeaderboards: $showOnLeaderboards, friendsCanSeeTrips: $friendsCanSeeTrips, isDeleted: $isDeleted, joinedViaHostId: $joinedViaHostId, hostLinkOpenedAt: $hostLinkOpenedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String username, String? phoneE164, String? email, String? avatarUrl, String? about, String? homeCityId, List<String> interests, String languageCode, String displayCurrency, int xp, int levelId, String referralCode, bool findableByPhone, bool showOnLeaderboards, bool friendsCanSeeTrips, bool isDeleted, String? joinedViaHostId, DateTime? hostLinkOpenedAt, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? username = null,Object? phoneE164 = freezed,Object? email = freezed,Object? avatarUrl = freezed,Object? about = freezed,Object? homeCityId = freezed,Object? interests = null,Object? languageCode = null,Object? displayCurrency = null,Object? xp = null,Object? levelId = null,Object? referralCode = null,Object? findableByPhone = null,Object? showOnLeaderboards = null,Object? friendsCanSeeTrips = null,Object? isDeleted = null,Object? joinedViaHostId = freezed,Object? hostLinkOpenedAt = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Profile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,phoneE164: freezed == phoneE164 ? _self.phoneE164 : phoneE164 // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,about: freezed == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as String?,homeCityId: freezed == homeCityId ? _self.homeCityId : homeCityId // ignore: cast_nullable_to_non_nullable
as String?,interests: null == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,displayCurrency: null == displayCurrency ? _self.displayCurrency : displayCurrency // ignore: cast_nullable_to_non_nullable
as String,xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,levelId: null == levelId ? _self.levelId : levelId // ignore: cast_nullable_to_non_nullable
as int,referralCode: null == referralCode ? _self.referralCode : referralCode // ignore: cast_nullable_to_non_nullable
as String,findableByPhone: null == findableByPhone ? _self.findableByPhone : findableByPhone // ignore: cast_nullable_to_non_nullable
as bool,showOnLeaderboards: null == showOnLeaderboards ? _self.showOnLeaderboards : showOnLeaderboards // ignore: cast_nullable_to_non_nullable
as bool,friendsCanSeeTrips: null == friendsCanSeeTrips ? _self.friendsCanSeeTrips : friendsCanSeeTrips // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,joinedViaHostId: freezed == joinedViaHostId ? _self.joinedViaHostId : joinedViaHostId // ignore: cast_nullable_to_non_nullable
as String?,hostLinkOpenedAt: freezed == hostLinkOpenedAt ? _self.hostLinkOpenedAt : hostLinkOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
