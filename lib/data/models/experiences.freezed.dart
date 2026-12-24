// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'experiences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Experience {

 String get id; String get hostId; String get cityId; String? get neighbourhoodId; String get categoryId; String get title; String get slug; String get summary; String get description; List<String> get inclusions; List<String> get whatToBring; List<String> get tags; int get durationMinutes; DifficultyLevel get difficulty; int? get minAge; int get maxGroupSize; int get pricePaise; String get meetingPointName; double get meetingLat; double get meetingLng; int get cancellationHours; bool get allowCancellation; bool get allowDateChange; String? get safetyNotes; String? get rainPlan; String? get soloSafetyNotes; int get draftStep; bool get beginnerFriendly; bool get goodForSolo; bool get isMystery; ExperienceStatus get status; String? get liveVersionId; double get ratingAvg; int get ratingCount; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Experience
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExperienceCopyWith<Experience> get copyWith => _$ExperienceCopyWithImpl<Experience>(this as Experience, _$identity);

  /// Serializes this Experience to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Experience;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Experience&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.neighbourhoodId, _this.neighbourhoodId) || other.neighbourhoodId == _this.neighbourhoodId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.inclusions, _this.inclusions)&&const DeepCollectionEquality().equals(other.whatToBring, _this.whatToBring)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.difficulty, _this.difficulty) || other.difficulty == _this.difficulty)&&(identical(other.minAge, _this.minAge) || other.minAge == _this.minAge)&&(identical(other.maxGroupSize, _this.maxGroupSize) || other.maxGroupSize == _this.maxGroupSize)&&(identical(other.pricePaise, _this.pricePaise) || other.pricePaise == _this.pricePaise)&&(identical(other.meetingPointName, _this.meetingPointName) || other.meetingPointName == _this.meetingPointName)&&(identical(other.meetingLat, _this.meetingLat) || other.meetingLat == _this.meetingLat)&&(identical(other.meetingLng, _this.meetingLng) || other.meetingLng == _this.meetingLng)&&(identical(other.cancellationHours, _this.cancellationHours) || other.cancellationHours == _this.cancellationHours)&&(identical(other.allowCancellation, _this.allowCancellation) || other.allowCancellation == _this.allowCancellation)&&(identical(other.allowDateChange, _this.allowDateChange) || other.allowDateChange == _this.allowDateChange)&&(identical(other.safetyNotes, _this.safetyNotes) || other.safetyNotes == _this.safetyNotes)&&(identical(other.rainPlan, _this.rainPlan) || other.rainPlan == _this.rainPlan)&&(identical(other.soloSafetyNotes, _this.soloSafetyNotes) || other.soloSafetyNotes == _this.soloSafetyNotes)&&(identical(other.draftStep, _this.draftStep) || other.draftStep == _this.draftStep)&&(identical(other.beginnerFriendly, _this.beginnerFriendly) || other.beginnerFriendly == _this.beginnerFriendly)&&(identical(other.goodForSolo, _this.goodForSolo) || other.goodForSolo == _this.goodForSolo)&&(identical(other.isMystery, _this.isMystery) || other.isMystery == _this.isMystery)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.liveVersionId, _this.liveVersionId) || other.liveVersionId == _this.liveVersionId)&&(identical(other.ratingAvg, _this.ratingAvg) || other.ratingAvg == _this.ratingAvg)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Experience;
  return Object.hashAll([runtimeType,_this.id,_this.hostId,_this.cityId,_this.neighbourhoodId,_this.categoryId,_this.title,_this.slug,_this.summary,_this.description,const DeepCollectionEquality().hash(_this.inclusions),const DeepCollectionEquality().hash(_this.whatToBring),const DeepCollectionEquality().hash(_this.tags),_this.durationMinutes,_this.difficulty,_this.minAge,_this.maxGroupSize,_this.pricePaise,_this.meetingPointName,_this.meetingLat,_this.meetingLng,_this.cancellationHours,_this.allowCancellation,_this.allowDateChange,_this.safetyNotes,_this.rainPlan,_this.soloSafetyNotes,_this.draftStep,_this.beginnerFriendly,_this.goodForSolo,_this.isMystery,_this.status,_this.liveVersionId,_this.ratingAvg,_this.ratingCount,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as Experience;
  return 'Experience(id: ${_this.id}, hostId: ${_this.hostId}, cityId: ${_this.cityId}, neighbourhoodId: ${_this.neighbourhoodId}, categoryId: ${_this.categoryId}, title: ${_this.title}, slug: ${_this.slug}, summary: ${_this.summary}, description: ${_this.description}, inclusions: ${_this.inclusions}, whatToBring: ${_this.whatToBring}, tags: ${_this.tags}, durationMinutes: ${_this.durationMinutes}, difficulty: ${_this.difficulty}, minAge: ${_this.minAge}, maxGroupSize: ${_this.maxGroupSize}, pricePaise: ${_this.pricePaise}, meetingPointName: ${_this.meetingPointName}, meetingLat: ${_this.meetingLat}, meetingLng: ${_this.meetingLng}, cancellationHours: ${_this.cancellationHours}, allowCancellation: ${_this.allowCancellation}, allowDateChange: ${_this.allowDateChange}, safetyNotes: ${_this.safetyNotes}, rainPlan: ${_this.rainPlan}, soloSafetyNotes: ${_this.soloSafetyNotes}, draftStep: ${_this.draftStep}, beginnerFriendly: ${_this.beginnerFriendly}, goodForSolo: ${_this.goodForSolo}, isMystery: ${_this.isMystery}, status: ${_this.status}, liveVersionId: ${_this.liveVersionId}, ratingAvg: ${_this.ratingAvg}, ratingCount: ${_this.ratingCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ExperienceCopyWith<$Res>  {
  factory $ExperienceCopyWith(Experience value, $Res Function(Experience) _then) = _$ExperienceCopyWithImpl;
@useResult
$Res call({
 String id, String hostId, String cityId, String? neighbourhoodId, String categoryId, String title, String slug, String summary, String description, List<String> inclusions, List<String> whatToBring, List<String> tags, int durationMinutes, DifficultyLevel difficulty, int? minAge, int maxGroupSize, int pricePaise, String meetingPointName, double meetingLat, double meetingLng, int cancellationHours, bool allowCancellation, bool allowDateChange, String? safetyNotes, String? rainPlan, String? soloSafetyNotes, int draftStep, bool beginnerFriendly, bool goodForSolo, bool isMystery, ExperienceStatus status, String? liveVersionId, double ratingAvg, int ratingCount, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$ExperienceCopyWithImpl<$Res>
    implements $ExperienceCopyWith<$Res> {
  _$ExperienceCopyWithImpl(this._self, this._then);

  final Experience _self;
  final $Res Function(Experience) _then;

/// Create a copy of Experience
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? hostId = null,Object? cityId = null,Object? neighbourhoodId = freezed,Object? categoryId = null,Object? title = null,Object? slug = null,Object? summary = null,Object? description = null,Object? inclusions = null,Object? whatToBring = null,Object? tags = null,Object? durationMinutes = null,Object? difficulty = null,Object? minAge = freezed,Object? maxGroupSize = null,Object? pricePaise = null,Object? meetingPointName = null,Object? meetingLat = null,Object? meetingLng = null,Object? cancellationHours = null,Object? allowCancellation = null,Object? allowDateChange = null,Object? safetyNotes = freezed,Object? rainPlan = freezed,Object? soloSafetyNotes = freezed,Object? draftStep = null,Object? beginnerFriendly = null,Object? goodForSolo = null,Object? isMystery = null,Object? status = null,Object? liveVersionId = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Experience(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,neighbourhoodId: freezed == neighbourhoodId ? _self.neighbourhoodId : neighbourhoodId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,inclusions: null == inclusions ? _self.inclusions : inclusions // ignore: cast_nullable_to_non_nullable
as List<String>,whatToBring: null == whatToBring ? _self.whatToBring : whatToBring // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as DifficultyLevel,minAge: freezed == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int?,maxGroupSize: null == maxGroupSize ? _self.maxGroupSize : maxGroupSize // ignore: cast_nullable_to_non_nullable
as int,pricePaise: null == pricePaise ? _self.pricePaise : pricePaise // ignore: cast_nullable_to_non_nullable
as int,meetingPointName: null == meetingPointName ? _self.meetingPointName : meetingPointName // ignore: cast_nullable_to_non_nullable
as String,meetingLat: null == meetingLat ? _self.meetingLat : meetingLat // ignore: cast_nullable_to_non_nullable
as double,meetingLng: null == meetingLng ? _self.meetingLng : meetingLng // ignore: cast_nullable_to_non_nullable
as double,cancellationHours: null == cancellationHours ? _self.cancellationHours : cancellationHours // ignore: cast_nullable_to_non_nullable
as int,allowCancellation: null == allowCancellation ? _self.allowCancellation : allowCancellation // ignore: cast_nullable_to_non_nullable
as bool,allowDateChange: null == allowDateChange ? _self.allowDateChange : allowDateChange // ignore: cast_nullable_to_non_nullable
as bool,safetyNotes: freezed == safetyNotes ? _self.safetyNotes : safetyNotes // ignore: cast_nullable_to_non_nullable
as String?,rainPlan: freezed == rainPlan ? _self.rainPlan : rainPlan // ignore: cast_nullable_to_non_nullable
as String?,soloSafetyNotes: freezed == soloSafetyNotes ? _self.soloSafetyNotes : soloSafetyNotes // ignore: cast_nullable_to_non_nullable
as String?,draftStep: null == draftStep ? _self.draftStep : draftStep // ignore: cast_nullable_to_non_nullable
as int,beginnerFriendly: null == beginnerFriendly ? _self.beginnerFriendly : beginnerFriendly // ignore: cast_nullable_to_non_nullable
as bool,goodForSolo: null == goodForSolo ? _self.goodForSolo : goodForSolo // ignore: cast_nullable_to_non_nullable
as bool,isMystery: null == isMystery ? _self.isMystery : isMystery // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExperienceStatus,liveVersionId: freezed == liveVersionId ? _self.liveVersionId : liveVersionId // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Experience].
extension ExperiencePatterns on Experience {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Experience value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Experience() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Experience value)  $default,){
final _that = this;
switch (_that) {
case _Experience():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Experience value)?  $default,){
final _that = this;
switch (_that) {
case _Experience() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String hostId,  String cityId,  String? neighbourhoodId,  String categoryId,  String title,  String slug,  String summary,  String description,  List<String> inclusions,  List<String> whatToBring,  List<String> tags,  int durationMinutes,  DifficultyLevel difficulty,  int? minAge,  int maxGroupSize,  int pricePaise,  String meetingPointName,  double meetingLat,  double meetingLng,  int cancellationHours,  bool allowCancellation,  bool allowDateChange,  String? safetyNotes,  String? rainPlan,  String? soloSafetyNotes,  int draftStep,  bool beginnerFriendly,  bool goodForSolo,  bool isMystery,  ExperienceStatus status,  String? liveVersionId,  double ratingAvg,  int ratingCount,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Experience() when $default != null:
return $default(_that.id,_that.hostId,_that.cityId,_that.neighbourhoodId,_that.categoryId,_that.title,_that.slug,_that.summary,_that.description,_that.inclusions,_that.whatToBring,_that.tags,_that.durationMinutes,_that.difficulty,_that.minAge,_that.maxGroupSize,_that.pricePaise,_that.meetingPointName,_that.meetingLat,_that.meetingLng,_that.cancellationHours,_that.allowCancellation,_that.allowDateChange,_that.safetyNotes,_that.rainPlan,_that.soloSafetyNotes,_that.draftStep,_that.beginnerFriendly,_that.goodForSolo,_that.isMystery,_that.status,_that.liveVersionId,_that.ratingAvg,_that.ratingCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String hostId,  String cityId,  String? neighbourhoodId,  String categoryId,  String title,  String slug,  String summary,  String description,  List<String> inclusions,  List<String> whatToBring,  List<String> tags,  int durationMinutes,  DifficultyLevel difficulty,  int? minAge,  int maxGroupSize,  int pricePaise,  String meetingPointName,  double meetingLat,  double meetingLng,  int cancellationHours,  bool allowCancellation,  bool allowDateChange,  String? safetyNotes,  String? rainPlan,  String? soloSafetyNotes,  int draftStep,  bool beginnerFriendly,  bool goodForSolo,  bool isMystery,  ExperienceStatus status,  String? liveVersionId,  double ratingAvg,  int ratingCount,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Experience():
return $default(_that.id,_that.hostId,_that.cityId,_that.neighbourhoodId,_that.categoryId,_that.title,_that.slug,_that.summary,_that.description,_that.inclusions,_that.whatToBring,_that.tags,_that.durationMinutes,_that.difficulty,_that.minAge,_that.maxGroupSize,_that.pricePaise,_that.meetingPointName,_that.meetingLat,_that.meetingLng,_that.cancellationHours,_that.allowCancellation,_that.allowDateChange,_that.safetyNotes,_that.rainPlan,_that.soloSafetyNotes,_that.draftStep,_that.beginnerFriendly,_that.goodForSolo,_that.isMystery,_that.status,_that.liveVersionId,_that.ratingAvg,_that.ratingCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String hostId,  String cityId,  String? neighbourhoodId,  String categoryId,  String title,  String slug,  String summary,  String description,  List<String> inclusions,  List<String> whatToBring,  List<String> tags,  int durationMinutes,  DifficultyLevel difficulty,  int? minAge,  int maxGroupSize,  int pricePaise,  String meetingPointName,  double meetingLat,  double meetingLng,  int cancellationHours,  bool allowCancellation,  bool allowDateChange,  String? safetyNotes,  String? rainPlan,  String? soloSafetyNotes,  int draftStep,  bool beginnerFriendly,  bool goodForSolo,  bool isMystery,  ExperienceStatus status,  String? liveVersionId,  double ratingAvg,  int ratingCount,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Experience() when $default != null:
return $default(_that.id,_that.hostId,_that.cityId,_that.neighbourhoodId,_that.categoryId,_that.title,_that.slug,_that.summary,_that.description,_that.inclusions,_that.whatToBring,_that.tags,_that.durationMinutes,_that.difficulty,_that.minAge,_that.maxGroupSize,_that.pricePaise,_that.meetingPointName,_that.meetingLat,_that.meetingLng,_that.cancellationHours,_that.allowCancellation,_that.allowDateChange,_that.safetyNotes,_that.rainPlan,_that.soloSafetyNotes,_that.draftStep,_that.beginnerFriendly,_that.goodForSolo,_that.isMystery,_that.status,_that.liveVersionId,_that.ratingAvg,_that.ratingCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Experience extends Experience {
  const _Experience({required this.id, required this.hostId, required this.cityId, this.neighbourhoodId, required this.categoryId, required this.title, required this.slug, required this.summary, required this.description,  List<String> inclusions = const <String>[],  List<String> whatToBring = const <String>[],  List<String> tags = const <String>[], required this.durationMinutes, this.difficulty = DifficultyLevel.easy, this.minAge, required this.maxGroupSize, required this.pricePaise, required this.meetingPointName, required this.meetingLat, required this.meetingLng, this.cancellationHours = 24, this.allowCancellation = true, this.allowDateChange = true, this.safetyNotes, this.rainPlan, this.soloSafetyNotes, this.draftStep = 1, this.beginnerFriendly = true, this.goodForSolo = false, this.isMystery = false, this.status = ExperienceStatus.draft, this.liveVersionId, this.ratingAvg = 0.0, this.ratingCount = 0, required this.createdAt, required this.updatedAt}): _inclusions = inclusions,_whatToBring = whatToBring,_tags = tags,super._();
  factory _Experience.fromJson(Map<String, dynamic> json) => _$ExperienceFromJson(json);

@override final  String id;
@override final  String hostId;
@override final  String cityId;
@override final  String? neighbourhoodId;
@override final  String categoryId;
@override final  String title;
@override final  String slug;
@override final  String summary;
@override final  String description;
 final  List<String> _inclusions;
@override@JsonKey() List<String> get inclusions {
  if (_inclusions is EqualUnmodifiableListView) return _inclusions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_inclusions);
}

 final  List<String> _whatToBring;
@override@JsonKey() List<String> get whatToBring {
  if (_whatToBring is EqualUnmodifiableListView) return _whatToBring;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_whatToBring);
}

 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  int durationMinutes;
@override@JsonKey() final  DifficultyLevel difficulty;
@override final  int? minAge;
@override final  int maxGroupSize;
@override final  int pricePaise;
@override final  String meetingPointName;
@override final  double meetingLat;
@override final  double meetingLng;
@override@JsonKey() final  int cancellationHours;
@override@JsonKey() final  bool allowCancellation;
@override@JsonKey() final  bool allowDateChange;
@override final  String? safetyNotes;
@override final  String? rainPlan;
@override final  String? soloSafetyNotes;
@override@JsonKey() final  int draftStep;
@override@JsonKey() final  bool beginnerFriendly;
@override@JsonKey() final  bool goodForSolo;
@override@JsonKey() final  bool isMystery;
@override@JsonKey() final  ExperienceStatus status;
@override final  String? liveVersionId;
@override@JsonKey() final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Experience
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExperienceCopyWith<_Experience> get copyWith => __$ExperienceCopyWithImpl<_Experience>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExperienceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Experience&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.neighbourhoodId, neighbourhoodId) || other.neighbourhoodId == neighbourhoodId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.title, title) || other.title == title)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.inclusions, _inclusions)&&const DeepCollectionEquality().equals(other.whatToBring, _whatToBring)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.minAge, minAge) || other.minAge == minAge)&&(identical(other.maxGroupSize, maxGroupSize) || other.maxGroupSize == maxGroupSize)&&(identical(other.pricePaise, pricePaise) || other.pricePaise == pricePaise)&&(identical(other.meetingPointName, meetingPointName) || other.meetingPointName == meetingPointName)&&(identical(other.meetingLat, meetingLat) || other.meetingLat == meetingLat)&&(identical(other.meetingLng, meetingLng) || other.meetingLng == meetingLng)&&(identical(other.cancellationHours, cancellationHours) || other.cancellationHours == cancellationHours)&&(identical(other.allowCancellation, allowCancellation) || other.allowCancellation == allowCancellation)&&(identical(other.allowDateChange, allowDateChange) || other.allowDateChange == allowDateChange)&&(identical(other.safetyNotes, safetyNotes) || other.safetyNotes == safetyNotes)&&(identical(other.rainPlan, rainPlan) || other.rainPlan == rainPlan)&&(identical(other.soloSafetyNotes, soloSafetyNotes) || other.soloSafetyNotes == soloSafetyNotes)&&(identical(other.draftStep, draftStep) || other.draftStep == draftStep)&&(identical(other.beginnerFriendly, beginnerFriendly) || other.beginnerFriendly == beginnerFriendly)&&(identical(other.goodForSolo, goodForSolo) || other.goodForSolo == goodForSolo)&&(identical(other.isMystery, isMystery) || other.isMystery == isMystery)&&(identical(other.status, status) || other.status == status)&&(identical(other.liveVersionId, liveVersionId) || other.liveVersionId == liveVersionId)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,hostId,cityId,neighbourhoodId,categoryId,title,slug,summary,description,const DeepCollectionEquality().hash(_inclusions),const DeepCollectionEquality().hash(_whatToBring),const DeepCollectionEquality().hash(_tags),durationMinutes,difficulty,minAge,maxGroupSize,pricePaise,meetingPointName,meetingLat,meetingLng,cancellationHours,allowCancellation,allowDateChange,safetyNotes,rainPlan,soloSafetyNotes,draftStep,beginnerFriendly,goodForSolo,isMystery,status,liveVersionId,ratingAvg,ratingCount,createdAt,updatedAt]);
}

