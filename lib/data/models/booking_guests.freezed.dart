// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_guests.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookingGuest {

 String get id; String get bookingId; String? get userId; String get name; bool get isOrganiser; String? get note; GuestStatus get status; DateTime? get checkedInAt; String get qrToken;
/// Create a copy of BookingGuest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingGuestCopyWith<BookingGuest> get copyWith => _$BookingGuestCopyWithImpl<BookingGuest>(this as BookingGuest, _$identity);

  /// Serializes this BookingGuest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookingGuest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingGuest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isOrganiser, _this.isOrganiser) || other.isOrganiser == _this.isOrganiser)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.checkedInAt, _this.checkedInAt) || other.checkedInAt == _this.checkedInAt)&&(identical(other.qrToken, _this.qrToken) || other.qrToken == _this.qrToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookingGuest;
  return Object.hash(runtimeType,_this.id,_this.bookingId,_this.userId,_this.name,_this.isOrganiser,_this.note,_this.status,_this.checkedInAt,_this.qrToken);
}

@override
String toString() {
  final _this = this as BookingGuest;
  return 'BookingGuest(id: ${_this.id}, bookingId: ${_this.bookingId}, userId: ${_this.userId}, name: ${_this.name}, isOrganiser: ${_this.isOrganiser}, note: ${_this.note}, status: ${_this.status}, checkedInAt: ${_this.checkedInAt}, qrToken: ${_this.qrToken})';
}


}

/// @nodoc
abstract mixin class $BookingGuestCopyWith<$Res>  {
  factory $BookingGuestCopyWith(BookingGuest value, $Res Function(BookingGuest) _then) = _$BookingGuestCopyWithImpl;
@useResult
$Res call({
 String id, String bookingId, String? userId, String name, bool isOrganiser, String? note, GuestStatus status, DateTime? checkedInAt, String qrToken
});




}
/// @nodoc
class _$BookingGuestCopyWithImpl<$Res>
    implements $BookingGuestCopyWith<$Res> {
  _$BookingGuestCopyWithImpl(this._self, this._then);

  final BookingGuest _self;
  final $Res Function(BookingGuest) _then;

/// Create a copy of BookingGuest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookingId = null,Object? userId = freezed,Object? name = null,Object? isOrganiser = null,Object? note = freezed,Object? status = null,Object? checkedInAt = freezed,Object? qrToken = null,}) {
  return _then(BookingGuest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isOrganiser: null == isOrganiser ? _self.isOrganiser : isOrganiser // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GuestStatus,checkedInAt: freezed == checkedInAt ? _self.checkedInAt : checkedInAt // ignore: cast_nullable_to_non_nullable
as DateTime?,qrToken: null == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingGuest].
extension BookingGuestPatterns on BookingGuest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingGuest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingGuest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingGuest value)  $default,){
final _that = this;
switch (_that) {
case _BookingGuest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingGuest value)?  $default,){
final _that = this;
switch (_that) {
case _BookingGuest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? userId,  String name,  bool isOrganiser,  String? note,  GuestStatus status,  DateTime? checkedInAt,  String qrToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingGuest() when $default != null:
return $default(_that.id,_that.bookingId,_that.userId,_that.name,_that.isOrganiser,_that.note,_that.status,_that.checkedInAt,_that.qrToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookingId,  String? userId,  String name,  bool isOrganiser,  String? note,  GuestStatus status,  DateTime? checkedInAt,  String qrToken)  $default,) {final _that = this;
switch (_that) {
case _BookingGuest():
return $default(_that.id,_that.bookingId,_that.userId,_that.name,_that.isOrganiser,_that.note,_that.status,_that.checkedInAt,_that.qrToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookingId,  String? userId,  String name,  bool isOrganiser,  String? note,  GuestStatus status,  DateTime? checkedInAt,  String qrToken)?  $default,) {final _that = this;
switch (_that) {
case _BookingGuest() when $default != null:
return $default(_that.id,_that.bookingId,_that.userId,_that.name,_that.isOrganiser,_that.note,_that.status,_that.checkedInAt,_that.qrToken);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _BookingGuest extends BookingGuest {
  const _BookingGuest({required this.id, required this.bookingId, this.userId, required this.name, this.isOrganiser = false, this.note, this.status = GuestStatus.booked, this.checkedInAt, required this.qrToken}): super._();
  factory _BookingGuest.fromJson(Map<String, dynamic> json) => _$BookingGuestFromJson(json);

@override final  String id;
@override final  String bookingId;
@override final  String? userId;
@override final  String name;
@override@JsonKey() final  bool isOrganiser;
@override final  String? note;
@override@JsonKey() final  GuestStatus status;
@override final  DateTime? checkedInAt;
@override final  String qrToken;

/// Create a copy of BookingGuest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingGuestCopyWith<_BookingGuest> get copyWith => __$BookingGuestCopyWithImpl<_BookingGuest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingGuestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingGuest&&(identical(other.id, id) || other.id == id)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.isOrganiser, isOrganiser) || other.isOrganiser == isOrganiser)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.checkedInAt, checkedInAt) || other.checkedInAt == checkedInAt)&&(identical(other.qrToken, qrToken) || other.qrToken == qrToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookingId,userId,name,isOrganiser,note,status,checkedInAt,qrToken);
}

@override
String toString() {
    return 'BookingGuest(id: $id, bookingId: $bookingId, userId: $userId, name: $name, isOrganiser: $isOrganiser, note: $note, status: $status, checkedInAt: $checkedInAt, qrToken: $qrToken)';
}


}

/// @nodoc
abstract mixin class _$BookingGuestCopyWith<$Res> implements $BookingGuestCopyWith<$Res> {
  factory _$BookingGuestCopyWith(_BookingGuest value, $Res Function(_BookingGuest) _then) = __$BookingGuestCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookingId, String? userId, String name, bool isOrganiser, String? note, GuestStatus status, DateTime? checkedInAt, String qrToken
});




}
/// @nodoc
class __$BookingGuestCopyWithImpl<$Res>
    implements _$BookingGuestCopyWith<$Res> {
  __$BookingGuestCopyWithImpl(this._self, this._then);

  final _BookingGuest _self;
  final $Res Function(_BookingGuest) _then;

/// Create a copy of BookingGuest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookingId = null,Object? userId = freezed,Object? name = null,Object? isOrganiser = null,Object? note = freezed,Object? status = null,Object? checkedInAt = freezed,Object? qrToken = null,}) {
  return _then(_BookingGuest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isOrganiser: null == isOrganiser ? _self.isOrganiser : isOrganiser // ignore: cast_nullable_to_non_nullable
as bool,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GuestStatus,checkedInAt: freezed == checkedInAt ? _self.checkedInAt : checkedInAt // ignore: cast_nullable_to_non_nullable
as DateTime?,qrToken: null == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
