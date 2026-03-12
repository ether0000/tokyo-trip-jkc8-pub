// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flight_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Flight _$FlightFromJson(Map<String, dynamic> json) => _Flight(
  flightId: json['flightId'] as String,
  tripId: json['tripId'] as String,
  airline: json['airline'] as String,
  flightNumber: json['flightNumber'] as String,
  departureAirport: json['departureAirport'] as String,
  arrivalAirport: json['arrivalAirport'] as String,
  departureTime: DateTime.parse(json['departureTime'] as String),
  arrivalTime: DateTime.parse(json['arrivalTime'] as String),
  terminal: json['terminal'] as String?,
  gate: json['gate'] as String?,
  seat: json['seat'] as String?,
  ticketImage: json['ticketImage'] as String?,
  passportHolder: json['passportHolder'] as String?,
  passportNumber: json['passportNumber'] as String?,
);

Map<String, dynamic> _$FlightToJson(_Flight instance) => <String, dynamic>{
  'flightId': instance.flightId,
  'tripId': instance.tripId,
  'airline': instance.airline,
  'flightNumber': instance.flightNumber,
  'departureAirport': instance.departureAirport,
  'arrivalAirport': instance.arrivalAirport,
  'departureTime': instance.departureTime.toIso8601String(),
  'arrivalTime': instance.arrivalTime.toIso8601String(),
  'terminal': instance.terminal,
  'gate': instance.gate,
  'seat': instance.seat,
  'ticketImage': instance.ticketImage,
  'passportHolder': instance.passportHolder,
  'passportNumber': instance.passportNumber,
};