@override
String toString() {
    return 'Experience(id: $id, hostId: $hostId, cityId: $cityId, neighbourhoodId: $neighbourhoodId, categoryId: $categoryId, title: $title, slug: $slug, summary: $summary, description: $description, inclusions: $inclusions, whatToBring: $whatToBring, tags: $tags, durationMinutes: $durationMinutes, difficulty: $difficulty, minAge: $minAge, maxGroupSize: $maxGroupSize, pricePaise: $pricePaise, meetingPointName: $meetingPointName, meetingLat: $meetingLat, meetingLng: $meetingLng, cancellationHours: $cancellationHours, allowCancellation: $allowCancellation, allowDateChange: $allowDateChange, safetyNotes: $safetyNotes, rainPlan: $rainPlan, soloSafetyNotes: $soloSafetyNotes, draftStep: $draftStep, beginnerFriendly: $beginnerFriendly, goodForSolo: $goodForSolo, isMystery: $isMystery, status: $status, liveVersionId: $liveVersionId, ratingAvg: $ratingAvg, ratingCount: $ratingCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ExperienceCopyWith<$Res> implements $ExperienceCopyWith<$Res> {
  factory _$ExperienceCopyWith(_Experience value, $Res Function(_Experience) _then) = __$ExperienceCopyWithImpl;
@override @useResult
$Res call({
 String id, String hostId, String cityId, String? neighbourhoodId, String categoryId, String title, String slug, String summary, String description, List<String> inclusions, List<String> whatToBring, List<String> tags, int durationMinutes, DifficultyLevel difficulty, int? minAge, int maxGroupSize, int pricePaise, String meetingPointName, double meetingLat, double meetingLng, int cancellationHours, bool allowCancellation, bool allowDateChange, String? safetyNotes, String? rainPlan, String? soloSafetyNotes, int draftStep, bool beginnerFriendly, bool goodForSolo, bool isMystery, ExperienceStatus status, String? liveVersionId, double ratingAvg, int ratingCount, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$ExperienceCopyWithImpl<$Res>
    implements _$ExperienceCopyWith<$Res> {
  __$ExperienceCopyWithImpl(this._self, this._then);

  final _Experience _self;
  final $Res Function(_Experience) _then;

/// Create a copy of Experience
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hostId = null,Object? cityId = null,Object? neighbourhoodId = freezed,Object? categoryId = null,Object? title = null,Object? slug = null,Object? summary = null,Object? description = null,Object? inclusions = null,Object? whatToBring = null,Object? tags = null,Object? durationMinutes = null,Object? difficulty = null,Object? minAge = freezed,Object? maxGroupSize = null,Object? pricePaise = null,Object? meetingPointName = null,Object? meetingLat = null,Object? meetingLng = null,Object? cancellationHours = null,Object? allowCancellation = null,Object? allowDateChange = null,Object? safetyNotes = freezed,Object? rainPlan = freezed,Object? soloSafetyNotes = freezed,Object? draftStep = null,Object? beginnerFriendly = null,Object? goodForSolo = null,Object? isMystery = null,Object? status = null,Object? liveVersionId = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Experience(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,cityId: null == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as String,neighbourhoodId: freezed == neighbourhoodId ? _self.neighbourhoodId : neighbourhoodId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,inclusions: null == inclusions ? _self._inclusions : inclusions // ignore: cast_nullable_to_non_nullable
as List<String>,whatToBring: null == whatToBring ? _self._whatToBring : whatToBring // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,durationMinutes: null == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as DifficultyLevel,minAge: freezed == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int?,maxGroupSize: null == maxGroupSize ? _self.maxGroupSize : maxGroupSize // ignore: cast_nullable_to_non_nullable
as int,pricePaise: null == pricePaise ? _self.pricePaise : pricePaise // ignore: cast_nullable_to_non_nullable
as int,meetingPointName: null == meetingPointName ? _self.meetingPointName : meetingPointName // ignore: cast_nullable_to_non_nullable
as String,meetingLat: null == meetingLat ? _self.meetingLat : meetingLat // ignore: cast_nullable_to_non_nullable
as double,meetingLng: null == meetingLng ? _self.meetingLng : meetingLng // ignore: cast_nullable_to_non_nullable
as double,cancellationHours: null == cancellationHours ? _self.cancellationHours : cancellationHours // ignore: cast_nullable_to_non_nullable
as int,allowCancellation: null == allowCancellation ? _self.allowCancellation : allowCancellation // ignore: cast_nullable_to_non_nullable
as bool,allowDateChange: null == allowDateChange ? _self.allowDateChange : allowDateChange // ignore: cast_nullable_to_non_nullable
as bool,safetyNotes: freezed == safetyNotes ? _self.safetyNotes : safetyNotes // ignore: cast_nullable_to_non_nullable
as String?,rainPlan: freezed == rainPlan ? _self.rainPlan : rainPlan // ignore: cast_nullable_to_non_nullable
as String?,soloSafetyNotes: freezed == soloSafetyNotes ? _self.soloSafetyNotes : soloSafetyNotes // ignore: cast_nullable_to_non_nullable
as String?,draftStep: null == draftStep ? _self.draftStep : draftStep // ignore: cast_nullable_to_non_nullable
as int,beginnerFriendly: null == beginnerFriendly ? _self.beginnerFriendly : beginnerFriendly // ignore: cast_nullable_to_non_nullable
as bool,goodForSolo: null == goodForSolo ? _self.goodForSolo : goodForSolo // ignore: cast_nullable_to_non_nullable
as bool,isMystery: null == isMystery ? _self.isMystery : isMystery // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExperienceStatus,liveVersionId: freezed == liveVersionId ? _self.liveVersionId : liveVersionId // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
