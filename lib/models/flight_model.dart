import 'package:freezed_annotation/freezed_annotation.dart';

part 'flight_model.freezed.dart';
part 'flight_model.g.dart';

@freezed
sealed class Flight with _$Flight {
  const factory Flight({
    required String flightId,
    required String tripId,
    required String airline,
    required String flightNumber,
    required String departureAirport,
    required String arrivalAirport,
    required DateTime departureTime,
    required DateTime arrivalTime,
    String? terminal,
    String? gate,
    String? seat,
    String? ticketImage,
    String? passportHolder,
    String? passportNumber,
  }) = _Flight;

  factory Flight.fromJson(Map<String, dynamic> json) => _$FlightFromJson(json);
}
