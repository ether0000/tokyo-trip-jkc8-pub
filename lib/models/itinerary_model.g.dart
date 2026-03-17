// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'itinerary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyItinerary _$DailyItineraryFromJson(Map<String, dynamic> json) =>
    _DailyItinerary(
      id: json['id'] as String,
      tripId: json['tripId'] as String,
      date: DateTime.parse(json['date'] as String),
      dayNumber: (json['dayNumber'] as num).toInt(),
      events:
          (json['events'] as List<dynamic>?)
              ?.map((e) => TravelEvent.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DailyItineraryToJson(_DailyItinerary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tripId': instance.tripId,
      'date': instance.date.toIso8601String(),
      'dayNumber': instance.dayNumber,
      'events': instance.events.map((e) => e.toJson()).toList(),
    };

_ItineraryTodo _$ItineraryTodoFromJson(Map<String, dynamic> json) =>
    _ItineraryTodo(
      id: json['id'] as String,
      title: json['title'] as String,
      assigneeId: json['assigneeId'] as String?,
      notes: json['notes'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );

Map<String, dynamic> _$ItineraryTodoToJson(_ItineraryTodo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'assigneeId': instance.assigneeId,
      'notes': instance.notes,
      'isCompleted': instance.isCompleted,
    };

_TravelEvent _$TravelEventFromJson(Map<String, dynamic> json) => _TravelEvent(
  id: json['id'] as String,
  startTime: DateTime.parse(json['startTime'] as String),
  endTime: DateTime.parse(json['endTime'] as String),
  title: json['title'] as String,
  location: json['location'] as String,
  isAnytime: json['isAnytime'] as bool? ?? false,
  placeId: json['placeId'] as String?,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
  googleMapUrl: json['googleMapUrl'] as String?,
  notes: json['notes'] as String?,
  orderIndex: (json['orderIndex'] as num).toInt(),
  lastEditedBy: json['lastEditedBy'] as String?,
  lastEditedAt: json['lastEditedAt'] == null
      ? null
      : DateTime.parse(json['lastEditedAt'] as String),
  todos:
      (json['todos'] as List<dynamic>?)
          ?.map((e) => ItineraryTodo.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$TravelEventToJson(_TravelEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
      'title': instance.title,
      'location': instance.location,
      'isAnytime': instance.isAnytime,
      'placeId': instance.placeId,
      'lat': instance.lat,
      'lng': instance.lng,
      'googleMapUrl': instance.googleMapUrl,
      'notes': instance.notes,
      'orderIndex': instance.orderIndex,
      'lastEditedBy': instance.lastEditedBy,
      'lastEditedAt': instance.lastEditedAt?.toIso8601String(),
      'todos': instance.todos.map((e) => e.toJson()).toList(),
    };
