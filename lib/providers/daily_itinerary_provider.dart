import 'dart:async';
import '../models/itinerary_model.dart';
import './firestore_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DailyVm {
  final String id;
  final DateTime date;
  final int dayNumber;
  final List<TravelEvent> events;

  const DailyVm({
    required this.id,
    required this.date,
    required this.dayNumber,
    required this.events,
  });
}

class DailyItineraryNotifier extends StreamNotifier<List<DailyVm>> {
  @override
  Stream<List<DailyVm>> build() {
    final firestore = ref.watch(firestoreServiceProvider);
    return firestore.getItineraries('trip-001').map((dailyList) {
      // 1. Sort by date
      final sortedList = dailyList.toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      // 2. Recalculate dayNumber and generate VMs
      return sortedList.asMap().entries.map((entry) {
        final index = entry.key;
        final d = entry.value;
        return DailyVm(
          id: d.id,
          date: d.date,
          dayNumber: index + 1, // Correct Day Number
          events: d.events.toList()
            ..sort((a, b) => a.startTime.compareTo(b.startTime)),
        );
      }).toList();
    });
  }

  /// Returns the existing DailyVm for [date], or creates a new one and returns it.
  Future<DailyVm> ensureDay(DateTime date, String tripId) async {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final currentList = state.value ?? [];

    final existing = currentList.where(
      (d) =>
          d.date.year == dateOnly.year &&
          d.date.month == dateOnly.month &&
          d.date.day == dateOnly.day,
    );

    if (existing.isNotEmpty) return existing.first;

    final maxDay = currentList.isEmpty
        ? 0
        : currentList.map((d) => d.dayNumber).reduce((a, b) => a > b ? a : b);
    final newId = 'day_${dateOnly.millisecondsSinceEpoch}';

    final newDayModel = DailyItinerary(
      id: newId,
      tripId: tripId,
      date: dateOnly,
      dayNumber: maxDay + 1,
      events: [],
    );

    await ref.read(firestoreServiceProvider).saveItinerary(tripId, newDayModel);

    return DailyVm(
      id: newId,
      date: dateOnly,
      dayNumber: maxDay + 1,
      events: [],
    );
  }

  Future<void> addEvent(String tripId, String dayId, TravelEvent event) async {
    final firestore = ref.read(firestoreServiceProvider);
    await firestore.addEventTx(tripId, dayId, event);
  }

  Future<void> updateEvent(
    String tripId,
    String dayId,
    TravelEvent event,
  ) async {
    final firestore = ref.read(firestoreServiceProvider);
    await firestore.updateEventTx(tripId, dayId, event);
  }

  Future<void> deleteEvent(String tripId, String dayId, String eventId) async {
    final firestore = ref.read(firestoreServiceProvider);
    await firestore.deleteEventTx(tripId, dayId, eventId);
  }

  Future<void> updateEventsOrder(
    String tripId,
    String dayId,
    List<TravelEvent> reorderedAnytimeEvents,
  ) async {
    final firestore = ref.read(firestoreServiceProvider);
    await firestore.updateEventsOrderTx(tripId, dayId, reorderedAnytimeEvents);
  }

  Future<void> toggleTodo(
    String tripId,
    String dayId,
    String eventId,
    String todoId,
  ) async {
    final firestore = ref.read(firestoreServiceProvider);
    await firestore.toggleTodoTx(tripId, dayId, eventId, todoId);
  }

  Future<void> removeDay(String tripId, String dayId) async {
    await ref.read(firestoreServiceProvider).deleteItinerary(tripId, dayId);
  }
}

final dailyItineraryProvider =
    StreamNotifierProvider.autoDispose<DailyItineraryNotifier, List<DailyVm>>(
      DailyItineraryNotifier.new,
    );
