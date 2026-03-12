// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flight_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Flight {

 String get flightId; String get tripId; String get airline; String get flightNumber; String get departureAirport; String get arrivalAirport; DateTime get departureTime; DateTime get arrivalTime; String? get terminal; String? get gate; String? get seat; String? get ticketImage; String? get passportHolder; String? get passportNumber;
/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlightCopyWith<Flight> get copyWith => _$FlightCopyWithImpl<Flight>(this as Flight, _$identity);

  /// Serializes this Flight to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Flight&&(identical(other.flightId, flightId) || other.flightId == flightId)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.airline, airline) || other.airline == airline)&&(identical(other.flightNumber, flightNumber) || other.flightNumber == flightNumber)&&(identical(other.departureAirport, departureAirport) || other.departureAirport == departureAirport)&&(identical(other.arrivalAirport, arrivalAirport) || other.arrivalAirport == arrivalAirport)&&(identical(other.departureTime, departureTime) || other.departureTime == departureTime)&&(identical(other.arrivalTime, arrivalTime) || other.arrivalTime == arrivalTime)&&(identical(other.terminal, terminal) || other.terminal == terminal)&&(identical(other.gate, gate) || other.gate == gate)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.ticketImage, ticketImage) || other.ticketImage == ticketImage)&&(identical(other.passportHolder, passportHolder) || other.passportHolder == passportHolder)&&(identical(other.passportNumber, passportNumber) || other.passportNumber == passportNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flightId,tripId,airline,flightNumber,departureAirport,arrivalAirport,departureTime,arrivalTime,terminal,gate,seat,ticketImage,passportHolder,passportNumber);

@override
String toString() {
  return 'Flight(flightId: $flightId, tripId: $tripId, airline: $airline, flightNumber: $flightNumber, departureAirport: $departureAirport, arrivalAirport: $arrivalAirport, departureTime: $departureTime, arrivalTime: $arrivalTime, terminal: $terminal, gate: $gate, seat: $seat, ticketImage: $ticketImage, passportHolder: $passportHolder, passportNumber: $passportNumber)';
}


}

