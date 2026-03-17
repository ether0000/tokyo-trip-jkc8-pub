import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hotel_model.dart';
import 'firestore_provider.dart';
import 'trip_provider.dart';
import '../services/firestore_service.dart';

final hotelListProvider = StreamProvider<List<Hotel>>((ref) {
  final firestore = ref.watch(firestoreServiceProvider);
  final tripId = ref.watch(currentTripProvider);
  return firestore.getHotels(tripId);
});

final hotelActionsProvider = Provider((ref) {
  final firestore = ref.watch(firestoreServiceProvider);
  final tripId = ref.watch(currentTripProvider);

  return HotelActions(firestore, tripId);
});

class HotelActions {
  final FirestoreService firestore;
  final String tripId;

  HotelActions(this.firestore, this.tripId);

  Future<void> saveHotel(Hotel hotel) async {
    await firestore.saveHotel(tripId, hotel);
  }

  Future<void> deleteHotel(String hotelId) async {
    await firestore.deleteHotel(tripId, hotelId);
  }
}
