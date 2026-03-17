import 'package:flutter_riverpod/flutter_riverpod.dart';

class CurrentTripNotifier extends Notifier<String> {
  @override
  String build() => 'trip-001';

  void setTrip(String tripId) => state = tripId;
}

final currentTripProvider = NotifierProvider<CurrentTripNotifier, String>(
  CurrentTripNotifier.new,
);