/// @nodoc
abstract mixin class $FlightCopyWith<$Res>  {
  factory $FlightCopyWith(Flight value, $Res Function(Flight) _then) = _$FlightCopyWithImpl;
@useResult
$Res call({
 String flightId, String tripId, String airline, String flightNumber, String departureAirport, String arrivalAirport, DateTime departureTime, DateTime arrivalTime, String? terminal, String? gate, String? seat, String? ticketImage, String? passportHolder, String? passportNumber
});




}
/// @nodoc
class _$FlightCopyWithImpl<$Res>
    implements $FlightCopyWith<$Res> {
  _$FlightCopyWithImpl(this._self, this._then);

  final Flight _self;
  final $Res Function(Flight) _then;

/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? flightId = null,Object? tripId = null,Object? airline = null,Object? flightNumber = null,Object? departureAirport = null,Object? arrivalAirport = null,Object? departureTime = null,Object? arrivalTime = null,Object? terminal = freezed,Object? gate = freezed,Object? seat = freezed,Object? ticketImage = freezed,Object? passportHolder = freezed,Object? passportNumber = freezed,}) {
  return _then(_self.copyWith(
flightId: null == flightId ? _self.flightId : flightId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,airline: null == airline ? _self.airline : airline // ignore: cast_nullable_to_non_nullable
as String,flightNumber: null == flightNumber ? _self.flightNumber : flightNumber // ignore: cast_nullable_to_non_nullable
as String,departureAirport: null == departureAirport ? _self.departureAirport : departureAirport // ignore: cast_nullable_to_non_nullable
as String,arrivalAirport: null == arrivalAirport ? _self.arrivalAirport : arrivalAirport // ignore: cast_nullable_to_non_nullable
as String,departureTime: null == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as DateTime,arrivalTime: null == arrivalTime ? _self.arrivalTime : arrivalTime // ignore: cast_nullable_to_non_nullable
as DateTime,terminal: freezed == terminal ? _self.terminal : terminal // ignore: cast_nullable_to_non_nullable
as String?,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as String?,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as String?,ticketImage: freezed == ticketImage ? _self.ticketImage : ticketImage // ignore: cast_nullable_to_non_nullable
as String?,passportHolder: freezed == passportHolder ? _self.passportHolder : passportHolder // ignore: cast_nullable_to_non_nullable
as String?,passportNumber: freezed == passportNumber ? _self.passportNumber : passportNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Flight].
extension FlightPatterns on Flight {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Flight value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Flight() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Flight value)  $default,){
final _that = this;
switch (_that) {
case _Flight():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Flight value)?  $default,){
final _that = this;
switch (_that) {
case _Flight() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String flightId,  String tripId,  String airline,  String flightNumber,  String departureAirport,  String arrivalAirport,  DateTime departureTime,  DateTime arrivalTime,  String? terminal,  String? gate,  String? seat,  String? ticketImage,  String? passportHolder,  String? passportNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Flight() when $default != null:
return $default(_that.flightId,_that.tripId,_that.airline,_that.flightNumber,_that.departureAirport,_that.arrivalAirport,_that.departureTime,_that.arrivalTime,_that.terminal,_that.gate,_that.seat,_that.ticketImage,_that.passportHolder,_that.passportNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String flightId,  String tripId,  String airline,  String flightNumber,  String departureAirport,  String arrivalAirport,  DateTime departureTime,  DateTime arrivalTime,  String? terminal,  String? gate,  String? seat,  String? ticketImage,  String? passportHolder,  String? passportNumber)  $default,) {final _that = this;
switch (_that) {
case _Flight():
return $default(_that.flightId,_that.tripId,_that.airline,_that.flightNumber,_that.departureAirport,_that.arrivalAirport,_that.departureTime,_that.arrivalTime,_that.terminal,_that.gate,_that.seat,_that.ticketImage,_that.passportHolder,_that.passportNumber);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String flightId,  String tripId,  String airline,  String flightNumber,  String departureAirport,  String arrivalAirport,  DateTime departureTime,  DateTime arrivalTime,  String? terminal,  String? gate,  String? seat,  String? ticketImage,  String? passportHolder,  String? passportNumber)?  $default,) {final _that = this;
switch (_that) {
case _Flight() when $default != null:
return $default(_that.flightId,_that.tripId,_that.airline,_that.flightNumber,_that.departureAirport,_that.arrivalAirport,_that.departureTime,_that.arrivalTime,_that.terminal,_that.gate,_that.seat,_that.ticketImage,_that.passportHolder,_that.passportNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Flight implements Flight {
  const _Flight({required this.flightId, required this.tripId, required this.airline, required this.flightNumber, required this.departureAirport, required this.arrivalAirport, required this.departureTime, required this.arrivalTime, this.terminal, this.gate, this.seat, this.ticketImage, this.passportHolder, this.passportNumber});
  factory _Flight.fromJson(Map<String, dynamic> json) => _$FlightFromJson(json);

@override final  String flightId;
@override final  String tripId;
@override final  String airline;
@override final  String flightNumber;
@override final  String departureAirport;
@override final  String arrivalAirport;
@override final  DateTime departureTime;
@override final  DateTime arrivalTime;
@override final  String? terminal;
@override final  String? gate;
@override final  String? seat;
@override final  String? ticketImage;
@override final  String? passportHolder;
@override final  String? passportNumber;

/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlightCopyWith<_Flight> get copyWith => __$FlightCopyWithImpl<_Flight>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlightToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Flight&&(identical(other.flightId, flightId) || other.flightId == flightId)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.airline, airline) || other.airline == airline)&&(identical(other.flightNumber, flightNumber) || other.flightNumber == flightNumber)&&(identical(other.departureAirport, departureAirport) || other.departureAirport == departureAirport)&&(identical(other.arrivalAirport, arrivalAirport) || other.arrivalAirport == arrivalAirport)&&(identical(other.departureTime, departureTime) || other.departureTime == departureTime)&&(identical(other.arrivalTime, arrivalTime) || other.arrivalTime == arrivalTime)&&(identical(other.terminal, terminal) || other.terminal == terminal)&&(identical(other.gate, gate) || other.gate == gate)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.ticketImage, ticketImage) || other.ticketImage == ticketImage)&&(identical(other.passportHolder, passportHolder) || other.passportHolder == passportHolder)&&(identical(other.passportNumber, passportNumber) || other.passportNumber == passportNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flightId,tripId,airline,flightNumber,departureAirport,arrivalAirport,departureTime,arrivalTime,terminal,gate,seat,ticketImage,passportHolder,passportNumber);

@override
String toString() {
  return 'Flight(flightId: $flightId, tripId: $tripId, airline: $airline, flightNumber: $flightNumber, departureAirport: $departureAirport, arrivalAirport: $arrivalAirport, departureTime: $departureTime, arrivalTime: $arrivalTime, terminal: $terminal, gate: $gate, seat: $seat, ticketImage: $ticketImage, passportHolder: $passportHolder, passportNumber: $passportNumber)';
}


}

/// @nodoc
abstract mixin class _$FlightCopyWith<$Res> implements $FlightCopyWith<$Res> {
  factory _$FlightCopyWith(_Flight value, $Res Function(_Flight) _then) = __$FlightCopyWithImpl;
@override @useResult
$Res call({
 String flightId, String tripId, String airline, String flightNumber, String departureAirport, String arrivalAirport, DateTime departureTime, DateTime arrivalTime, String? terminal, String? gate, String? seat, String? ticketImage, String? passportHolder, String? passportNumber
});




}
/// @nodoc
class __$FlightCopyWithImpl<$Res>
    implements _$FlightCopyWith<$Res> {
  __$FlightCopyWithImpl(this._self, this._then);

  final _Flight _self;
  final $Res Function(_Flight) _then;

/// Create a copy of Flight
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? flightId = null,Object? tripId = null,Object? airline = null,Object? flightNumber = null,Object? departureAirport = null,Object? arrivalAirport = null,Object? departureTime = null,Object? arrivalTime = null,Object? terminal = freezed,Object? gate = freezed,Object? seat = freezed,Object? ticketImage = freezed,Object? passportHolder = freezed,Object? passportNumber = freezed,}) {
  return _then(_Flight(
flightId: null == flightId ? _self.flightId : flightId // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,airline: null == airline ? _self.airline : airline // ignore: cast_nullable_to_non_nullable
as String,flightNumber: null == flightNumber ? _self.flightNumber : flightNumber // ignore: cast_nullable_to_non_nullable
as String,departureAirport: null == departureAirport ? _self.departureAirport : departureAirport // ignore: cast_nullable_to_non_nullable
as String,arrivalAirport: null == arrivalAirport ? _self.arrivalAirport : arrivalAirport // ignore: cast_nullable_to_non_nullable
as String,departureTime: null == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as DateTime,arrivalTime: null == arrivalTime ? _self.arrivalTime : arrivalTime // ignore: cast_nullable_to_non_nullable
as DateTime,terminal: freezed == terminal ? _self.terminal : terminal // ignore: cast_nullable_to_non_nullable
as String?,gate: freezed == gate ? _self.gate : gate // ignore: cast_nullable_to_non_nullable
as String?,seat: freezed == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as String?,ticketImage: freezed == ticketImage ? _self.ticketImage : ticketImage // ignore: cast_nullable_to_non_nullable
as String?,passportHolder: freezed == passportHolder ? _self.passportHolder : passportHolder // ignore: cast_nullable_to_non_nullable
as String?,passportNumber: freezed == passportNumber ? _self.passportNumber : passportNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
