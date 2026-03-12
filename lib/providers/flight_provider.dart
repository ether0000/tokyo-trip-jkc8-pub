import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/flight_model.dart';
import '../services/flight_service.dart';
import './firestore_provider.dart';

part 'flight_provider.g.dart';

// Provider to inject the service
@riverpod
FlightService flightService(Ref ref) {
  return FlightService();
}

@riverpod
class FlightList extends _$FlightList {
  @override
  List<Flight> build() {
    _listenToFirestore();
    return [];
  }

  void _listenToFirestore() {
    final firestore = ref.watch(firestoreServiceProvider);
    firestore.getFlights('trip-001').listen((items) {
      // Use microtask to avoid modifying state during provider build/initialization
      Future.microtask(() {
        state = items;
      });
    });
  }

  Future<void> addFlight(String flightNumber) async {
    final service = ref.read(flightServiceProvider);
    try {
      final flight = await service.fetchFlightStatus(flightNumber);
      if (flight != null) {
        await ref.read(firestoreServiceProvider).saveFlight('trip-001', flight);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeFlight(String flightId) async {
    await ref.read(firestoreServiceProvider).deleteFlight('trip-001', flightId);
  }

  Future<void> updateTicketImage(String flightId, String? imageUrl) async {
    final flight = state.firstWhere((f) => f.flightId == flightId);
    final updated = flight.copyWith(ticketImage: imageUrl);
    await ref.read(firestoreServiceProvider).saveFlight('trip-001', updated);
  }
}
