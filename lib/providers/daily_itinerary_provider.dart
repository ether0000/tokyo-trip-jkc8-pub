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
    final daily = await firestore.getDetailItinerary(tripId, dayId);
    if (daily == null) return;

    final updatedEvents = [...daily.events, event];
    await firestore.saveItinerary(
      tripId,
      daily.copyWith(events: updatedEvents),
    );
  }

  Future<void> updateEvent(
    String tripId,
    String dayId,
    TravelEvent event,
  ) async {
    final firestore = ref.read(firestoreServiceProvider);
    final daily = await firestore.getDetailItinerary(tripId, dayId);
    if (daily == null) return;

    final updatedEvents = daily.events
        .map((e) => e.id == event.id ? event : e)
        .toList();
    await firestore.saveItinerary(
      tripId,
      daily.copyWith(events: updatedEvents),
    );
  }

  Future<void> deleteEvent(String tripId, String dayId, String eventId) async {
    final firestore = ref.read(firestoreServiceProvider);
    final daily = await firestore.getDetailItinerary(tripId, dayId);
    if (daily == null) return;

    final updatedEvents = daily.events.where((e) => e.id != eventId).toList();

    if (updatedEvents.isEmpty) {
      // If no events left, remove the day itinerary block entirely
      await firestore.deleteItinerary(tripId, dayId);
    } else {
      await firestore.saveItinerary(
        tripId,
        daily.copyWith(events: updatedEvents),
      );
    }
  }

  Future<void> updateEventsOrder(
    String tripId,
    String dayId,
    List<TravelEvent> reorderedAnytimeEvents,
  ) async {
    final firestore = ref.read(firestoreServiceProvider);
    final daily = await firestore.getDetailItinerary(tripId, dayId);
    if (daily == null) return;

    // We only update the orderIndex for the anytime events passed in
    // Keep the timed events exactly as they are.
    final updatedEvents = daily.events.map((e) {
      final matchedAnytime = reorderedAnytimeEvents
          .where((re) => re.id == e.id)
          .firstOrNull;
      if (matchedAnytime != null) {
        return e.copyWith(orderIndex: matchedAnytime.orderIndex);
      }
      return e;
    }).toList();

    await firestore.saveItinerary(
      tripId,
      daily.copyWith(events: updatedEvents),
    );
  }

  Future<void> toggleTodo(
    String tripId,
    String dayId,
    String eventId,
    String todoId,
  ) async {
    final firestore = ref.read(firestoreServiceProvider);
    final daily = await firestore.getDetailItinerary(tripId, dayId);
    if (daily == null) return;

    final updatedEvents = daily.events.map((e) {
      if (e.id == eventId) {
        final updatedTodos = e.todos.map((t) {
          if (t.id == todoId) {
            return t.copyWith(isCompleted: !t.isCompleted);
          }
          return t;
        }).toList();
        return e.copyWith(todos: updatedTodos);
      }
      return e;
    }).toList();

    await firestore.saveItinerary(
      tripId,
      daily.copyWith(events: updatedEvents),
    );
  }

  Future<void> removeDay(String tripId, String dayId) async {
    await ref.read(firestoreServiceProvider).deleteItinerary(tripId, dayId);
  }
}

final dailyItineraryProvider =
    StreamNotifierProvider.autoDispose<DailyItineraryNotifier, List<DailyVm>>(
      DailyItineraryNotifier.new,
    );
