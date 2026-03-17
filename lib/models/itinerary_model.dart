import 'package:freezed_annotation/freezed_annotation.dart';

part 'itinerary_model.freezed.dart';
part 'itinerary_model.g.dart';

@freezed
sealed class DailyItinerary with _$DailyItinerary {
  @JsonSerializable(explicitToJson: true)
  const factory DailyItinerary({
    required String id,
    required String tripId,
    required DateTime date,
    required int dayNumber,
    @Default([]) List<TravelEvent> events,
  }) = _DailyItinerary;

  factory DailyItinerary.fromJson(Map<String, dynamic> json) =>
      _$DailyItineraryFromJson(json);
}

@freezed
sealed class ItineraryTodo with _$ItineraryTodo {
  @JsonSerializable(explicitToJson: true)
  const factory ItineraryTodo({
    required String id,
    required String title,
    String? assigneeId,
    String? notes,
    @Default(false) bool isCompleted,
  }) = _ItineraryTodo;

  factory ItineraryTodo.fromJson(Map<String, dynamic> json) =>
      _$ItineraryTodoFromJson(json);
}

@freezed
sealed class TravelEvent with _$TravelEvent {
  @JsonSerializable(explicitToJson: true)
  const factory TravelEvent({
    required String id,
    required DateTime startTime,
    required DateTime endTime,
    required String title,
    required String location,
    @Default(false) bool isAnytime,
    String? placeId,
    double? lat,
    double? lng,
    String? googleMapUrl,
    String? notes,
    required int orderIndex,
    String? lastEditedBy,
    DateTime? lastEditedAt,
    @Default([]) List<ItineraryTodo> todos,
  }) = _TravelEvent;

  factory TravelEvent.fromJson(Map<String, dynamic> json) =>
      _$TravelEventFromJson(json);
}
