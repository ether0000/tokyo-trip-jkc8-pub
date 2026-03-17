import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/flight_model.dart';

class FlightService {
  final String _apiKey = '1f94735c10621bdabc3af8462d9301e9';
  final String _baseUrl = 'http://api.aviationstack.com/v1/flights';

  Future<Flight?> fetchFlightStatus(String flightNumber) async {
    try {
      final url =
          '$_baseUrl?access_key=$_apiKey&flight_iata=${flightNumber.trim()}';
      print('Aviationstack Request URL: $url');

      final response = await http.get(Uri.parse(url));

      print('Aviationstack Status Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['error'] != null) {
          throw Exception(
            'API Error: ${data['error']['message'] ?? 'Unknown error'}',
          );
        }

        if (data['data'] != null && data['data'].isNotEmpty) {
          final flightData = data['data'][0]; // 取第一筆結果

          return Flight(
            flightId: DateTime.now().millisecondsSinceEpoch.toString(),
            tripId: 'trip-001',
            airline: (flightData['airline'] != null)
                ? (flightData['airline']['name'] ?? 'Unknown')
                : 'Unknown',
            flightNumber: flightNumber.toUpperCase(),
            departureAirport: (flightData['departure'] != null)
                ? (flightData['departure']['iata'] ?? '')
                : '',
            arrivalAirport: (flightData['arrival'] != null)
                ? (flightData['arrival']['iata'] ?? '')
                : '',
            departureTime:
                (flightData['departure'] != null &&
                    flightData['departure']['scheduled'] != null)
                ? DateTime.parse(flightData['departure']['scheduled'])
                : DateTime.now(),
            arrivalTime:
                (flightData['arrival'] != null &&
                    flightData['arrival']['scheduled'] != null)
                ? DateTime.parse(flightData['arrival']['scheduled'])
                : DateTime.now(),
            terminal: flightData['departure'] != null
                ? flightData['departure']['terminal']
                : null,
            gate: flightData['departure'] != null
                ? flightData['departure']['gate']
                : null,
          );
        } else {
          print('Aviationstack: No flight found for $flightNumber');
          throw Exception('找不到航班資料，請確認航班號碼是否正確');
        }
      } else {
        throw Exception(
          'API Request Failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Aviationstack fetch error: $e');
      rethrow;
    }
  }
}
