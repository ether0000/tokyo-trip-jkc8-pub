import 'dart:async';
import 'package:tokyo_trip_planner/providers/firestore_provider.dart';
import 'package:tokyo_trip_planner/models/itinerary_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ItineraryNotifier extends AsyncNotifier<List<TravelEvent>> {
  StreamSubscription? _subscription;

  @override
  FutureOr<List<TravelEvent>> build() {
    print('DIAGNOSTIC: ItineraryNotifier.build()');
    ref.onDispose(() {
      print('DIAGNOSTIC: ItineraryNotifier.onDispose()');
      _subscription?.cancel();
    });
    return _listenToFirestore('trip-001');
  }

  Future<List<TravelEvent>> _listenToFirestore(String tripId) {
    final firestore = ref.watch(firestoreServiceProvider);
    final completer = Completer<List<TravelEvent>>();

    _subscription?.cancel();
    _subscription = firestore
        .getItineraries(tripId)
        .listen(
          (dailyList) {
            if (!ref.mounted) return;
            final events = dailyList.expand((daily) => daily.events).toList();

            Future.microtask(() {
              if (!ref.mounted) return;
              state = AsyncValue.data(events);
            });

            if (!completer.isCompleted) completer.complete(events);
          },
          onError: (e) {
            if (!ref.mounted) return;
            if (!completer.isCompleted) completer.completeError(e);
          },
        );

    return completer.future;
  }

  Future<void> add(TravelEvent event, String tripId) async {
    // Logic handled in daily_itinerary_provider
  }
}

final itineraryProvider =
    AsyncNotifierProvider.autoDispose<ItineraryNotifier, List<TravelEvent>>(
      ItineraryNotifier.new,
    );
