// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hotel_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Hotel {

 String get hotelId; String get tripId; String get name; String get address; DateTime get checkIn; DateTime get checkOut; String? get bookingReference; String? get bookingLink; String? get hotelImage;
/// Create a copy of Hotel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HotelCopyWith<Hotel> get copyWith => _$HotelCopyWithImpl<Hotel>(this as Hotel, _$identity);

  /// Serializes this Hotel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Hotel&&(identical(other.hotelId, hotelId) || other.hotelId == hotelId)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.checkIn, checkIn) || other.checkIn == checkIn)&&(identical(other.checkOut, checkOut) || other.checkOut == checkOut)&&(identical(other.bookingReference, bookingReference) || other.bookingReference == bookingReference)&&(identical(other.bookingLink, bookingLink) || other.bookingLink == bookingLink)&&(identical(other.hotelImage, hotelImage) || other.hotelImage == hotelImage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,hotelId,tripId,name,address,checkIn,checkOut,bookingReference,bookingLink,hotelImage);

@override
String toString() {
  return 'Hotel(hotelId: $hotelId, tripId: $tripId, name: $name, address: $address, checkIn: $checkIn, checkOut: $checkOut, bookingReference: $bookingReference, bookingLink: $bookingLink, hotelImage: $hotelImage)';
}


}

/// @nodoc
abstract mixin class $HotelCopyWith<$Res>  {
  factory $HotelCopyWith(Hotel value, $Res Function(Hotel) _then) = _$HotelCopyWithImpl;
@useResult
$Res call({
 String hotelId, String tripId, String name, String address, DateTime checkIn, DateTime checkOut, String? bookingReference, String? bookingLink, String? hotelImage
});




}
/// @nodoc
class _$HotelCopyWithImpl<$Res>
    implements $HotelCopyWith<$Res> {
  _$HotelCopyWithImpl(this._self, this._then);

  final Hotel _self;
  final $Res Function(Hotel) _then;

/// Create a copy of Hotel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hotelId = null,Object? tripId = null,Object? name = null,Object? address = null,Object? checkIn = null,Object? checkOut = null,Object? bookingReference = freezed,Object? bookingLink = freezed,Object? hotelImage = freezed,}) {
  return _then(_self.copyWith(
hotelId: null == hotelId ? _self.hotelId : hotelId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,checkIn: null == checkIn ? _self.checkIn : checkIn // ignore: cast_nullable_to_non_nullable
as DateTime,checkOut: null == checkOut ? _self.checkOut : checkOut // ignore: cast_nullable_to_non_nullable
as DateTime,bookingReference: freezed == bookingReference ? _self.bookingReference : bookingReference // ignore: cast_nullable_to_non_nullable
as String?,bookingLink: freezed == bookingLink ? _self.bookingLink : bookingLink // ignore: cast_nullable_to_non_nullable
as String?,hotelImage: freezed == hotelImage ? _self.hotelImage : hotelImage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Hotel].
extension HotelPatterns on Hotel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Hotel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Hotel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Hotel value)  $default,){
final _that = this;
switch (_that) {
case _Hotel():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Hotel value)?  $default,){
final _that = this;
switch (_that) {
case _Hotel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String hotelId,  String tripId,  String name,  String address,  DateTime checkIn,  DateTime checkOut,  String? bookingReference,  String? bookingLink,  String? hotelImage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Hotel() when $default != null:
return $default(_that.hotelId,_that.tripId,_that.name,_that.address,_that.checkIn,_that.checkOut,_that.bookingReference,_that.bookingLink,_that.hotelImage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String hotelId,  String tripId,  String name,  String address,  DateTime checkIn,  DateTime checkOut,  String? bookingReference,  String? bookingLink,  String? hotelImage)  $default,) {final _that = this;
switch (_that) {
case _Hotel():
return $default(_that.hotelId,_that.tripId,_that.name,_that.address,_that.checkIn,_that.checkOut,_that.bookingReference,_that.bookingLink,_that.hotelImage);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String hotelId,  String tripId,  String name,  String address,  DateTime checkIn,  DateTime checkOut,  String? bookingReference,  String? bookingLink,  String? hotelImage)?  $default,) {final _that = this;
switch (_that) {
case _Hotel() when $default != null:
return $default(_that.hotelId,_that.tripId,_that.name,_that.address,_that.checkIn,_that.checkOut,_that.bookingReference,_that.bookingLink,_that.hotelImage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Hotel implements Hotel {
  const _Hotel({required this.hotelId, required this.tripId, required this.name, required this.address, required this.checkIn, required this.checkOut, this.bookingReference, this.bookingLink, this.hotelImage});
  factory _Hotel.fromJson(Map<String, dynamic> json) => _$HotelFromJson(json);

@override final  String hotelId;
@override final  String tripId;
@override final  String name;
@override final  String address;
@override final  DateTime checkIn;
@override final  DateTime checkOut;
@override final  String? bookingReference;
@override final  String? bookingLink;
@override final  String? hotelImage;

/// Create a copy of Hotel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HotelCopyWith<_Hotel> get copyWith => __$HotelCopyWithImpl<_Hotel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HotelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Hotel&&(identical(other.hotelId, hotelId) || other.hotelId == hotelId)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.checkIn, checkIn) || other.checkIn == checkIn)&&(identical(other.checkOut, checkOut) || other.checkOut == checkOut)&&(identical(other.bookingReference, bookingReference) || other.bookingReference == bookingReference)&&(identical(other.bookingLink, bookingLink) || other.bookingLink == bookingLink)&&(identical(other.hotelImage, hotelImage) || other.hotelImage == hotelImage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,hotelId,tripId,name,address,checkIn,checkOut,bookingReference,bookingLink,hotelImage);

@override
String toString() {
  return 'Hotel(hotelId: $hotelId, tripId: $tripId, name: $name, address: $address, checkIn: $checkIn, checkOut: $checkOut, bookingReference: $bookingReference, bookingLink: $bookingLink, hotelImage: $hotelImage)';
}


}

/// @nodoc
abstract mixin class _$HotelCopyWith<$Res> implements $HotelCopyWith<$Res> {
  factory _$HotelCopyWith(_Hotel value, $Res Function(_Hotel) _then) = __$HotelCopyWithImpl;
@override @useResult
$Res call({
 String hotelId, String tripId, String name, String address, DateTime checkIn, DateTime checkOut, String? bookingReference, String? bookingLink, String? hotelImage
});




}
/// @nodoc
class __$HotelCopyWithImpl<$Res>
    implements _$HotelCopyWith<$Res> {
  __$HotelCopyWithImpl(this._self, this._then);

  final _Hotel _self;
  final $Res Function(_Hotel) _then;

/// Create a copy of Hotel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hotelId = null,Object? tripId = null,Object? name = null,Object? address = null,Object? checkIn = null,Object? checkOut = null,Object? bookingReference = freezed,Object? bookingLink = freezed,Object? hotelImage = freezed,}) {
  return _then(_Hotel(
hotelId: null == hotelId ? _self.hotelId : hotelId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,checkIn: null == checkIn ? _self.checkIn : checkIn // ignore: cast_nullable_to_non_nullable
as DateTime,checkOut: null == checkOut ? _self.checkOut : checkOut // ignore: cast_nullable_to_non_nullable
as DateTime,bookingReference: freezed == bookingReference ? _self.bookingReference : bookingReference // ignore: cast_nullable_to_non_nullable
as String?,bookingLink: freezed == bookingLink ? _self.bookingLink : bookingLink // ignore: cast_nullable_to_non_nullable
as String?,hotelImage: freezed == hotelImage ? _self.hotelImage : hotelImage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
