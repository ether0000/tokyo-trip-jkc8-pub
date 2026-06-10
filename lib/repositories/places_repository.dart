import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class PlaceSearchResult {
  final String description;
  final String placeId;

  PlaceSearchResult({required this.description, required this.placeId});
}

class PlaceDetails {
  final double lat;
  final double lng;
  final String placeId;

  PlaceDetails({required this.lat, required this.lng, required this.placeId});
}

class PlacesRepository {
  final String _apiKey = dotenv.get('GOOGLE_PLACES_API_KEY');

  String _mask(String text) {
    if (_apiKey.isEmpty) return text;
    return text.replaceAll(_apiKey, '***');
  }

  Future<List<PlaceSearchResult>> searchPlaces(String query) async {
    if (query.isEmpty) return [];
    debugPrint('@@@ searchPlaces: Direct Mode, query=$query');

    final uri = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=${Uri.encodeComponent(query)}&key=$_apiKey&language=zh-TW');
    
    debugPrint('@@@ searchPlaces: Requesting Direct URI: ${_mask(uri.toString())}');

    try {
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'OK') {
          final predictions = data['predictions'] as List;
          return predictions
              .map(
                (p) => PlaceSearchResult(
                  description: p['description'],
                  placeId: p['place_id'],
                ),
              )
              .toList();
        } else if (data['status'] == 'ZERO_RESULTS') {
          return [];
        } else {
          throw Exception(_mask('Google API Error: ${data['status']} - ${data['error_message'] ?? 'No message'}'));
        }
      } else {
        throw Exception('HTTP Error: ${res.statusCode}');
      }
    } catch (e) {
      final sanitizedErr = _mask(e.toString());
      debugPrint("Places search error: $sanitizedErr");
      throw Exception(sanitizedErr);
    }
  }

  Future<PlaceDetails> getPlaceDetails(String placeId) async {
    debugPrint('@@@ getPlaceDetails: Direct Mode, placeId=$placeId');
    final uri = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$_apiKey&language=zh-TW&fields=place_id,geometry,formatted_address');
    
    debugPrint('@@@ getPlaceDetails: Requesting Direct URI: ${_mask(uri.toString())}');

    try {
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'OK') {
          final result = data['result'];
          final location = result['geometry']['location'];
          return PlaceDetails(
            lat: location['lat']?.toDouble() ?? 0.0,
            lng: location['lng']?.toDouble() ?? 0.0,
            placeId: placeId,
          );
        } else {
          throw Exception(_mask('Google API Error: ${data['status']} - ${data['error_message'] ?? 'No message'}'));
        }
      } else {
        throw Exception('HTTP Error: ${res.statusCode}');
      }
    } catch (e) {
      final sanitizedErr = _mask(e.toString());
      debugPrint("Places details error: $sanitizedErr");
      throw Exception(sanitizedErr);
    }
  }
}
