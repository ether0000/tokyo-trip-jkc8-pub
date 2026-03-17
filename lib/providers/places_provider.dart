import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tokyo_trip_planner/repositories/places_repository.dart';

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  return PlacesRepository();
});
